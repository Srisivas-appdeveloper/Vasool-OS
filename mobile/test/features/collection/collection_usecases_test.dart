import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/collection/domain/usecases/mark_collection_missed.dart';
import 'package:vasool_os/features/collection/domain/usecases/record_payment.dart';
import 'package:vasool_os/features/collection/domain/usecases/skip_collection.dart';

void main() {
  late _MemoryCollectionRepository repository;

  setUp(() => repository = _MemoryCollectionRepository(_collection()));

  test('full payment completes the collection', () async {
    final Collection result = await RecordPayment(repository).call(
      'collection-1',
      PaymentInput(
        amountMinor: 5000,
        paymentMethod: PaymentMethod.cash,
        paymentDate: DateTime.utc(2026, 7, 24),
      ),
    );

    expect(result.status, PaymentStatus.paid);
    expect(result.remainingAmountMinor, 0);
  });

  test('partial payment retains the correct remaining amount', () async {
    final Collection result = await RecordPayment(repository).call(
      'collection-1',
      PaymentInput(
        amountMinor: 2000,
        paymentMethod: PaymentMethod.upi,
        paymentDate: DateTime.utc(2026, 7, 24),
      ),
    );

    expect(result.status, PaymentStatus.partial);
    expect(result.paidAmountMinor, 2000);
    expect(result.remainingAmountMinor, 3000);
  });

  test('payment cannot exceed the remaining amount', () {
    expect(
      () => RecordPayment(repository).call(
        'collection-1',
        PaymentInput(
          amountMinor: 5001,
          paymentMethod: PaymentMethod.cash,
          paymentDate: DateTime.utc(2026, 7, 24),
        ),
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

  test('missed payment keeps the outstanding amount', () async {
    final Collection result = await MarkCollectionMissed(
      repository,
    ).call('collection-1', notes: 'Customer unavailable');

    expect(result.status, PaymentStatus.missed);
    expect(result.remainingAmountMinor, 5000);
  });

  test('skipping a collection records the reason and marks it missed', () async {
    final Collection result = await SkipCollection(repository).call(
      'collection-1',
      reason: CollectionSkipReason.shopClosed,
      notes: 'Back in an hour',
    );

    expect(result.status, PaymentStatus.missed);
    expect(result.skipReason, CollectionSkipReason.shopClosed);
    expect(result.isSkipped, isTrue);
    expect(result.notes, 'Back in an hour');
  });

  test('skip notes are optional by default', () async {
    final Collection result = await SkipCollection(
      repository,
    ).call('collection-1', reason: CollectionSkipReason.willPayLater);

    expect(result.isSkipped, isTrue);
    expect(result.notes, '');
  });

  test('skip requires notes when the policy demands them', () {
    expect(
      () => SkipCollection(
        repository,
        policy: const CollectionPolicy(requireSkipNotes: true),
      ).call('collection-1', reason: CollectionSkipReason.willPayLater),
      throwsA(
        isA<CollectionFailure>().having(
          (CollectionFailure error) => error.type,
          'type',
          CollectionFailureType.notesRequired,
        ),
      ),
    );
  });

  test('a cancelled collection cannot be skipped', () {
    repository.value = repository.value.copyWith(
      status: PaymentStatus.cancelled,
    );

    expect(
      () => SkipCollection(
        repository,
      ).call('collection-1', reason: CollectionSkipReason.shopClosed),
      throwsA(
        isA<CollectionFailure>().having(
          (CollectionFailure error) => error.type,
          'type',
          CollectionFailureType.invalidTransition,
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
  }) async => const CollectionTotals(
    dueAmountMinor: 5000,
    paidAmountMinor: 0,
    outstandingAmountMinor: 5000,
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

Collection _collection() => Collection(
  id: 'collection-1',
  collectionCode: 'COL-20260724-ABC123',
  customerId: 'customer-1',
  scheduledDate: DateTime.utc(2026, 7, 24),
  dueAmountMinor: 5000,
  paidAmountMinor: 0,
  remainingAmountMinor: 5000,
  status: PaymentStatus.pending,
  paymentMethod: PaymentMethod.cash,
  collectorId: 'collector-1',
  notes: '',
  syncStatus: CollectionSyncStatus.pending,
  createdAt: DateTime.utc(2026, 7, 24),
  updatedAt: DateTime.utc(2026, 7, 24),
);
