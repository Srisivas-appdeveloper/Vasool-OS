import 'dart:async';

import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_engine.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/collection/data/datasources/collection_local_data_source.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';

final class CollectionRepositoryImpl implements CollectionRepository {
  factory CollectionRepositoryImpl({
    required CollectionLocalDataSource local,
    required CustomerRepository customers,
    required AppLogger logger,
    required UuidGenerator uuidGenerator,
    required String collectorId,
    SyncQueue? syncQueue,
    SyncEngine? syncEngine,
    DateTime Function()? clock,
  }) => CollectionRepositoryImpl._(
    local,
    customers,
    logger,
    uuidGenerator,
    collectorId,
    syncQueue,
    syncEngine,
    clock ?? DateTime.now,
  );

  CollectionRepositoryImpl._(
    this._local,
    this._customers,
    this._logger,
    this._uuidGenerator,
    this._collectorId,
    this._syncQueue,
    this._syncEngine,
    this._clock,
  );

  final DateTime Function() _clock;
  final String _collectorId;
  final CustomerRepository _customers;
  final CollectionLocalDataSource _local;
  final AppLogger _logger;
  final SyncEngine? _syncEngine;
  final SyncQueue? _syncQueue;
  final UuidGenerator _uuidGenerator;

  @override
  Future<void> ensureScheduledForDate(DateTime date) async {
    try {
      final DateTime scheduled = _dateOnly(date);
      final List<Collection> existing = (await _local.getAll())
          .map((CollectionModel model) => model.toDomain())
          .where((Collection item) => _sameDate(item.scheduledDate, scheduled))
          .toList(growable: false);
      final Set<String> existingCustomers = existing
          .map((Collection item) => item.customerId)
          .toSet();
      final List<Customer> customers = await _allActiveCustomers();
      for (final Customer customer in customers) {
        if (existingCustomers.contains(customer.id) ||
            !_isDue(customer, scheduled)) {
          continue;
        }
        final DateTime now = _clock().toUtc();
        final String id = _uuidGenerator.generate();
        final Collection collection = Collection(
          id: id,
          collectionCode:
              'COL-${scheduled.year}${scheduled.month.toString().padLeft(2, '0')}'
              '${scheduled.day.toString().padLeft(2, '0')}-'
              '${id.replaceAll('-', '').substring(0, 6).toUpperCase()}',
          customerId: customer.id,
          collectorId: _collectorId,
          scheduledDate: scheduled,
          dueAmountMinor: customer.loan.collectionAmountMinor,
          paidAmountMinor: 0,
          remainingAmountMinor: customer.loan.collectionAmountMinor,
          status: PaymentStatus.pending,
          paymentMethod: PaymentMethod.cash,
          notes: '',
          syncStatus: CollectionSyncStatus.pending,
          createdAt: now,
          updatedAt: now,
        );
        await saveCollection(collection);
      }
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Schedule generation failed', error, stackTrace);
    }
  }

  @override
  Future<Collection?> getCollection(String id) async {
    try {
      final CollectionModel? model = await _local.getById(id);
      return model?.toDomain();
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Collection fetch failed', error, stackTrace);
    }
  }

  @override
  Future<CollectionPage> getCollections(CollectionQuery query) async {
    try {
      final Set<String>? matchedCustomerIds =
          await _matchingCustomerIds(query.searchTerm);
      // Archived customers are hidden everywhere operational — including the
      // collections that were scheduled before they were archived.
      final Set<String> archivedCustomerIds = (await _customers
              .getArchivedCustomers())
          .map((Customer customer) => customer.id)
          .toSet();
      final List<CollectionModel> stored = await _local.getAll();
      _logger.debug('Collection list read from local database', <String, Object?>{
        'localRecordCount': stored.length,
      });
      final List<Collection> all = stored
          .map((CollectionModel model) => model.toDomain())
          .where((Collection item) {
        if (archivedCustomerIds.contains(item.customerId)) {
          return false;
        }
        if (matchedCustomerIds != null &&
            !matchedCustomerIds.contains(item.customerId)) {
          final String search = query.searchTerm.trim().toLowerCase();
          final bool matchesCollectionIdOrCode =
              item.id.toLowerCase().contains(search) ||
              item.collectionCode.toLowerCase().contains(search);
          if (!matchesCollectionIdOrCode) {
            return false;
          }
        }
        if (query.filter.statuses.isNotEmpty && !query.filter.statuses.contains(item.status)) {
          return false;
        }
        if (query.filter.overdueOnly &&
            !(item.isActionable &&
                _dateOnly(item.scheduledDate).isBefore(_dateOnly(_clock())))) {
          return false;
        }
        return _matchesDates(item, query);
      }).toList(growable: false)
        ..sort(_sorter(query.sort));

      final int start = (query.page - 1) * query.pageSize;
      if (start >= all.length && all.isNotEmpty) {
        return CollectionPage(
          items: const <Collection>[],
          total: all.length,
          page: query.page,
          pageSize: query.pageSize,
        );
      }

      final List<Collection> items = all.isEmpty
          ? const <Collection>[]
          : all.skip(start).take(query.pageSize).toList(growable: false);
      return CollectionPage(
        items: items,
        total: all.length,
        page: query.page,
        pageSize: query.pageSize,
      );
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Collection list failed', error, stackTrace);
    }
  }

