import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
import 'package:vasool_os/features/customer/data/repositories/customer_repository_impl.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_failure.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';

void main() {
  group('CustomerRepositoryImpl', () {
    late _MemoryCustomerSource local;
    late _MemorySyncQueue queue;
    late _FakeCustomerApiService api;
    late CustomerRepositoryImpl repository;

    setUp(() {
      local = _MemoryCustomerSource();
      queue = _MemorySyncQueue();
      api = _FakeCustomerApiService();
      repository = CustomerRepositoryImpl(
        local: local,
        syncQueue: queue,
        apiService: api,
        logger: const _SilentLogger(),
        uuidGenerator: _SequenceUuid(),
        businessId: 'business-1',
        clock: () => DateTime.utc(2026, 7, 24, 12),
      );
    });

    test('save persists locally and queues a create mutation', () async {
      final Customer saved = await repository.saveCustomer(_customer());

      expect((await local.getById(saved.id))?.toDomain(), saved);
      expect(queue.items.single.operation, SyncOperation.create);
      expect(queue.items.single.entityId, saved.id);
    });

    test('search is case-insensitive and pagination-ready', () async {
      await repository.saveCustomer(_customer());
      await repository.saveCustomer(
        _customer(
          id: 'customer-2',
          code: 'CUS-0002',
          name: 'Bala Kumar',
          mobile: '9123456789',
        ),
      );

      final CustomerPage page = await repository.getCustomers(
        const CustomerQuery(searchTerm: 'bala', pageSize: 1),
      );

      expect(page.total, 1);
      expect(page.items.single.fullName, 'Bala Kumar');
      expect(page.hasMore, isFalse);
    });

    test('delete is soft and queues a delete mutation', () async {
      await repository.saveCustomer(_customer());

      await repository.deleteCustomer('customer-1');

      expect(await repository.getCustomer('customer-1'), isNull);
      expect(
        (await local.getById('customer-1'))?.customer.deletedAt,
        DateTime.utc(2026, 7, 24, 12),
      );
      expect(queue.items.last.operation, SyncOperation.delete);
    });

    test('archive marks the customer archived locally and queues an archive mutation', () async {
      await repository.saveCustomer(_customer());

      await repository.archiveCustomer('customer-1');

      final CustomerModel? stored = await local.getById('customer-1');
      expect(stored?.customer.status, CustomerStatus.archived);
      expect(stored?.customer.deletedAt, DateTime.utc(2026, 7, 24, 12));
      expect(queue.items.last.operation, SyncOperation.archive);
      expect(await repository.getCustomer('customer-1'), isNull);
    });

    test('archive throws notFound for an unknown customer', () async {
      await expectLater(
        repository.archiveCustomer('missing'),
        throwsA(
          isA<CustomerFailure>().having(
            (CustomerFailure failure) => failure.type,
            'type',
            CustomerFailureType.notFound,
          ),
        ),
      );
    });

    test('unarchiveCustomer is offline-first: restores locally and queues a restore mutation', () async {
      await repository.saveCustomer(_customer());
      await repository.archiveCustomer('customer-1');

      final Customer restored = await repository.unarchiveCustomer(
        'customer-1',
      );

      expect(restored.status, CustomerStatus.active);
      expect(restored.deletedAt, isNull);
      // Offline-first: the API is never called synchronously — the sync
      // queue propagates the restore to PUT /customers/{id}/restore.
      expect(api.restoredIds, isEmpty);
      expect(queue.items.last.operation, SyncOperation.restore);
      expect(queue.items.last.entityId, 'customer-1');
      final CustomerModel? stored = await local.getById('customer-1');
      expect(stored?.customer.status, CustomerStatus.active);
      expect(stored?.customer.deletedAt, isNull);
    });

    test('unarchiveCustomer works with no API service at all (fully offline)', () async {
      final CustomerRepositoryImpl offlineRepository = CustomerRepositoryImpl(
        local: local,
        syncQueue: queue,
        logger: const _SilentLogger(),
        uuidGenerator: _SequenceUuid(),
        businessId: 'business-1',
        clock: () => DateTime.utc(2026, 7, 24, 12),
      );
      await offlineRepository.saveCustomer(_customer());
      await offlineRepository.archiveCustomer('customer-1');

      final Customer restored = await offlineRepository.unarchiveCustomer(
        'customer-1',
      );

      expect(restored.status, CustomerStatus.active);
      expect(restored.deletedAt, isNull);
      expect(queue.items.last.operation, SyncOperation.restore);
    });

    test('unarchiveCustomer throws notFound for an unknown customer', () async {
      await expectLater(
        repository.unarchiveCustomer('missing'),
        throwsA(
          isA<CustomerFailure>().having(
            (CustomerFailure failure) => failure.type,
            'type',
            CustomerFailureType.notFound,
          ),
        ),
      );
    });

    test('cascadeDeleteCustomer calls the API, hard-removes locally, and clears queued jobs', () async {
      await repository.saveCustomer(_customer());
      expect(queue.items, isNotEmpty);

      await repository.cascadeDeleteCustomer('customer-1');

      expect(api.cascadeDeletedIds, <String>['customer-1']);
      expect(await local.getById('customer-1'), isNull);
      expect(
        queue.items.where(
          (SyncJob job) =>
              job.entityType == 'customer' && job.entityId == 'customer-1',
        ),
        isEmpty,
      );
    });

    test('cascadeDeleteCustomer also purges collection jobs for the customer, including failed ones', () async {
      await repository.saveCustomer(_customer());
      queue.items.add(
        SyncJob(
          jobId: 'collection-job-1',
          entityType: 'collection',
          entityId: 'collection-1',
          operation: SyncOperation.create,
          payload: <String, Object?>{'customerId': 'customer-1'},
          priority: SyncPriority.high,
          createdAt: DateTime.utc(2026, 7, 24),
        ),
      );
      queue.items.add(
        SyncJob(
          jobId: 'collection-job-other',
          entityType: 'collection',
          entityId: 'collection-2',
          operation: SyncOperation.create,
          payload: <String, Object?>{'customerId': 'customer-2'},
          priority: SyncPriority.high,
          createdAt: DateTime.utc(2026, 7, 24),
        ),
      );
      queue.failedItems.add(
        SyncJob(
          jobId: 'failed-collection-job',
          entityType: 'collection',
          entityId: 'collection-3',
          operation: SyncOperation.update,
          payload: <String, Object?>{'customerId': 'customer-1'},
          priority: SyncPriority.high,
          createdAt: DateTime.utc(2026, 7, 24),
          status: SyncJobStatus.failed,
        ),
      );

      await repository.cascadeDeleteCustomer('customer-1');

      final Iterable<SyncJob> remainingForCustomer = queue.items.where(
        (SyncJob job) =>
            job.entityId == 'customer-1' ||
            job.payload['customerId'] == 'customer-1',
      );
      expect(remainingForCustomer, isEmpty);
      // Unrelated customers' jobs are untouched.
      expect(
        queue.items.singleWhere((SyncJob job) => job.jobId == 'collection-job-other'),
        isNotNull,
      );
    });

    test('getArchivedCustomers returns only archived customers', () async {
      await repository.saveCustomer(_customer());
      await repository.saveCustomer(
        _customer(id: 'customer-2', code: 'CUS-0002', mobile: '9123456780'),
      );
      await repository.archiveCustomer('customer-1');

      final List<Customer> archived = await repository.getArchivedCustomers();

      expect(archived.map((Customer c) => c.id), <String>['customer-1']);
    });
  });
}

