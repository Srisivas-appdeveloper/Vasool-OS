import 'dart:async';
import 'dart:math';

import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_repository.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

abstract interface class SyncManager {
  Future<SyncBatchResult> executeSyncBatch({
    int batchSize = 50,
    SyncPriority? priorityFilter,
  });

  Future<void> enqueueJob(SyncJob job);

  Future<void> retryFailedJobs();

  Future<void> retryJob(String jobId);
}

final class DefaultSyncManager implements SyncManager {
  DefaultSyncManager({
    required this.syncQueue,
    required this.syncWorker,
    required this.syncRepository,
    required this.logger,
    this.maxRetryCount = 3,
  });

  final AppLogger logger;
  final int maxRetryCount;
  final SyncQueue syncQueue;
  final SyncRepository syncRepository;
  final SyncWorker syncWorker;

  bool _isProcessing = false;

  @override
  Future<void> enqueueJob(SyncJob job) async {
    await syncQueue.enqueue(job);
    logger.info('Sync job enqueued', <String, Object?>{
      'jobId': job.jobId,
      'entityType': job.entityType,
      'priority': job.priority.name,
    });
  }

  @override
  Future<SyncBatchResult> executeSyncBatch({
    int batchSize = 50,
    SyncPriority? priorityFilter,
  }) async {
    if (_isProcessing) {
      return const SyncBatchResult(
        totalProcessed: 0,
        succeededCount: 0,
        failedCount: 0,
        conflictsResolvedCount: 0,
        duration: Duration.zero,
        jobResults: <SyncJobResult>[],
      );
    }

    _isProcessing = true;
    final Stopwatch stopwatch = Stopwatch()..start();
    final List<SyncJobResult> results = <SyncJobResult>[];
    int succeeded = 0;
    int failed = 0;
    int conflictsResolved = 0;

    try {
      final List<SyncJob> pendingJobs = await syncQueue.pending(
        limit: batchSize,
        priority: priorityFilter,
      );

      for (final SyncJob job in pendingJobs) {
        // A job found in `syncing` state was interrupted mid-flight (app
        // killed, process crashed). The queue's pending() includes syncing
        // jobs precisely so they are retried here — never leaving anything
        // stuck in "syncing" forever. Log the recovery for traceability.
        if (job.status == SyncJobStatus.syncing) {
          logger.warning('Recovering sync job interrupted in syncing state', <String, Object?>{
            'jobId': job.jobId,
            'entityType': job.entityType,
            'operation': job.operation.name,
            'lastAttempt': job.lastAttempt?.toIso8601String(),
          });
        }
        if (_shouldDelayRetry(job)) {
          logger.info('Skipping retry for job due to backoff delay', <String, Object?>{
            'jobId': job.jobId,
            'retryCount': job.retryCount,
          });
          continue;
        }

        final SyncJob syncingJob = job.copyWith(
          status: SyncJobStatus.syncing,
          lastAttempt: DateTime.now().toUtc(),
        );
        await syncQueue.updateJob(syncingJob);

        final SyncJobResult result = await syncWorker.processJob(syncingJob);
        results.add(result);

        if (result.success) {
          succeeded += 1;
          if (result.conflictResolved) {
            conflictsResolved += 1;
          }
          await syncQueue.removeJob(job.jobId);
        } else {
          failed += 1;
          final int newRetryCount = job.retryCount + 1;
          final bool retryExhausted = newRetryCount >= maxRetryCount;
          final SyncJob updated = SyncJob(
            jobId: job.jobId,
            entityType: job.entityType,
            entityId: job.entityId,
            operation: job.operation,
            payload: job.payload,
            priority: job.priority,
            createdAt: job.createdAt,
            retryCount: newRetryCount,
            status: retryExhausted ? SyncJobStatus.failed : result.status,
            errorMessage: result.errorMessage,
            lastAttempt: DateTime.now().toUtc(),
            serverVersion: job.serverVersion,
            requestUrl: result.requestUrl ?? job.requestUrl,
            responseCode: result.responseCode ?? job.responseCode,
            responseBody: result.responseBody ?? job.responseBody,
          );
          await syncQueue.updateJob(updated);
        }
      }

      stopwatch.stop();
      if (succeeded > 0) {
        await syncRepository.saveLastSyncTime(DateTime.now().toUtc());
      }

      return SyncBatchResult(
        totalProcessed: results.length,
        succeededCount: succeeded,
        failedCount: failed,
        conflictsResolvedCount: conflictsResolved,
        duration: stopwatch.elapsed,
        jobResults: results,
      );
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Future<void> retryFailedJobs() async {
    final List<SyncJob> failed = await syncQueue.failed(limit: 100);
    for (final SyncJob job in failed) {
      final SyncJob reset = job.copyWith(
        status: SyncJobStatus.pending,
        retryCount: 0,
        errorMessage: null,
      );
      await syncQueue.updateJob(reset);
    }
  }

  @override
  Future<void> retryJob(String jobId) async {
    final List<SyncJob> failed = await syncQueue.failed(limit: 100);
    for (final SyncJob job in failed) {
      if (job.jobId == jobId) {
        final SyncJob reset = job.copyWith(
          status: SyncJobStatus.pending,
          retryCount: 0,
          errorMessage: null,
        );
        await syncQueue.updateJob(reset);
        break;
      }
    }
  }

  bool _shouldDelayRetry(SyncJob job) {
    if (job.retryCount == 0 || job.lastAttempt == null) {
      return false;
    }
    final int delaySeconds = calculateBackoffDelaySeconds(job.retryCount);
    final DateTime retryThreshold = job.lastAttempt!.add(
      Duration(seconds: delaySeconds),
    );
    return DateTime.now().toUtc().isBefore(retryThreshold);
  }

  int calculateBackoffDelaySeconds(int attemptCount) {
    if (attemptCount <= 0) return 0;
    // Exponential backoff: 2^attempt, max 300s (5 minutes)
    return min(300, pow(2, attemptCount).toInt());
  }
}
