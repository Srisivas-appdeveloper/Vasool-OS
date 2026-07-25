import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_manager.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_repository.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_scheduler.dart';
import 'package:vasool_os/core/sync/sync_service.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

final class SyncEngine {
  SyncEngine({
    required this.syncQueue,
    required this.syncWorker,
    required this.syncManager,
    required this.syncScheduler,
    required this.syncService,
    required this.syncRepository,
    required this.connectivityService,
    required this.conflictResolver,
    required this.logger,
  });

  factory SyncEngine.create({
    required SyncQueue syncQueue,
    required SyncWorker syncWorker,
    required SyncRepository syncRepository,
    required SyncConnectivityService connectivityService,
    required AppLogger logger,
    ConflictResolver? conflictResolver,
  }) {
    final ConflictResolver resolver = conflictResolver ?? const DefaultConflictResolver();
    final SyncManager manager = DefaultSyncManager(
      syncQueue: syncQueue,
      syncWorker: syncWorker,
      syncRepository: syncRepository,
      logger: logger,
    );
    final SyncScheduler scheduler = DefaultSyncScheduler(
      syncManager: manager,
      connectivityService: connectivityService,
      logger: logger,
    );
    final SyncService service = DefaultSyncService(
      syncManager: manager,
      syncScheduler: scheduler,
    );

    return SyncEngine(
      syncQueue: syncQueue,
      syncWorker: syncWorker,
      syncManager: manager,
      syncScheduler: scheduler,
      syncService: service,
      syncRepository: syncRepository,
      connectivityService: connectivityService,
      conflictResolver: resolver,
      logger: logger,
    );
  }

  final ConflictResolver conflictResolver;
  final SyncConnectivityService connectivityService;
  final AppLogger logger;
  final SyncManager syncManager;
  final SyncQueue syncQueue;
  final SyncRepository syncRepository;
  final SyncScheduler syncScheduler;
  final SyncService syncService;
  final SyncWorker syncWorker;

  void initialize() {
    logger.info('Initializing Vasool OS Offline Sync Engine');
    syncScheduler.startAutoSync();
  }

  Future<SyncBatchResult> syncNow() => syncScheduler.triggerManualSync();

  Stream<SyncState> get stateChanges => syncScheduler.stateChanges;

  SyncState get currentState => syncScheduler.currentState;

  Stream<int> watchPendingCount() => syncQueue.watchPendingCount();

  Stream<int> watchFailedCount() => syncQueue.watchFailedCount();

  void dispose() {
    syncScheduler.dispose();
  }
}