Customer _customer({
  String id = 'customer-1',
  String code = 'CUS-0001',
  String name = 'Anbu Selvan',
  String mobile = '9876543210',
}) => Customer(
  id: id,
  customerCode: code,
  fullName: name,
  mobileNumber: mobile,
  address: '12 Market Road',
  city: 'Chennai',
  state: 'Tamil Nadu',
  pinCode: '600001',
  status: CustomerStatus.active,
  notes: '',
  loan: LoanInformation(
    loanAmountMinor: 100000,
    interestType: InterestType.flat,
    interestRateBasisPoints: 1000,
    startDate: DateTime.utc(2026, 7),
    endDate: DateTime.utc(2027, 7),
    collectionType: CollectionType.daily,
    collectionAmountMinor: 5000,
    outstandingAmountMinor: 100000,
    totalPaidMinor: 0,
    balanceMinor: 100000,
  ),
  createdAt: DateTime.utc(2026, 7, 24),
  updatedAt: DateTime.utc(2026, 7, 24),
);

final class _MemoryCustomerSource implements CustomerLocalDataSource {
  final Map<String, CustomerModel> values = <String, CustomerModel>{};

  @override
  Future<List<CustomerModel>> getAll() async => values.values.toList();

  @override
  Future<CustomerModel?> getById(String customerId) async => values[customerId];

  @override
  Future<void> put(CustomerModel customer) async {
    values[customer.customer.id] = customer;
  }

  @override
  Future<void> delete(String customerId) async {
    values.remove(customerId);
  }
}

final class _MemorySyncQueue implements SyncQueue {
  final List<SyncJob> items = <SyncJob>[];
  final List<SyncJob> failedItems = <SyncJob>[];

  @override
  Future<void> enqueue(SyncJob job) async => items.add(job);

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async =>
      items.take(limit).toList();

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async =>
      failedItems.take(limit).toList();

  @override
  Future<void> updateJob(SyncJob job) async {
    await removeJob(job.jobId);
    items.add(job);
  }

  @override
  Future<void> removeJob(String jobId) async {
    items.removeWhere((SyncJob item) => item.jobId == jobId);
    failedItems.removeWhere((SyncJob item) => item.jobId == jobId);
  }

  @override
  Future<void> clearAll() async {
    items.clear();
    failedItems.clear();
  }

  @override
  Stream<int> watchPendingCount() => Stream<int>.value(items.length);

  @override
  Stream<int> watchFailedCount() => Stream<int>.value(failedItems.length);
}

final class _FakeCustomerApiService implements CustomerApiService {
  final List<String> cascadeDeletedIds = <String>[];
  final List<String> restoredIds = <String>[];

  @override
  Future<Map<String, Object?>> createCustomer(
    Map<String, Object?> payload,
  ) async => <String, Object?>{};

  @override
  Future<void> deleteCustomer(String id) async {}

  @override
  Future<void> archiveCustomer(String id) async {}

  @override
  Future<void> cascadeDeleteCustomer(String id) async {
    cascadeDeletedIds.add(id);
  }

  @override
  Future<Map<String, Object?>> restoreCustomer(String id) async {
    restoredIds.add(id);
    return <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>?> getCustomerById(String id) async => null;

  @override
  Future<List<Map<String, Object?>>> getCustomers({
    int page = 1,
    int pageSize = 100,
    String? search,
  }) async => <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> updateCustomer(
    String id,
    Map<String, Object?> payload,
  ) async => <String, Object?>{};
}

final class _SequenceUuid implements UuidGenerator {
  int _next = 0;

  @override
  String generate() => 'job-${_next++}';
}

final class _SilentLogger implements AppLogger {
  const _SilentLogger();

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}
