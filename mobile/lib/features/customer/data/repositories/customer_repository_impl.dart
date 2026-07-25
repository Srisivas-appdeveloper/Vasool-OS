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
    clock ?? DateTime.now,
  );

  CustomerRepositoryImpl._(
    this._local,
    this._logger,
    this._uuidGenerator,
    this._syncQueue,
    this._syncEngine,
    this._clock,
  );

  final DateTime Function() _clock;
  final CustomerLocalDataSource _local;
  final AppLogger _logger;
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
        status: CustomerStatus.inactive,
        updatedAt: now,
        deletedAt: now,
      );
      await _local.put(CustomerModel.fromDomain(deleted));
      await _enqueue(deleted, SyncOperation.delete);
      _logger.info('Customer marked deleted locally', <String, Object?>{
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
  Future<Customer?> getCustomer(String id) async {
    try {
      final CustomerModel? model = await _local.getById(id);
      if (model == null || model.customer.deletedAt != null) {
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
      final List<Customer> all = (await _local.getAll())
          .map((CustomerModel model) => model.toDomain())
          .where((Customer customer) => customer.deletedAt == null)
          .toList(growable: false);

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
