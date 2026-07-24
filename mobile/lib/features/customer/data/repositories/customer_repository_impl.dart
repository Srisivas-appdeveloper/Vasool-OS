import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/storage/sync/pending_changes_queue.dart';
import 'package:vasool_os/core/storage/sync/sync_mutation.dart';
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
    required PendingChangesQueue pendingChanges,
    required AppLogger logger,
    required UuidGenerator uuidGenerator,
    required String businessId,
    DateTime Function()? clock,
  }) => CustomerRepositoryImpl._(
    local,
    pendingChanges,
    logger,
    uuidGenerator,
    businessId,
    clock ?? DateTime.now,
  );

  CustomerRepositoryImpl._(
    this._local,
    this._pendingChanges,
    this._logger,
    this._uuidGenerator,
    this._businessId,
    this._clock,
  );

  final String _businessId;
  final DateTime Function() _clock;
  final CustomerLocalDataSource _local;
  final AppLogger _logger;
  final PendingChangesQueue _pendingChanges;
  final UuidGenerator _uuidGenerator;

  @override
  Future<void> deleteCustomer(String customerId) async {
    try {
      final CustomerModel? current = await _local.getById(customerId);
      if (current == null || current.customer.isDeleted) {
        throw const CustomerFailure(CustomerFailureType.notFound);
      }
      final DateTime now = _clock().toUtc();
      final Customer deleted = current.customer.copyWith(
        status: CustomerStatus.inactive,
        updatedAt: now,
        deletedAt: now,
      );
      await _local.put(CustomerModel.fromDomain(deleted));
      await _enqueue(
        deleted,
        SyncOperation.delete,
        payload: <String, Object?>{'deleted_at': now.toIso8601String()},
      );
      _logger.info('Customer soft deleted', <String, Object?>{
        'entityType': 'customer',
      });
    } on CustomerFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer deletion failed', error, stackTrace);
    }
  }

  @override
  Future<Customer?> getCustomer(String customerId) async {
    try {
      final Customer? customer = (await _local.getById(customerId))?.toDomain();
      return customer == null || customer.isDeleted ? null : customer;
    } on Object catch (error, stackTrace) {
      throw _storageFailure('Customer lookup failed', error, stackTrace);
    }
  }

  @override
  Future<CustomerPage> getCustomers(CustomerQuery query) async {
    try {
      final String search = _normalize(query.searchTerm);
      final List<Customer> matches =
          (await _local.getAll())
              .map((CustomerModel model) => model.toDomain())
              .where((Customer customer) => !customer.isDeleted)
              .where((Customer customer) => _matchesSearch(customer, search))
              .where(
                (Customer customer) =>
                    query.filter.statuses.isEmpty ||
                    query.filter.statuses.contains(customer.status),
              )
              .where(
                (Customer customer) =>
                    query.filter.collectionTypes.isEmpty ||
                    query.filter.collectionTypes.contains(
                      customer.loan.collectionType,
                    ),
              )
              .toList()
            ..sort(
              (Customer left, Customer right) => left.fullName
                  .toLowerCase()
                  .compareTo(right.fullName.toLowerCase()),
            );
      final int start = (query.page - 1) * query.pageSize;
      final List<Customer> page = start >= matches.length
          ? const <Customer>[]
          : matches.skip(start).take(query.pageSize).toList(growable: false);
      return CustomerPage(
        items: page,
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
      final CustomerModel? existing = await _local.getById(customer.id);
      final String mobile = _normalize(customer.mobileNumber);
      final bool duplicate = (await _local.getAll()).any(
        (CustomerModel candidate) =>
            candidate.customer.id != customer.id &&
            !candidate.customer.isDeleted &&
            _normalize(candidate.customer.mobileNumber) == mobile,
      );
      if (duplicate) {
        throw const CustomerFailure(CustomerFailureType.duplicateMobile);
      }
      final DateTime now = _clock().toUtc();
      final Customer normalized = customer.copyWith(
        fullName: customer.fullName.trim(),
        mobileNumber: customer.mobileNumber.trim(),
        alternateNumber: _nullableTrim(customer.alternateNumber),
        email: _nullableTrim(customer.email)?.toLowerCase(),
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
  }) => _pendingChanges.enqueue(
    SyncMutation(
      id: _uuidGenerator.generate(),
      businessId: _businessId,
      entityType: 'customer',
      entityId: customer.id,
      operation: operation,
      payload: payload ?? customer.toJson(),
      occurredAt: _clock().toUtc(),
    ),
  );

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
