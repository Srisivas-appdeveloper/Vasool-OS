import 'dart:async';

import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_engine.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_failure.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';

final class CustomerRepositoryImpl implements CustomerRepository {
  factory CustomerRepositoryImpl({
    required CustomerLocalDataSource local,
    required AppLogger logger,
    required UuidGenerator uuidGenerator,
    required String businessId,
    SyncQueue? syncQueue,
    SyncEngine? syncEngine,
    CustomerApiService? apiService,
    ConnectivityService? connectivityService,
    DateTime Function()? clock,
  }) => CustomerRepositoryImpl._(
    local,
    logger,
    uuidGenerator,
    syncQueue,
    syncEngine,
    apiService,
    clock ?? DateTime.now,
  );

  CustomerRepositoryImpl._(
    this._local,
    this._logger,
    this._uuidGenerator,
    this._syncQueue,
    this._syncEngine,
    this._apiService,
    this._clock,
  );

  final DateTime Function() _clock;
  final CustomerLocalDataSource _local;
  final AppLogger _logger;
  final CustomerApiService? _apiService;
  final SyncEngine? _syncEngine;
  final SyncQueue? _syncQueue;
  final UuidGenerator _uuidGenerator;

  @override
  Future<void> deleteCustomer(String id) async {
    try {
      final CustomerModel? existingModel = await _local.getById(id);
      if (existingModel == null) {
        throw const CustomerFailure(CustomerFailureType.notFound);
      }
      final DateTime now = _clock().toUtc();
      final Customer deleted = existingModel.toDomain().copyWith(
        status: CustomerStatus.pendingDelete,
        updatedAt: now,
        deletedAt: now,
      );
      await _local.put(CustomerModel.fromDomain(deleted));
      await _enqueue(deleted, SyncOperation.delete);
      _logger.info('Customer marked pending_delete locally', <String, Object?>{
        'customerId': id,
      });
      _triggerSyncIfOnline();
    } on CustomerFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer delete failed', error, stackTrace);
    }
  }

  @override
  Future<void> archiveCustomer(String id) async {
    try {
      final CustomerModel? existingModel = await _local.getById(id);
      if (existingModel == null) {
        throw const CustomerFailure(CustomerFailureType.notFound);
      }
      final DateTime now = _clock().toUtc();
      final Customer archived = existingModel.toDomain().copyWith(
        status: CustomerStatus.archived,
        updatedAt: now,
        deletedAt: now,
      );
      await _local.put(CustomerModel.fromDomain(archived));
      await _enqueue(archived, SyncOperation.archive);
      _logger.info('Customer archived locally', <String, Object?>{
        'customerId': id,
      });
      _triggerSyncIfOnline();
    } on CustomerFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer archive failed', error, stackTrace);
    }
  }

  @override
  Future<void> cascadeDeleteCustomer(String id) async {
    final CustomerApiService? api = _apiService;
    if (api == null) {
      throw const CustomerFailure(CustomerFailureType.storage);
    }
    // Cascade delete is Super Admin-only and permanently destroys financial
    // records, so it is deliberately NOT queued like the offline-first
    // operations above: it calls the backend synchronously and only touches
    // local state once the server confirms success, to avoid ever locally
    // wiping data that the server refused (or hasn't yet) removed.
    await api.cascadeDeleteCustomer(id);
    await _local.delete(id);
    await _purgeSyncJobsForCustomer(id);
    _logger.info('Customer cascade-deleted', <String, Object?>{
      'customerId': id,
    });
  }

  /// Removes every queued sync job that references the cascade-deleted
  /// customer: their own customer jobs AND any collection jobs carrying this
  /// customerId (the collections are gone on both ends, so uploading them
  /// now would resurrect orphan rows or fail forever). Both pending and
  /// failed jobs are purged — a failed job for a destroyed entity can never
  /// succeed and must not linger in the failed queue.
  Future<void> _purgeSyncJobsForCustomer(String customerId) async {
    final SyncQueue? queue = _syncQueue;
    if (queue == null) {
      return;
    }
    final List<SyncJob> candidates = <SyncJob>[
      ...await queue.pending(limit: 100000),
      ...await queue.failed(limit: 100000),
    ];
    int removed = 0;
    for (final SyncJob job in candidates) {
      final bool isCustomerJob =
          job.entityType == 'customer' && job.entityId == customerId;
      final bool isCollectionJobForCustomer = job.entityType == 'collection' &&
          job.payload['customerId'] == customerId;
      if (isCustomerJob || isCollectionJobForCustomer) {
        await queue.removeJob(job.jobId);
        removed += 1;
      }
    }
    if (removed > 0) {
      _logger.info('Sync queue purged for cascade-deleted customer', <String, Object?>{
        'customerId': customerId,
        'removedJobs': removed,
      });
    }
  }

  @override
  Future<Customer> unarchiveCustomer(String id) async {
    try {
      final CustomerModel? existingModel = await _local.getById(id);
      if (existingModel == null) {
        throw const CustomerFailure(CustomerFailureType.notFound);
      }
      final DateTime now = _clock().toUtc();
      final Customer restored = existingModel.toDomain().copyWith(
        status: CustomerStatus.active,
        updatedAt: now,
        deletedAt: null,
      );
      await _local.put(CustomerModel.fromDomain(restored));
      // Offline-first like every other customer mutation: restore locally
      // right away and let the sync queue propagate it (the worker calls
      // PUT /customers/{id}/restore). Never blocks on connectivity.
      await _enqueue(restored, SyncOperation.restore);
      _logger.info('Customer restored locally', <String, Object?>{
        'customerId': id,
      });
      _triggerSyncIfOnline();
      return restored;
    } on CustomerFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer restore failed', error, stackTrace);
    }
  }

  @override
  Future<List<Customer>> getArchivedCustomers() async {
    final List<CustomerModel> stored = await _local.getAll();
    return stored
        .map((CustomerModel model) => model.toDomain())
        .where((Customer customer) => customer.status == CustomerStatus.archived)
        .toList(growable: false);
  }

  Future<void> restoreCustomer(String id) async {
    final CustomerModel? existingModel = await _local.getById(id);
    if (existingModel != null) {
      final DateTime now = _clock().toUtc();
      final Customer restored = existingModel.toDomain().copyWith(
        status: CustomerStatus.active,
        updatedAt: now,
        deletedAt: null,
      );
      await _local.put(CustomerModel.fromDomain(restored));
    }
  }

  Future<void> deleteLocalCustomer(String id) async {
    await _local.delete(id);
  }

  @override
  Future<Customer?> getCustomer(String id) async {
    try {
      final CustomerModel? model = await _local.getById(id);
      if (model == null ||
          model.customer.deletedAt != null ||
          model.customer.status == CustomerStatus.pendingDelete) {
        return null;
      }
      return model.toDomain();
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer fetch failed', error, stackTrace);
    }
  }

  @override
  Future<CustomerPage> getCustomers(CustomerQuery query) async {
    try {
      final List<CustomerModel> stored = await _local.getAll();
      final List<Customer> all = stored
          .map((CustomerModel model) => model.toDomain())
          .where((Customer customer) =>
              customer.deletedAt == null &&
              customer.status != CustomerStatus.pendingDelete)
          .toList(growable: false);
      _logger.debug('Customer list read from local database', <String, Object?>{
        'localRecordCount': stored.length,
        'activeAfterDeletedFilter': all.length,
      });

      final String search = _normalize(query.searchTerm);
      final List<Customer> matches = all.where((Customer customer) {
        final CustomerFilter filter = query.filter;
        if (filter.statuses.isNotEmpty &&
            !filter.statuses.contains(customer.status)) {
          return false;
        }
        if (filter.collectionTypes.isNotEmpty &&
            !filter.collectionTypes.contains(customer.loan.collectionType)) {
          return false;
        }
        return _matchesSearch(customer, search);
      }).toList(growable: false);

      final int start = (query.page - 1) * query.pageSize;
      if (start >= matches.length && matches.isNotEmpty) {
        return CustomerPage(
          items: const <Customer>[],
          total: matches.length,
          page: query.page,
          pageSize: query.pageSize,
        );
      }

      final List<Customer> items = matches.isEmpty
          ? const <Customer>[]
          : matches.skip(start).take(query.pageSize).toList(growable: false);

      return CustomerPage(
        items: items,
        total: matches.length,
        page: query.page,
        pageSize: query.pageSize,
      );
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer list failed', error, stackTrace);
    }
  }

  @override
  Future<Customer> saveCustomer(Customer customer) async {
    try {
      final List<Customer> allCustomers = (await _local.getAll())
          .map((CustomerModel model) => model.toDomain())
          .toList(growable: false);
      for (final Customer existingCust in allCustomers) {
        if (existingCust.id != customer.id &&
            existingCust.deletedAt == null &&
            existingCust.mobileNumber == customer.mobileNumber) {
          throw const CustomerFailure(CustomerFailureType.duplicateMobile);
        }
      }

      final CustomerModel? existing = await _local.getById(customer.id);
      final DateTime now = _clock().toUtc();
      final Customer normalized = customer.copyWith(
        fullName: customer.fullName.trim(),
        mobileNumber: customer.mobileNumber.trim(),
        alternateNumber: _nullableTrim(customer.alternateNumber),
        address: customer.address.trim(),
        city: customer.city.trim(),
        state: customer.state.trim(),
        pinCode: customer.pinCode.trim(),
        aadhaarNumber: _nullableTrim(customer.aadhaarNumber),
        panNumber: _nullableTrim(customer.panNumber)?.toUpperCase(),
        notes: customer.notes.trim(),
        createdAt: existing?.customer.createdAt ?? customer.createdAt.toUtc(),
        updatedAt: now,
        deletedAt: null,
      );
      await _local.put(CustomerModel.fromDomain(normalized));
      await _enqueue(
        normalized,
        existing == null ? SyncOperation.create : SyncOperation.update,
      );
      _logger.info('Customer saved locally', <String, Object?>{
        'entityType': 'customer',
        'operation': existing == null ? 'create' : 'update',
      });
      _triggerSyncIfOnline();
      return normalized;
    } on CustomerFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer save failed', error, stackTrace);
    }
  }

  Future<void> _enqueue(
    Customer customer,
    SyncOperation operation, {
    Map<String, Object?>? payload,
  }) async {
    final SyncQueue? queue = _syncQueue;
    if (queue != null) {
      await queue.enqueue(
        SyncJob(
          jobId: _uuidGenerator.generate(),
          entityType: 'customer',
          entityId: customer.id,
          operation: operation,
          payload: payload ?? customer.toJson(),
          priority: SyncPriority.medium,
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

  bool _matchesSearch(Customer customer, String search) {
    if (search.isEmpty) {
      return true;
    }
    return <String>[
      customer.fullName,
      customer.customerCode,
      customer.id,
      customer.mobileNumber,
      customer.alternateNumber ?? '',
      customer.city,
    ].any((String value) => _normalize(value).contains(search));
  }

  String _normalize(String value) => value.trim().toLowerCase();

  String? _nullableTrim(String? value) {
    final String normalized = value?.trim() ?? '';
    return normalized.isEmpty ? null : normalized;
  }

  CustomerFailure _storageFailure(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    _logger.error(message, error: error, stackTrace: stackTrace);
    return CustomerFailure(
      CustomerFailureType.storage,
      technicalMessage: error.runtimeType.toString(),
    );
  }
}
