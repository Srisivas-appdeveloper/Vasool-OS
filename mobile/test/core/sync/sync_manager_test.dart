import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_manager.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_repository.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

import 'sync_queue_test.dart';

final class DummyAppLogger implements AppLogger {
  @override
  void debug(String message, [Map<String, Object?>? metadata]) {}

  @override
  void error(String message, {Map<String, Object?> context = const <String, Object?>{}, Object? error, StackTrace? stackTrace}) {}

  @override
  void info(String message, [Map<String, Object?>? metadata]) {}

  @override
  void warning(String message, [Map<String, Object?>? metadata]) {}
}

class FakeSyncRepository implements SyncRepository {
  DateTime? lastSyncTime;
  SyncState state = const SyncState();

  @override
  Future<void> clear() async {}

  @override
  Future<DateTime?> getLastSyncTime() async => lastSyncTime;

  @override
  Future<SyncState> getSyncState() async => state;

  @override
  Future<void> saveLastSyncTime(DateTime time) async => lastSyncTime = time;

  @override
  Future<void> saveSyncState(SyncState state) async => this.state = state;
}

class FakeSyncWorker implements SyncWorker {
  bool shouldFail = false;

  @override
  Future<SyncJobResult> processJob(SyncJob job) async {
    if (shouldFail) {
      return SyncJobResult(
        jobId: job.jobId,
        success: false,
        status: SyncJobStatus.pending,
        errorMessage: 'Network timeout',
      );
    }
    return SyncJobResult(
      jobId: job.jobId,
      success: true,
      status: SyncJobStatus.synced,
    );
  }
}

void main() {
  group('DefaultSyncManager Exponential Backoff & Execution', () {
    late InMemorySyncQueue queue;
    late FakeSyncWorker worker;
    late FakeSyncRepository repo;
    late DefaultSyncManager manager;

    setUp(() {
      queue = InMemorySyncQueue();
      worker = FakeSyncWorker();
      repo = FakeSyncRepository();
      manager = DefaultSyncManager(
        syncQueue: queue,
        syncWorker: worker,
        syncRepository: repo,
        logger: DummyAppLogger(),
      );
    });

    test('calculates exponential backoff delay correctly', () {
      expect(manager.calculateBackoffDelaySeconds(0), equals(0));
      expect(manager.calculateBackoffDelaySeconds(1), equals(2));
      expect(manager.calculateBackoffDelaySeconds(2), equals(4));
      expect(manager.calculateBackoffDelaySeconds(3), equals(8));
      expect(manager.calculateBackoffDelaySeconds(4), equals(16));
      expect(manager.calculateBackoffDelaySeconds(10), equals(300));
    });

    test('executes batch and removes succeeded jobs', () async {
      final job = SyncJob(
        jobId: 'job_10',
        entityType: 'customer',
        entityId: 'c10',
        operation: SyncOperation.create,
        payload: const <String, Object?>{'name': 'Test'},
        priority: SyncPriority.medium,
        createdAt: DateTime.now().toUtc(),
      );

      await manager.enqueueJob(job);
      final batchResult = await manager.executeSyncBatch();

      expect(batchResult.succeededCount, equals(1));
      expect(batchResult.failedCount, equals(0));
      expect(repo.lastSyncTime, isNotNull);

      final pending = await queue.pending();
      expect(pending, isEmpty);
    });

    test('increments retry count on failure', () async {
      worker.shouldFail = true;

      final job = SyncJob(
        jobId: 'job_20',
        entityType: 'customer',
        entityId: 'c20',
        operation: SyncOperation.create,
        payload: const <String, Object?>{},
        priority: SyncPriority.medium,
        createdAt: DateTime.now().toUtc(),
      );

      await manager.enqueueJob(job);
      final batchResult = await manager.executeSyncBatch();

      expect(batchResult.succeededCount, equals(0));
      expect(batchResult.failedCount, equals(1));

      final pending = await queue.pending();
      expect(pending.length, equals(1));
      expect(pending[0].retryCount, equals(1));
    });
  });
}
