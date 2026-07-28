import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_manager.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_scheduler.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

import 'sync_manager_test.dart' show DummyAppLogger;

final class _IdleSyncManager implements SyncManager {
  @override
  Future<SyncBatchResult> executeSyncBatch({
    int batchSize = 50,
    SyncPriority? priorityFilter,
  }) async {
    return const SyncBatchResult(
      totalProcessed: 0,
      succeededCount: 0,
      failedCount: 0,
      conflictsResolvedCount: 0,
      duration: Duration.zero,
      jobResults: <SyncJobResult>[],
    );
  }

  @override
  Future<void> enqueueJob(SyncJob job) async {}

  @override
  Future<void> retryFailedJobs() async {}

  @override
  Future<void> retryJob(String jobId) async {}
}

final class _ControllableConnectivityService implements SyncConnectivityService {
  final StreamController<ConnectionQuality> _controller =
      StreamController<ConnectionQuality>.broadcast();
  ConnectionQuality _current = ConnectionQuality.online;

  @override
  Stream<ConnectionQuality> get qualityChanges => _controller.stream;

  @override
  Future<ConnectionQuality> currentQuality() async => _current;

  @override
  Stream<NetworkStatus> get changes => _controller.stream.map(
        (ConnectionQuality quality) => quality == ConnectionQuality.offline
            ? NetworkStatus.offline
            : NetworkStatus.online,
      );

  @override
  Future<NetworkStatus> currentStatus() async =>
      _current == ConnectionQuality.offline
          ? NetworkStatus.offline
          : NetworkStatus.online;

  void goOffline() {
    _current = ConnectionQuality.offline;
    _controller.add(_current);
  }

  void dispose() => unawaited(_controller.close());
}

void main() {
  group('DefaultSyncScheduler.stateChanges', () {
    test('seeds new subscribers with the current state immediately', () async {
      final _ControllableConnectivityService connectivity =
          _ControllableConnectivityService();
      addTearDown(connectivity.dispose);
      final DefaultSyncScheduler scheduler = DefaultSyncScheduler(
        syncManager: _IdleSyncManager(),
        connectivityService: connectivity,
        logger: DummyAppLogger(),
      );
      addTearDown(scheduler.dispose);

      // Before any sync ran, the very first event a late subscriber sees must
      // be the current (idle) state — otherwise StreamProvider consumers sit
      // in AsyncLoading and the dashboard banner shows "Syncing..." forever.
      final SyncState first = await scheduler.stateChanges.first
          .timeout(const Duration(seconds: 2));

      expect(first.status, SyncEngineStatus.idle);
      expect(first.isSyncing, isFalse);
    });

    test('still emits live updates after the seeded state', () async {
      final _ControllableConnectivityService connectivity =
          _ControllableConnectivityService();
      addTearDown(connectivity.dispose);
      final DefaultSyncScheduler scheduler = DefaultSyncScheduler(
        syncManager: _IdleSyncManager(),
        connectivityService: connectivity,
        logger: DummyAppLogger(),
      );
      addTearDown(scheduler.dispose);

      final List<SyncState> states = <SyncState>[];
      final StreamSubscription<SyncState> subscription = scheduler.stateChanges
          .listen(states.add);
      addTearDown(subscription.cancel);

      await pumpEventQueue();
      connectivity.goOffline();
      await pumpEventQueue();

      expect(states.first.status, SyncEngineStatus.idle);
      expect(states.last.status, SyncEngineStatus.offline);
    });
  });
}
