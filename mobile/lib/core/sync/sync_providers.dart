import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_engine.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_repository.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

final Provider<SyncQueue> syncQueueProvider = Provider<SyncQueue>((Ref ref) {
  return HiveSyncQueue(ref.watch(localDatabaseProvider).syncQueue);
});

final Provider<SyncRepository> syncRepositoryProvider =
    Provider<SyncRepository>((Ref ref) {
      return HiveSyncRepository(ref.watch(localDatabaseProvider).preferences);
    });

final Provider<SyncConnectivityService> syncConnectivityServiceProvider =
    Provider<SyncConnectivityService>((Ref ref) {
      return EnhancedSyncConnectivityService(
        reachabilityService: ref.watch(backendReachabilityServiceProvider),
        logger: ref.watch(appLoggerProvider),
      );
    });

final Provider<ConflictResolver> conflictResolverProvider =
    Provider<ConflictResolver>((Ref ref) {
      return const DefaultConflictResolver();
    });

final Provider<SyncWorker> syncWorkerProvider = Provider<SyncWorker>((Ref ref) {
  return DefaultSyncWorker(
    customerApiService: ref.watch(customerApiServiceProvider),
    collectionApiService: ref.watch(collectionApiServiceProvider),
    settingsApiService: ref.watch(settingsApiServiceProvider),
    conflictResolver: ref.watch(conflictResolverProvider),
    logger: ref.watch(appLoggerProvider),
  );
});

final Provider<SyncEngine> syncEngineProvider = Provider<SyncEngine>((Ref ref) {
  final SyncEngine engine = SyncEngine.create(
    syncQueue: ref.watch(syncQueueProvider),
    syncWorker: ref.watch(syncWorkerProvider),
    syncRepository: ref.watch(syncRepositoryProvider),
    connectivityService: ref.watch(syncConnectivityServiceProvider),
    logger: ref.watch(appLoggerProvider),
    conflictResolver: ref.watch(conflictResolverProvider),
  );
  engine.initialize();
  ref.onDispose(engine.dispose);
  return engine;
});

/// The single gate every repository wires its sync-trigger through. Null
/// when [AppConfig.shouldSyncWithBackend] is false — repositories already
/// treat a null `SyncEngine` as "never attempt a network sync," so this is
/// the only place that needs to know about the offline-first product-stage
/// switch. Flipping `ENABLE_BACKEND_SYNC` back on later is the only change
/// needed to resume real syncing; nothing downstream has to change.
final Provider<SyncEngine?> gatedSyncEngineProvider = Provider<SyncEngine?>((
  Ref ref,
) {
  if (!ref.watch(appConfigProvider).shouldSyncWithBackend) {
    return null;
  }
  return ref.watch(syncEngineProvider);
});

// These three route through [gatedSyncEngineProvider] rather than
// [syncEngineProvider] directly — otherwise UI that only reads status
// (e.g. the dashboard's sync banner) would instantiate and reflect a live
// `SyncEngine` even with backend sync disabled, showing a misleading
// "Online" state despite no sync ever running.
final StreamProvider<SyncState> syncStatusProvider = StreamProvider<SyncState>(
  (Ref ref) {
    final SyncEngine? engine = ref.watch(gatedSyncEngineProvider);
    if (engine == null) {
      return Stream<SyncState>.value(
        const SyncState(status: SyncEngineStatus.offline),
      );
    }
    return engine.stateChanges;
  },
);

final StreamProvider<int> pendingSyncCountProvider = StreamProvider<int>((
  Ref ref,
) {
  final SyncEngine? engine = ref.watch(gatedSyncEngineProvider);
  if (engine == null) {
    return Stream<int>.value(0);
  }
  return engine.watchPendingCount();
});

final StreamProvider<int> failedSyncCountProvider = StreamProvider<int>((
  Ref ref,
) {
  final SyncEngine? engine = ref.watch(gatedSyncEngineProvider);
  if (engine == null) {
    return Stream<int>.value(0);
  }
  return engine.watchFailedCount();
});

final FutureProvider<DateTime?> lastSyncTimeProvider =
    FutureProvider<DateTime?>(
      (Ref ref) => ref.watch(syncRepositoryProvider).getLastSyncTime(),
    );
