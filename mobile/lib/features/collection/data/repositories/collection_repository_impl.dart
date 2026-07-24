import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/storage/sync/pending_changes_queue.dart';
import 'package:vasool_os/core/storage/sync/sync_mutation.dart';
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
    required PendingChangesQueue pendingChanges,
    required AppLogger logger,
    required UuidGenerator uuidGenerator,
    required String businessId,
    required String collectorId,
    DateTime Function()? clock,
  }) => CollectionRepositoryImpl._(
    local,
    customers,
    pendingChanges,
    logger,
    uuidGenerator,
    businessId,
    collectorId,
    clock ?? DateTime.now,
  );

  CollectionRepositoryImpl._(
    this._local,
    this._customers,
    this._pendingChanges,
    this._logger,
    this._uuidGenerator,
    this._businessId,
    this._collectorId,
    this._clock,
  );

  final String _businessId;
  final DateTime Function() _clock;
  final String _collectorId;
  final CustomerRepository _customers;
  final CollectionLocalDataSource _local;
  final AppLogger _logger;
  final PendingChangesQueue _pendingChanges;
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
          scheduledDate: scheduled,
          dueAmountMinor: customer.loan.collectionAmountMinor,
          paidAmountMinor: 0,
          remainingAmountMinor: customer.loan.collectionAmountMinor,
          status: PaymentStatus.pending,
          paymentMethod: PaymentMethod.cash,
          collectorId: _collectorId,
          notes: '',
          syncStatus: CollectionSyncStatus.pending,
          createdAt: now,
          updatedAt: now,
        );
        await _local.put(CollectionModel.fromDomain(collection));
        await _enqueue(collection, SyncOperation.create);
      }
    } on Object catch (error, stackTrace) {
      throw _storageFailure(
        'Collection schedule materialization failed',
        error,
        stackTrace,
      );
    }
  }

  @override
  Future<Collection?> getCollection(String collectionId) async {
    try {
      return (await _local.getById(collectionId))?.toDomain();
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Collection lookup failed', error, stackTrace);
    }
  }

  @override
  Future<CollectionPage> getCollections(CollectionQuery query) async {
    try {
      final Set<String>? matchingCustomers = await _matchingCustomerIds(
        query.searchTerm,
      );
      final List<Collection> matches =
          (await _local.getAll())
              .map((CollectionModel model) => model.toDomain())
              .where(
                (Collection item) =>
                    matchingCustomers == null ||
                    matchingCustomers.contains(item.customerId),
              )
              .where((Collection item) => _matchesDates(item, query))
              .where(
                (Collection item) =>
                    query.filter.statuses.isEmpty ||
                    query.filter.statuses.contains(item.status),
              )
              .where(
                (Collection item) =>
                    query.filter.syncStatuses.isEmpty ||
                    query.filter.syncStatuses.contains(item.syncStatus),
              )
              .where(
                (Collection item) =>
                    query.filter.paymentMethods.isEmpty ||
                    query.filter.paymentMethods.contains(item.paymentMethod),
              )
              .toList()
            ..sort(_sorter(query.sort));
      final int start = (query.page - 1) * query.pageSize;
      final List<Collection> items = start >= matches.length
          ? const <Collection>[]
          : matches.skip(start).take(query.pageSize).toList(growable: false);
      return CollectionPage(
        items: items,
        total: matches.length,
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
  Future<Collection> retrySync(String collectionId) async {
    final Collection? current = await getCollection(collectionId);
    if (current == null) {
      throw const CollectionFailure(CollectionFailureType.notFound);
    }
    final Collection retrying = current.copyWith(
      syncStatus: CollectionSyncStatus.pending,
      lastSyncError: null,
      updatedAt: _clock().toUtc(),
    );
    await _local.put(CollectionModel.fromDomain(retrying));
    await _enqueue(retrying, SyncOperation.update);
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
        syncStatus: CollectionSyncStatus.pending,
        lastSyncError: null,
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

  Future<void> _enqueue(Collection collection, SyncOperation operation) =>
      _pendingChanges.enqueue(
        SyncMutation(
          id: _uuidGenerator.generate(),
          businessId: _businessId,
          entityType: 'collection',
          entityId: collection.id,
          operation: operation,
          payload: collection.toJson(),
          occurredAt: _clock().toUtc(),
        ),
      );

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
