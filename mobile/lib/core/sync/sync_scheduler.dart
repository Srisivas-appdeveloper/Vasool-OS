import 'dart:async';

import 'package:vasool_os/core/notifications/notification_repository.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_manager.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

abstract interface class SyncScheduler {
  void startAutoSync();

  void stopAutoSync();

  Future<SyncBatchResult> triggerManualSync({SyncPriority? priority});

  Stream<SyncState> get stateChanges;

  SyncState get currentState;

  void dispose();
}

final class DefaultSyncScheduler implements SyncScheduler {
  DefaultSyncScheduler({
    required this.syncManager,
    required this.connectivityService,
    required this.logger,
    this.notificationRepository,
    this.localNotificationService,
    this.periodicSyncInterval = const Duration(minutes: 15),
  }) {
    _stateController = StreamController<SyncState>.broadcast();
    _initConnectivityListener();
  }

  final SyncConnectivityService connectivityService;
  final AppLogger logger;
  final Duration periodicSyncInterval;
  final SyncManager syncManager;
  final NotificationRepository? notificationRepository;
  final LocalNotificationService? localNotificationService;

  late final StreamController<SyncState> _stateController;
  StreamSubscription<ConnectionQuality>? _connectivitySub;
  Timer? _periodicTimer;
  SyncState _state = const SyncState();

  @override
  Stream<SyncState> get stateChanges async* {
    // Seed every new subscriber with the current state. The controller is
    // broadcast (no replay), so without this a widget that subscribes after
    // the initial connectivity check never learns the engine went idle and
    // the dashboard banner is stuck on "Syncing..." forever.
    yield _state;
    yield* _stateController.stream;
  }

  @override
  SyncState get currentState => _state;

  void _initConnectivityListener() {
    _connectivitySub = connectivityService.qualityChanges.listen(
      (ConnectionQuality quality) {
        if (quality == ConnectionQuality.offline) {
          _updateState(_state.copyWith(status: SyncEngineStatus.offline));
          logger.info('Sync scheduler paused: Device offline');
        } else {
          logger.info('Network available: Triggering background sync batch');
          unawaited(triggerManualSync());
        }
      },
    );
  }

  @override
  void startAutoSync() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(periodicSyncInterval, (_) {
      unawaited(triggerManualSync());
    });
    logger.info('Periodic background sync started', <String, Object?>{
      'intervalMinutes': periodicSyncInterval.inMinutes,
    });
  }

  @override
  void stopAutoSync() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    logger.info('Periodic background sync stopped');
  }

  @override
  Future<SyncBatchResult> triggerManualSync({SyncPriority? priority}) async {
    final ConnectionQuality quality = await connectivityService.currentQuality();
    if (quality == ConnectionQuality.offline) {
      logger.info('Manual sync skipped: Device offline or backend unreachable');
      _updateState(_state.copyWith(status: SyncEngineStatus.offline));
      return const SyncBatchResult(
        totalProcessed: 0,
        succeededCount: 0,
        failedCount: 0,
        conflictsResolvedCount: 0,
        duration: Duration.zero,
        jobResults: <SyncJobResult>[],
      );
    }

    logger.info('Sync batch starting', <String, Object?>{
      'priority': priority?.name,
      'connectionQuality': quality.name,
    });
    _updateState(_state.copyWith(status: SyncEngineStatus.syncing));
    try {
      final SyncBatchResult result = await syncManager.executeSyncBatch(
        priorityFilter: priority,
      );

      logger.info('Sync batch completed', <String, Object?>{
        'totalProcessed': result.totalProcessed,
        'succeededCount': result.succeededCount,
        'failedCount': result.failedCount,
      });

      _updateState(
        _state.copyWith(
          status: result.failedCount > 0
              ? SyncEngineStatus.error
              : SyncEngineStatus.idle,
          syncedCount: _state.syncedCount + result.succeededCount,
          failedCount: result.failedCount,
          lastSyncTime: DateTime.now().toUtc(),
        ),
      );

      if (result.succeededCount > 0) {
        final notif = AppNotification(
          id: 'sync_success_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Sync Completed',
          body: '${result.succeededCount} items successfully synced.',
          category: NotificationCategory.system,
          timestamp: DateTime.now().toUtc(),
        );
        await notificationRepository?.saveNotification(notif);
      } else if (result.failedCount > 0) {
        final notif = AppNotification(
          id: 'sync_failed_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Sync Failed',
          body: '${result.failedCount} items failed to sync.',
          category: NotificationCategory.system,
          timestamp: DateTime.now().toUtc(),
        );
        await notificationRepository?.saveNotification(notif);
      }

      return result;
    } on Object catch (e, st) {
      logger.error('Sync batch failed with exception', error: e, stackTrace: st);
      _updateState(
        _state.copyWith(
          status: SyncEngineStatus.error,
          lastErrorMessage: e.toString(),
        ),
      );
      rethrow;
    }
  }

  void _updateState(SyncState newState) {
    _state = newState;
    if (!_stateController.isClosed) {
      _stateController.add(_state);
    }
  }

  @override
  void dispose() {
    stopAutoSync();
    unawaited(_connectivitySub?.cancel());
    unawaited(_stateController.close());
  }
}
