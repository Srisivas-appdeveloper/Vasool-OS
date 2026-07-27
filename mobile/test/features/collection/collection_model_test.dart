import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

void main() {
  test('collection storage JSON round-trips the skip reason', () {
    final Collection original = _collection().copyWith(
      status: PaymentStatus.missed,
      skipReason: CollectionSkipReason.phoneSwitchedOff,
    );

    final Collection restored = CollectionModel.fromStorage(
      CollectionModel.fromDomain(original).toStorage(),
    ).toDomain();

    expect(restored, original);
    expect(restored.isSkipped, isTrue);
  });

  test('legacy JSON without skipReason decodes with it null', () {
    final Map<String, Object?> legacyJson = _collection().toJson()
      ..remove('skipReason');

    final Collection restored = CollectionModel.fromJson(legacyJson).toDomain();

    expect(restored.skipReason, isNull);
    expect(restored.isSkipped, isFalse);
  });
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