  @override
  Future<CollectionTotals> getTotals({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final CollectionPage page = await getCollections(
      CollectionQuery(
        startDate: startDate,
        endDate: endDate,
        pageSize: 1000000,
      ),
    );
    return CollectionTotals(
      dueAmountMinor: page.items.fold(
        0,
        (int value, Collection item) => value + item.dueAmountMinor,
      ),
      paidAmountMinor: page.items.fold(
        0,
        (int value, Collection item) => value + item.paidAmountMinor,
      ),
      outstandingAmountMinor: page.items.fold(
        0,
        (int value, Collection item) => value + item.remainingAmountMinor,
      ),
      completedCount: page.items
          .where((Collection item) => item.status == PaymentStatus.paid)
          .length,
      pendingCount: page.items
          .where((Collection item) => item.isActionable)
          .length,
    );
  }

  @override
  Future<bool> hasCollectionsForCustomer(String customerId) async {
    final List<CollectionModel> stored = await _local.getAll();
    return stored.any(
      (CollectionModel model) => model.toDomain().customerId == customerId,
    );
  }

  @override
  Future<void> deleteLocalCollectionsForCustomer(String customerId) async {
    final List<CollectionModel> stored = await _local.getAll();
    for (final CollectionModel model in stored) {
      final Collection collection = model.toDomain();
      if (collection.customerId == customerId) {
        await _local.delete(collection.id);
      }
    }
  }

  @override
  Future<Collection> retrySync(String collectionId) async {
    final Collection? current = await getCollection(collectionId);
    if (current == null) {
      throw const CollectionFailure(CollectionFailureType.notFound);
    }
    final Collection retrying = current.copyWith(
      updatedAt: _clock().toUtc(),
    );
    await _local.put(CollectionModel.fromDomain(retrying));
    await _enqueue(retrying, SyncOperation.update);
    _triggerSyncIfOnline();
    return retrying;
  }

  @override
  Future<Collection> saveCollection(Collection collection) async {
    try {
      final Customer? customer = await _customers.getCustomer(
        collection.customerId,
      );
      if (customer == null) {
        throw const CollectionFailure(CollectionFailureType.customerNotFound);
      }
      final Collection? existing = (await _local.getById(
        collection.id,
      ))?.toDomain();
      _validateAmounts(collection);
      final DateTime now = _clock().toUtc();
      final Collection normalized = collection.copyWith(
        notes: collection.notes.trim(),
        createdAt: existing?.createdAt ?? collection.createdAt.toUtc(),
        updatedAt: now,
        paymentDate: collection.paymentDate?.toUtc(),
        scheduledDate: _dateOnly(collection.scheduledDate),
      );

      final int previousPaid = existing?.paidAmountMinor ?? 0;
      final int paymentDelta = normalized.paidAmountMinor - previousPaid;
      if (paymentDelta != 0) {
        await _applyCustomerPayment(customer, paymentDelta);
      }
      await _local.put(CollectionModel.fromDomain(normalized));
      await _enqueue(
        normalized,
        existing == null ? SyncOperation.create : SyncOperation.update,
      );
      _logger.info('Collection saved locally', <String, Object?>{
        'entityType': 'collection',
        'status': normalized.status.name,
      });
      _triggerSyncIfOnline();
      return normalized;
    } on CollectionFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Collection save failed', error, stackTrace);
    }
  }

  Future<void> _applyCustomerPayment(Customer customer, int delta) async {
    final int paid = customer.loan.totalPaidMinor + delta;
    final int outstanding = customer.loan.outstandingAmountMinor - delta;
    final int balance = customer.loan.balanceMinor - delta;
    await _customers.saveCustomer(
      customer.copyWith(
        loan: customer.loan.copyWith(
          totalPaidMinor: paid < 0 ? 0 : paid,
          outstandingAmountMinor: outstanding < 0 ? 0 : outstanding,
          balanceMinor: balance < 0 ? 0 : balance,
        ),
      ),
    );
  }

