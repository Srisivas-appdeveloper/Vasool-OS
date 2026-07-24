import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/features/collection/data/datasources/collection_local_data_source.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

void main() {
  late Directory directory;
  late Box<Object?> box;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('vasool_collection_test');
    Hive.init(directory.path);
    box = await Hive.openBox<Object?>('collections');
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteBoxFromDisk('collections');
    await directory.delete(recursive: true);
  });

  test('persists a collection using a stable tenant key', () async {
    final source = HiveCollectionLocalDataSource(box, businessId: 'business-1');
    await source.put(CollectionModel.fromDomain(_collection()));

    expect((await source.getById('collection-1'))?.toDomain(), _collection());
  });

  test('does not expose collections belonging to another business', () async {
    final first = HiveCollectionLocalDataSource(box, businessId: 'business-1');
    final second = HiveCollectionLocalDataSource(box, businessId: 'business-2');
    await first.put(CollectionModel.fromDomain(_collection()));

    expect(await second.getAll(), isEmpty);
    expect(await second.getById('collection-1'), isNull);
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
