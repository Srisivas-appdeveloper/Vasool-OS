import 'package:equatable/equatable.dart';

enum SyncJobStatus {
  pending,
  syncing,
  synced,
  failed,
  conflict,
  cancelled,
}

enum SyncPriority {
  high,
  medium,
  low,
}

enum SyncEngineStatus {
  idle,
  syncing,
  paused,
  offline,
  error,
}

class SyncState extends Equatable {
  const SyncState({
    this.status = SyncEngineStatus.idle,
    this.pendingCount = 0,
    this.failedCount = 0,
    this.syncedCount = 0,
    this.lastSyncTime,
    this.currentJobId,
    this.lastErrorMessage,
  });

  final SyncEngineStatus status;
  final int pendingCount;
  final int failedCount;
  final int syncedCount;
  final DateTime? lastSyncTime;
  final String? currentJobId;
  final String? lastErrorMessage;

  bool get isSyncing => status == SyncEngineStatus.syncing;
  bool get isOffline => status == SyncEngineStatus.offline;
  bool get hasPending => pendingCount > 0;
  bool get hasFailed => failedCount > 0;

  SyncState copyWith({
    SyncEngineStatus? status,
    int? pendingCount,
    int? failedCount,
    int? syncedCount,
    DateTime? lastSyncTime,
    String? currentJobId,
    String? lastErrorMessage,
  }) =>
      SyncState(
        status: status ?? this.status,
        pendingCount: pendingCount ?? this.pendingCount,
        failedCount: failedCount ?? this.failedCount,
        syncedCount: syncedCount ?? this.syncedCount,
        lastSyncTime: lastSyncTime ?? this.lastSyncTime,
        currentJobId: currentJobId ?? this.currentJobId,
        lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      );

  @override
  List<Object?> get props => <Object?>[
        status,
        pendingCount,
        failedCount,
        syncedCount,
        lastSyncTime,
        currentJobId,
        lastErrorMessage,
      ];
}
