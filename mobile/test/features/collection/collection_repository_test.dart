import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/collection/data/datasources/collection_local_data_source.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';
import 'package:vasool_os/features/collection/data/repositories/collection_repository_impl.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';

void main() {
  late _CollectionSource local;
  late _CustomerRepository customers;
  late _Queue queue;
  late CollectionRepositoryImpl repository;

  setUp(() {
    local = _CollectionSource();
    customers = _CustomerRepository(<Customer>[_customer()]);
    queue = _Queue();
    repository = CollectionRepositoryImpl(
      local: local,
      customers: customers,
      syncQueue: queue,
      logger: const _Logger(),
      uuidGenerator: _Uuid(),
      collectorId: 'collector-1',
      clock: () => DateTime.utc(2026, 7, 24, 12),
    );
  });

  test('materializes one daily occurrence and queues it once', () async {
    await repository.ensureScheduledForDate(DateTime.utc(2026, 7, 24));
    await repository.ensureScheduledForDate(DateTime.utc(2026, 7, 24));

    expect(local.values, hasLength(1));
    expect(queue.items, hasLength(1));
    expect(queue.items.single.entityType, 'collection');
  });

  test('search and status filtering remain repository concerns', () async {
    await repository.ensureScheduledForDate(DateTime.utc(2026, 7, 24));

    final CollectionPage found = await repository.getCollections(
      const CollectionQuery(searchTerm: 'anbu'),
    );
    final CollectionPage missing = await repository.getCollections(
      const CollectionQuery(searchTerm: 'unknown'),
    );

    expect(found.total, 1);
    expect(missing.total, 0);
  });

  test('overdueOnly isolates actionable collections scheduled before today', () async {
    await repository.ensureScheduledForDate(DateTime.utc(2026, 7, 23));
    await repository.ensureScheduledForDate(DateTime.utc(2026, 7, 24));

    final CollectionPage overdue = await repository.getCollections(
      const CollectionQuery(
        filter: CollectionFilter(overdueOnly: true),
      ),
    );

    expect(overdue.total, 1);
    expect(overdue.items.single.scheduledDate, DateTime.utc(2026, 7, 23));
  });
}

final class _CollectionSource implements CollectionLocalDataSource {
  final Map<String, CollectionModel> values = <String, CollectionModel>{};

  @override
  Future<List<CollectionModel>> getAll() async => values.values.toList();

  @override
  Future<CollectionModel?> getById(String collectionId) async =>
      values[collectionId];

  @override
  Future<void> put(CollectionModel collection) async {
    values[collection.collection.id] = collection;
  }

  @override
  Future<void> delete(String collectionId) async {
    values.remove(collectionId);
  }
}

final class _CustomerRepository implements CustomerRepository {
  _CustomerRepository(this.values);

  final List<Customer> values;

  @override
  Future<void> deleteCustomer(String customerId) async {}

  @override
  Future<void> archiveCustomer(String customerId) async {}

  @override
  Future<void> cascadeDeleteCustomer(String customerId) async {}

  @override
  Future<Customer> unarchiveCustomer(String customerId) async =>
      values.firstWhere((Customer item) => item.id == customerId);

  @override
  Future<List<Customer>> getArchivedCustomers() async => <Customer>[];

  @override
  Future<Customer?> getCustomer(String customerId) async {
    for (final Customer customer in values) {
      if (customer.id == customerId) return customer;
    }
    return null;
  }

  @override
  Future<CustomerPage> getCustomers(CustomerQuery query) async {
    final String term = query.searchTerm.toLowerCase();
    final List<Customer> found = values
        .where(
          (Customer item) =>
              term.isEmpty ||
              item.fullName.toLowerCase().contains(term) ||
              item.customerCode.toLowerCase().contains(term),
        )
        .toList();
    return CustomerPage(
      items: found,
      total: found.length,
      page: query.page,
      pageSize: query.pageSize,
    );
  }

  @override
  Future<Customer> saveCustomer(Customer customer) async => customer;
}

final class _Queue implements SyncQueue {
  final List<SyncJob> items = <SyncJob>[];

  @override
  Future<void> enqueue(SyncJob job) async => items.add(job);

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async =>
      items.take(limit).toList();

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async => <SyncJob>[];

  @override
  Future<void> updateJob(SyncJob job) async {
    await removeJob(job.jobId);
    items.add(job);
  }

  @override
  Future<void> removeJob(String jobId) async =>
      items.removeWhere((SyncJob item) => item.jobId == jobId);

  @override
  Future<void> clearAll() async => items.clear();

  @override
  Stream<int> watchPendingCount() => Stream<int>.value(items.length);

  @override
  Stream<int> watchFailedCount() => Stream<int>.value(0);
}

final class _Uuid implements UuidGenerator {
  int value = 0;

  @override
  String generate() =>
      '12345678-1234-1234-1234-${(value++).toString().padLeft(12, '0')}';
}

final class _Logger implements AppLogger {
  const _Logger();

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

Customer _customer() => Customer(
  id: 'customer-1',
  customerCode: 'CUS-0001',
  fullName: 'Anbu Selvan',
  mobileNumber: '9876543210',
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
  createdAt: DateTime.utc(2026, 7),
  updatedAt: DateTime.utc(2026, 7),
);
