import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/api/collection_api_service.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/api/settings_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

abstract interface class SyncWorker {
  Future<SyncJobResult> processJob(SyncJob job);
}

final class DefaultSyncWorker implements SyncWorker {
  DefaultSyncWorker({
    required this.customerApiService,
    required this.collectionApiService,
    required this.settingsApiService,
    required this.conflictResolver,
    required this.logger,
  });

  final CollectionApiService collectionApiService;
  final ConflictResolver conflictResolver;
  final CustomerApiService customerApiService;
  final AppLogger logger;
  final SettingsApiService settingsApiService;

  @override
  Future<SyncJobResult> processJob(SyncJob job) async {
    try {
      logger.info('Processing sync job', <String, Object?>{
        'jobId': job.jobId,
        'entityType': job.entityType,
        'operation': job.operation.name,
      });

      switch (job.entityType) {
        case 'customer':
          await _processCustomerJob(job);
        case 'collection':
          await _processCollectionJob(job);
        case 'payment':
          await _processPaymentJob(job);
        case 'settings':
          await _processSettingsJob(job);
        default:
          logger.warning('Unknown entity type in sync worker', <String, Object?>{
            'entityType': job.entityType,
          });
      }

      return SyncJobResult(
        jobId: job.jobId,
        success: true,
        status: SyncJobStatus.synced,
      );
    } on ConflictException catch (e) {
      logger.warning('Conflict detected during sync job execution', <String, Object?>{
        'jobId': job.jobId,
        'error': e.message,
      });
      final ConflictContext context = ConflictContext(
        entityType: job.entityType,
        entityId: job.entityId,
        localPayload: job.payload,
        serverPayload: e.responseBody is Map<String, Object?>
            ? e.responseBody as Map<String, Object?>
            : const <String, Object?>{},
        localTimestamp: job.createdAt,
        serverTimestamp: DateTime.now().toUtc(),
      );
      final ConflictResolutionResult resolved = conflictResolver.resolve(context);
      return SyncJobResult(
        jobId: job.jobId,
        success: true,
        status: SyncJobStatus.synced,
        conflictResolved: true,
        resolvedPayload: resolved.resolvedPayload,
      );
    } on NetworkException catch (e) {
      logger.warning('Network exception during sync job execution', <String, Object?>{
        'jobId': job.jobId,
        'error': e.message,
      });
      final bool isTransient = e is NoInternetException ||
          e is ConnectionRefusedException ||
          e is NetworkTimeoutException ||
          e is ServerErrorException ||
          e is ServiceUnavailableException ||
          e is RateLimitException;
      return SyncJobResult(
        jobId: job.jobId,
        success: false,
        status: isTransient ? SyncJobStatus.pending : SyncJobStatus.failed,
        errorMessage: e.message,
        requestUrl: _resolveRequestUrl(job),
        responseCode: e.statusCode,
        responseBody: e.responseBody != null ? e.responseBody.toString() : null,
      );
    } on Object catch (e, st) {
      logger.error('Unhandled failure in sync worker', error: e, stackTrace: st);
      return SyncJobResult(
        jobId: job.jobId,
        success: false,
        status: SyncJobStatus.failed,
        errorMessage: e.toString(),
        requestUrl: _resolveRequestUrl(job),
      );
    }
  }

  String _resolveRequestUrl(SyncJob job) => switch (job.entityType) {
        'customer' => switch (job.operation) {
            SyncOperation.delete ||
            SyncOperation.archive ||
            SyncOperation.cascadeDelete => '/api/v1/customers/${job.entityId}',
            SyncOperation.restore => '/api/v1/customers/${job.entityId}/restore',
            _ => '/api/v1/customers',
          },
        'collection' =>
          '/api/v1/collections${job.operation == SyncOperation.delete ? '/${job.entityId}' : ''}',
        _ => '/api/v1/${job.entityType}s',
      };

  Future<void> _processCustomerJob(SyncJob job) async {
    switch (job.operation) {
      case SyncOperation.create:
        await customerApiService.createCustomer(job.payload);
      case SyncOperation.update:
        await customerApiService.updateCustomer(job.entityId, job.payload);
      case SyncOperation.delete:
        await customerApiService.deleteCustomer(job.entityId);
      case SyncOperation.archive:
        await customerApiService.archiveCustomer(job.entityId);
      case SyncOperation.restore:
        await customerApiService.restoreCustomer(job.entityId);
      case SyncOperation.cascadeDelete:
        await customerApiService.cascadeDeleteCustomer(job.entityId);
    }
  }

  Future<void> _processCollectionJob(SyncJob job) async {
    switch (job.operation) {
      case SyncOperation.create:
        await collectionApiService.createCollection(job.payload);
      case SyncOperation.update:
        await collectionApiService.updateCollection(job.entityId, job.payload);
      case SyncOperation.delete:
        await collectionApiService.deleteCollection(job.entityId);
      case SyncOperation.archive:
      case SyncOperation.restore:
      case SyncOperation.cascadeDelete:
        logger.warning('Unsupported sync operation for collection job', <String, Object?>{
          'jobId': job.jobId,
          'operation': job.operation.name,
        });
    }
  }

  Future<void> _processPaymentJob(SyncJob job) async {
    await collectionApiService.recordPayment(job.entityId, job.payload);
  }

  Future<void> _processSettingsJob(SyncJob job) async {
    await settingsApiService.updateProfile(job.payload);
  }
}
