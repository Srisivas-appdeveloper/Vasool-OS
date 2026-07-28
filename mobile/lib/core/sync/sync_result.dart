import 'package:equatable/equatable.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

class SyncJobResult extends Equatable {
  const SyncJobResult({
    required this.jobId,
    required this.success,
    required this.status,
    this.errorMessage,
    this.conflictResolved = false,
    this.resolvedPayload,
    this.requestUrl,
    this.responseCode,
    this.responseBody,
  });

  final String jobId;
  final bool success;
  final SyncJobStatus status;
  final String? errorMessage;
  final bool conflictResolved;
  final Map<String, Object?>? resolvedPayload;
  final String? requestUrl;
  final int? responseCode;
  final String? responseBody;

  @override
  List<Object?> get props => <Object?>[
        jobId,
        success,
        status,
        errorMessage,
        conflictResolved,
        resolvedPayload,
        requestUrl,
        responseCode,
        responseBody,
      ];
}

class SyncBatchResult extends Equatable {
  const SyncBatchResult({
    required this.totalProcessed,
    required this.succeededCount,
    required this.failedCount,
    required this.conflictsResolvedCount,
    required this.duration,
    required this.jobResults,
  });

  final int totalProcessed;
  final int succeededCount;
  final int failedCount;
  final int conflictsResolvedCount;
  final Duration duration;
  final List<SyncJobResult> jobResults;

  bool get isFullSuccess => failedCount == 0 && totalProcessed > 0;

  @override
  List<Object?> get props => <Object?>[
        totalProcessed,
        succeededCount,
        failedCount,
        conflictsResolvedCount,
        duration,
        jobResults,
      ];
}
