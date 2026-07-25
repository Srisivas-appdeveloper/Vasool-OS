import 'package:vasool_os/core/sync/sync_manager.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_scheduler.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

abstract interface class SyncService {
  Future<void> enqueueCustomerMutation({
    required String jobId,
    required String customerId,
    required SyncOperation operation,
    required Map<String, Object?> payload,
  });

  Future<void> enqueueCollectionMutation({
    required String jobId,
    required String collectionId,
    required SyncOperation operation,
    required Map<String, Object?> payload,
  });

  Future<void> enqueuePaymentMutation({
    required String jobId,
    required String collectionId,
    required Map<String, Object?> payload,
  });

  Future<SyncBatchResult> syncNow();

  Stream<SyncState> get stateChanges;

  SyncState get currentState;
}

final class DefaultSyncService implements SyncService {
  DefaultSyncService({
    required this.syncManager,
    required this.syncScheduler,
  });

  final SyncManager syncManager;
  final SyncScheduler syncScheduler;

  @override
  Future<void> enqueueCustomerMutation({
    required String jobId,
    required String customerId,
    required SyncOperation operation,
    required Map<String, Object?> payload,
  }) async {
    final SyncJob job = SyncJob(
      jobId: jobId,
      entityType: 'customer',
      entityId: customerId,
      operation: operation,
      payload: payload,
      priority: SyncPriority.medium,
      createdAt: DateTime.now().toUtc(),
    );
    await syncManager.enqueueJob(job);
  }

  @override
  Future<void> enqueueCollectionMutation({
    required String jobId,
    required String collectionId,
    required SyncOperation operation,
    required Map<String, Object?> payload,
  }) async {
    final SyncJob job = SyncJob(
      jobId: jobId,
      entityType: 'collection',
      entityId: collectionId,
      operation: operation,
      payload: payload,
      priority: SyncPriority.medium,
      createdAt: DateTime.now().toUtc(),
    );
    await syncManager.enqueueJob(job);
  }

  @override
  Future<void> enqueuePaymentMutation({
    required String jobId,
    required String collectionId,
    required Map<String, Object?> payload,
  }) async {
    final SyncJob job = SyncJob(
      jobId: jobId,
      entityType: 'payment',
      entityId: collectionId,
      operation: SyncOperation.create,
      payload: payload,
      priority: SyncPriority.high,
      createdAt: DateTime.now().toUtc(),
    );
    await syncManager.enqueueJob(job);
  }

  @override
  Future<SyncBatchResult> syncNow() => syncScheduler.triggerManualSync();

  @override
  Stream<SyncState> get stateChanges => syncScheduler.stateChanges;

  @override
  SyncState get currentState => syncScheduler.currentState;
}
