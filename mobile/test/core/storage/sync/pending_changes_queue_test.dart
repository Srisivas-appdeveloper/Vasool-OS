import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/storage/sync/pending_changes_queue.dart';
import 'package:vasool_os/core/storage/sync/sync_mutation.dart';

void main() {
  group('HivePendingChangesQueue', () {
    late Directory directory;
    late Box<Object?> box;
    late HivePendingChangesQueue queue;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('vasool_queue_test');
      Hive.init(directory.path);
      box = await Hive.openBox<Object?>('queue');
      queue = HivePendingChangesQueue(box);
    });

    tearDown(() async {
      await box.close();
      await Hive.deleteBoxFromDisk('queue');
      await directory.delete(recursive: true);
    });

    test('returns mutations in occurrence order', () async {
      final SyncMutation later = _mutation(
        id: 'later',
        occurredAt: DateTime.utc(2026, 7, 23, 12),
      );
      final SyncMutation earlier = _mutation(
        id: 'earlier',
        occurredAt: DateTime.utc(2026, 7, 23, 10),
      );

      await queue.enqueue(later);
      await queue.enqueue(earlier);

      expect(
        (await queue.pending()).map((SyncMutation item) => item.id),
        <String>['earlier', 'later'],
      );
    });

    test('replace and remove are idempotent by mutation identifier', () async {
      final SyncMutation mutation = _mutation(
        id: 'mutation-1',
        occurredAt: DateTime.utc(2026, 7, 23),
      );
      await queue.enqueue(mutation);
      await queue.replace(mutation.copyWith(attemptCount: 1));

      expect((await queue.pending()).single.attemptCount, 1);

      await queue.remove(mutation.id);
      await queue.remove(mutation.id);
      expect(await queue.pending(), isEmpty);
    });
  });
}

SyncMutation _mutation({required String id, required DateTime occurredAt}) =>
    SyncMutation(
      id: id,
      businessId: 'business-1',
      entityType: 'test-entity',
      entityId: 'entity-1',
      operation: SyncOperation.update,
      payload: const <String, Object?>{'value': 1},
      occurredAt: occurredAt,
    );
