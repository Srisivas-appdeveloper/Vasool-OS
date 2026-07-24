import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/storage/sync/pending_changes_queue.dart';
import 'package:vasool_os/core/storage/sync/sync_mutation.dart';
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
    late CustomerRepositoryImpl repository;

    setUp(() {
      local = _MemoryCustomerSource();
      queue = _MemorySyncQueue();
      repository = CustomerRepositoryImpl(
        local: local,
        pendingChanges: queue,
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
      expect(queue.items.single.businessId, 'business-1');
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

    test('rejects duplicate active mobile numbers', () async {
      await repository.saveCustomer(_customer());

      expect(
        () => repository.saveCustomer(
          _customer(id: 'customer-2', code: 'CUS-0002'),
        ),
        throwsA(
          isA<CustomerFailure>().having(
            (CustomerFailure value) => value.type,
            'type',
            CustomerFailureType.duplicateMobile,
          ),
        ),
      );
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
}

final class _MemorySyncQueue implements PendingChangesQueue {
  final List<SyncMutation> items = <SyncMutation>[];

  @override
  Future<void> enqueue(SyncMutation mutation) async => items.add(mutation);

  @override
  Future<List<SyncMutation>> pending({int limit = 100}) async =>
      items.take(limit).toList();

  @override
  Future<void> remove(String mutationId) async =>
      items.removeWhere((SyncMutation item) => item.id == mutationId);

  @override
  Future<void> replace(SyncMutation mutation) async {
    await remove(mutation.id);
    items.add(mutation);
  }

  @override
  Stream<int> watchCount() => Stream<int>.value(items.length);
}

final class _SequenceUuid implements UuidGenerator {
  int _next = 0;

  @override
  String generate() => 'mutation-${_next++}';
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
