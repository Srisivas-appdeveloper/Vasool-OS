import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';
import 'package:vasool_os/core/sync/sync_engine.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_repository.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

final Provider<SyncQueue> syncQueueProvider = Provider<SyncQueue>((Ref ref) {
  final Box<Object?> pendingBox = Hive.box<Object?>('pending_changes');
  return HiveSyncQueue(pendingBox);
});

final Provider<SyncRepository> syncRepositoryProvider =
    Provider<SyncRepository>((Ref ref) {
  final Box<Object?> preferencesBox = Hive.box<Object?>('preferences');
  return HiveSyncRepository(preferencesBox);
});

final Provider<SyncConnectivityService> syncConnectivityServiceProvider =
    Provider<SyncConnectivityService>((Ref ref) {
  return EnhancedSyncConnectivityService();
});

final Provider<ConflictResolver> conflictResolverProvider =
    Provider<ConflictResolver>((Ref ref) {
  return const DefaultConflictResolver();
});

final Provider<SyncWorker> syncWorkerProvider = Provider<SyncWorker>((Ref ref) {
  return DefaultSyncWorker(
    customerApiService: ref.watch(customerApiServiceProvider),
    collectionApiService: ref.watch(collectionApiServiceProvider),
    authApiService: ref.watch(authApiServiceProvider),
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
  ref.onDispose(engine.dispose);
  return engine;
});

final StreamProvider<SyncState> syncStatusProvider = StreamProvider<SyncState>(
  (Ref ref) => ref.watch(syncEngineProvider).stateChanges,
);

final StreamProvider<int> pendingSyncCountProvider = StreamProvider<int>(
  (Ref ref) => ref.watch(syncEngineProvider).watchPendingCount(),
);

final StreamProvider<int> failedSyncCountProvider = StreamProvider<int>(
  (Ref ref) => ref.watch(syncEngineProvider).watchFailedCount(),
);

final FutureProvider<DateTime?> lastSyncTimeProvider = FutureProvider<DateTime?>(
  (Ref ref) => ref.watch(syncRepositoryProvider).getLastSyncTime(),
);
