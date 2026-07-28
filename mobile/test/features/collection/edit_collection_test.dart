import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/entities/edit_collection_input.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/collection/domain/usecases/edit_collection.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

void main() {
  late _MemoryCollectionRepository repository;
  late _MemoryAuditLogger auditLogger;
  late EditCollection useCase;

  setUp(() {
    repository = _MemoryCollectionRepository(_collection());
    auditLogger = _MemoryAuditLogger();
    useCase = EditCollection(
      repository: repository,
      uuidGenerator: const _MockUuidGenerator(),
      auditLogger: auditLogger,
      clock: () => DateTime.utc(2026, 7, 27),
    );
  });

  test('SuperAdmin can edit a collection from 4000 to 5000', () async {
    final EditCollectionInput input = EditCollectionInput(
      amountMinor: 5000,
      paymentMethod: PaymentMethod.upi,
      paymentDate: DateTime.utc(2026, 7, 27),
      reason: 'Wrong amount entered',
      notes: 'Customer paid 5000 via UPI',
    );

    final Collection updated = await useCase.call(
      'collection-1',
      input,
      actorId: 'admin-1',
      actorRole: UserRole.superAdmin,
    );

    expect(updated.paidAmountMinor, 5000);
    expect(updated.remainingAmountMinor, 0);
    expect(updated.status, PaymentStatus.paid);
    expect(updated.paymentMethod, PaymentMethod.upi);
    expect(updated.notes, 'Customer paid 5000 via UPI');
    expect(auditLogger.loggedEvents.length, 1);
    expect(auditLogger.loggedEvents.first.eventType, AuditEventType.collectionUpdated);
    expect(auditLogger.loggedEvents.first.details['reason'], 'Wrong amount entered');
  });

  test('Collector can edit their own collection', () async {
    final EditCollectionInput input = EditCollectionInput(
      amountMinor: 4000,
      paymentMethod: PaymentMethod.cash,
      paymentDate: DateTime.utc(2026, 7, 27),
      reason: 'Data entry mistake',
    );

    final Collection updated = await useCase.call(
      'collection-1',
      input,
      actorId: 'collector-1',
      actorRole: UserRole.collector,
    );

    expect(updated.paidAmountMinor, 4000);
    expect(updated.remainingAmountMinor, 1000);
    expect(updated.status, PaymentStatus.partial);
  });

  test('Collector cannot edit another collectors collection', () {
    final EditCollectionInput input = EditCollectionInput(
      amountMinor: 4000,
      paymentMethod: PaymentMethod.cash,
      paymentDate: DateTime.utc(2026, 7, 27),
      reason: 'Data entry mistake',
    );

    expect(
      () => useCase.call(
        'collection-1',
        input,
        actorId: 'collector-other',
        actorRole: UserRole.collector,
      ),
      throwsA(
        isA<CollectionFailure>().having(
          (CollectionFailure error) => error.type,
          'type',
          CollectionFailureType.unauthorized,
        ),
      ),
    );
  });

  test('Editing requires a non-empty reason', () {
    final EditCollectionInput input = EditCollectionInput(
      amountMinor: 4000,
      paymentMethod: PaymentMethod.cash,
      paymentDate: DateTime.utc(2026, 7, 27),
      reason: '   ',
    );

    expect(
      () => useCase.call(
        'collection-1',
        input,
        actorId: 'admin-1',
        actorRole: UserRole.superAdmin,
      ),
      throwsA(
        isA<CollectionFailure>().having(
          (CollectionFailure error) => error.type,
          'type',
          CollectionFailureType.invalidPayment,
        ),
      ),
    );
  });
}

final class _MemoryCollectionRepository implements CollectionRepository {
  _MemoryCollectionRepository(this.value);

  Collection value;

  @override
  Future<void> ensureScheduledForDate(DateTime date) async {}

  @override
  Future<Collection?> getCollection(String collectionId) async => value;

  @override
  Future<CollectionPage> getCollections(CollectionQuery query) async =>
      CollectionPage(
        items: <Collection>[value],
        total: 1,
        page: 1,
        pageSize: 20,
      );

  @override
  Future<CollectionTotals> getTotals({
    required DateTime startDate,
    required DateTime endDate,
  }) async =>
      const CollectionTotals(
        dueAmountMinor: 5000,
        paidAmountMinor: 4000,
        outstandingAmountMinor: 1000,
        completedCount: 0,
        pendingCount: 1,
      );

  @override
  Future<Collection> retrySync(String collectionId) async => value;

  @override
  Future<Collection> saveCollection(Collection collection) async =>
      value = collection;

  @override
  Future<bool> hasCollectionsForCustomer(String customerId) async => false;

  @override
  Future<void> deleteLocalCollectionsForCustomer(String customerId) async {}
}

final class _MemoryAuditLogger implements AuditLogger {
  final List<AuditEvent> loggedEvents = <AuditEvent>[];

  @override
  Future<void> logEvent(AuditEvent event) async {
    loggedEvents.add(event);
  }

  @override
  Future<List<AuditEvent>> getAuditLogs({
    AuditEventType? type,
    String? actorId,
  }) async =>
      loggedEvents;

  @override
  Future<void> clearLogs() async => loggedEvents.clear();
}

final class _MockUuidGenerator implements UuidGenerator {
  const _MockUuidGenerator();

  @override
  String generate() => 'uuid-12345';
}

Collection _collection() => Collection(
      id: 'collection-1',
      collectionCode: 'COL-20260727-ABC123',
      customerId: 'customer-1',
      scheduledDate: DateTime.utc(2026, 7, 27),
      dueAmountMinor: 5000,
      paidAmountMinor: 4000,
      remainingAmountMinor: 1000,
      status: PaymentStatus.partial,
      paymentMethod: PaymentMethod.cash,
      collectorId: 'collector-1',
      notes: '',
      syncStatus: CollectionSyncStatus.pending,
      createdAt: DateTime.utc(2026, 7, 27),
      updatedAt: DateTime.utc(2026, 7, 27),
    );