  Future<List<Customer>> _allActiveCustomers() async {
    const int size = 250;
    int pageNumber = 1;
    final List<Customer> customers = <Customer>[];
    while (true) {
      final CustomerPage page = await _customers.getCustomers(
        CustomerQuery(
          filter: const CustomerFilter(
            statuses: <CustomerStatus>{CustomerStatus.active},
          ),
          page: pageNumber,
          pageSize: size,
        ),
      );
      customers.addAll(page.items);
      if (!page.hasMore) {
        break;
      }
      pageNumber += 1;
    }
    return customers;
  }

  Future<Set<String>?> _matchingCustomerIds(String searchTerm) async {
    if (searchTerm.trim().isEmpty) {
      return null;
    }
    final CustomerPage page = await _customers.getCustomers(
      CustomerQuery(searchTerm: searchTerm, pageSize: 1000),
    );
    return page.items.map((Customer item) => item.id).toSet();
  }

  bool _isDue(Customer customer, DateTime date) {
    final DateTime start = _dateOnly(customer.loan.startDate);
    final DateTime end = _dateOnly(customer.loan.endDate);
    if (date.isBefore(start) || date.isAfter(end)) {
      return false;
    }
    return switch (customer.loan.collectionType) {
      CollectionType.daily => true,
      CollectionType.weekly => date.difference(start).inDays % 7 == 0,
      CollectionType.monthly =>
        date.day == _scheduledMonthlyDay(start.day, date),
      CollectionType.custom => false,
    };
  }

  int _scheduledMonthlyDay(int requestedDay, DateTime month) {
    final int lastDay = DateTime.utc(month.year, month.month + 1, 0).day;
    return requestedDay > lastDay ? lastDay : requestedDay;
  }

  bool _matchesDates(Collection item, CollectionQuery query) {
    final DateTime scheduled = _dateOnly(item.scheduledDate);
    final DateTime? start = query.startDate == null
        ? null
        : _dateOnly(query.startDate!);
    final DateTime? end = query.endDate == null
        ? null
        : _dateOnly(query.endDate!);
    return (start == null || !scheduled.isBefore(start)) &&
        (end == null || !scheduled.isAfter(end));
  }

  int Function(Collection, Collection) _sorter(CollectionSort sort) =>
      switch (sort) {
        CollectionSort.scheduledAscending =>
          (Collection left, Collection right) =>
              left.scheduledDate.compareTo(right.scheduledDate),
        CollectionSort.scheduledDescending =>
          (Collection left, Collection right) =>
              right.scheduledDate.compareTo(left.scheduledDate),
        CollectionSort.amountHighest =>
          (Collection left, Collection right) =>
              right.remainingAmountMinor.compareTo(left.remainingAmountMinor),
      };

  void _validateAmounts(Collection collection) {
    if (collection.dueAmountMinor <= 0 ||
        collection.paidAmountMinor < 0 ||
        collection.remainingAmountMinor < 0 ||
        collection.paidAmountMinor + collection.remainingAmountMinor !=
            collection.dueAmountMinor) {
      throw const CollectionFailure(CollectionFailureType.invalidPayment);
    }
  }

  Future<void> _enqueue(Collection collection, SyncOperation operation) async {
    final SyncQueue? queue = _syncQueue;
    if (queue != null) {
      final String idempotencyKey = 'pay_${_uuidGenerator.generate()}';
      final Map<String, Object?> payload = <String, Object?>{
        ...collection.toJson(),
        'idempotencyKey': idempotencyKey,
      };
      await queue.enqueue(
        SyncJob(
          jobId: _uuidGenerator.generate(),
          entityType: 'collection',
          entityId: collection.id,
          operation: operation,
          payload: payload,
          priority: SyncPriority.high,
          createdAt: _clock().toUtc(),
        ),
      );
    }
  }



  void _triggerSyncIfOnline() {
    final SyncEngine? engine = _syncEngine;
    if (engine != null) {
      unawaited(engine.syncNow());
    }
  }

  DateTime _dateOnly(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  bool _sameDate(DateTime left, DateTime right) =>
      _dateOnly(left) == _dateOnly(right);

  CollectionFailure _storageFailure(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    if (error is CollectionFailure) {
      return error;
    }
    _logger.error(message, error: error, stackTrace: stackTrace);
    return CollectionFailure(
      CollectionFailureType.storage,
      technicalMessage: error.runtimeType.toString(),
    );
  }
}
