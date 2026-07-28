import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

enum SyncOperation {
  create,
  update,
  delete,
  archive,
  restore,
  cascadeDelete,
}

class SyncJob extends Equatable {
  const SyncJob({
    required this.jobId,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    required this.priority,
    required this.createdAt,
    this.retryCount = 0,
    this.status = SyncJobStatus.pending,
    this.lastAttempt,
    this.errorMessage,
    this.serverVersion,
    this.requestUrl,
    this.responseCode,
    this.responseBody,
  });

  factory SyncJob.fromJson(Map<String, Object?> json) => SyncJob(
        jobId: json['jobId'] as String? ?? json['id'] as String? ?? '',
        entityType: json['entityType'] as String? ?? '',
        entityId: json['entityId'] as String? ?? '',
        operation: SyncOperation.values.firstWhere(
          (e) => e.name == (json['operation'] as String?),
          orElse: () => SyncOperation.create,
        ),
        payload: (json['payload'] as Map<Object?, Object?>?)?.map(
              (key, value) => MapEntry(key.toString(), value),
            ) ??
            const <String, Object?>{},
        priority: SyncPriority.values.firstWhere(
          (e) => e.name == (json['priority'] as String?),
          orElse: () => _defaultPriority(json['entityType'] as String?),
        ),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now().toUtc(),
        retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
        status: SyncJobStatus.values.firstWhere(
          (e) => e.name == (json['status'] as String?),
          orElse: () => SyncJobStatus.pending,
        ),
        lastAttempt: json['lastAttempt'] != null
            ? DateTime.parse(json['lastAttempt'] as String)
            : null,
        errorMessage: json['errorMessage'] as String?,
        serverVersion: (json['serverVersion'] as num?)?.toInt(),
        requestUrl: json['requestUrl'] as String?,
        responseCode: (json['responseCode'] as num?)?.toInt(),
        responseBody: json['responseBody'] as String?,
      );

  final String jobId;
  final String entityType;
  final String entityId;
  final SyncOperation operation;
  final Map<String, Object?> payload;
  final SyncPriority priority;
  final int retryCount;
  final SyncJobStatus status;
  final DateTime createdAt;
  final DateTime? lastAttempt;
  final String? errorMessage;
  final int? serverVersion;
  final String? requestUrl;
  final int? responseCode;
  final String? responseBody;

  static SyncPriority _defaultPriority(String? entityType) => switch (entityType) {
        'auth' || 'payment' => SyncPriority.high,
        'customer' || 'collection' => SyncPriority.medium,
        _ => SyncPriority.low,
      };

  SyncJob copyWith({
    String? jobId,
    String? entityType,
    String? entityId,
    SyncOperation? operation,
    Map<String, Object?>? payload,
    SyncPriority? priority,
    int? retryCount,
    SyncJobStatus? status,
    DateTime? createdAt,
    DateTime? lastAttempt,
    String? errorMessage,
    int? serverVersion,
    String? requestUrl,
    int? responseCode,
    String? responseBody,
  }) =>
      SyncJob(
        jobId: jobId ?? this.jobId,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        operation: operation ?? this.operation,
        payload: payload ?? this.payload,
        priority: priority ?? this.priority,
        retryCount: retryCount ?? this.retryCount,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        lastAttempt: lastAttempt ?? this.lastAttempt,
        errorMessage: errorMessage ?? this.errorMessage,
        serverVersion: serverVersion ?? this.serverVersion,
        requestUrl: requestUrl ?? this.requestUrl,
        responseCode: responseCode ?? this.responseCode,
        responseBody: responseBody ?? this.responseBody,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'jobId': jobId,
        'entityType': entityType,
        'entityId': entityId,
        'operation': operation.name,
        'payload': payload,
        'priority': priority.name,
        'retryCount': retryCount,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'lastAttempt': lastAttempt?.toIso8601String(),
        'errorMessage': errorMessage,
        'serverVersion': serverVersion,
        'requestUrl': requestUrl,
        'responseCode': responseCode,
        'responseBody': responseBody,
      };

  @override
  List<Object?> get props => <Object?>[
        jobId,
        entityType,
        entityId,
        operation,
        payload,
        priority,
        retryCount,
        status,
        createdAt,
        lastAttempt,
        errorMessage,
        serverVersion,
        requestUrl,
        responseCode,
        responseBody,
      ];
}

abstract interface class SyncQueue {
  Future<void> enqueue(SyncJob job);

  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority});

  Future<List<SyncJob>> failed({int limit = 50});

  Future<void> updateJob(SyncJob job);

  Future<void> removeJob(String jobId);

  Future<void> clearAll();

  Stream<int> watchPendingCount();

  Stream<int> watchFailedCount();
}

final class HiveSyncQueue implements SyncQueue {
  HiveSyncQueue(this._box);

  final Box<Object?> _box;

  @override
  Future<void> enqueue(SyncJob job) => _box.put(job.jobId, job.toJson());

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async {
    final List<SyncJob> jobs = _box.values
        .whereType<Map<Object?, Object?>>()
        .map((e) => SyncJob.fromJson(e.map((k, v) => MapEntry(k.toString(), v))))
        .where((j) => j.status == SyncJobStatus.pending || j.status == SyncJobStatus.syncing)
        .where((j) => priority == null || j.priority == priority)
        .toList()
      ..sort((a, b) {
        final int priorityComp = a.priority.index.compareTo(b.priority.index);
        if (priorityComp != 0) return priorityComp;
        return a.createdAt.compareTo(b.createdAt);
      });
    return jobs.take(limit).toList(growable: false);
  }

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async {
    final List<SyncJob> jobs = _box.values
        .whereType<Map<Object?, Object?>>()
        .map((e) => SyncJob.fromJson(e.map((k, v) => MapEntry(k.toString(), v))))
        .where((j) => j.status == SyncJobStatus.failed || j.status == SyncJobStatus.conflict)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return jobs.take(limit).toList(growable: false);
  }

  @override
  Future<void> updateJob(SyncJob job) => _box.put(job.jobId, job.toJson());

  @override
  Future<void> removeJob(String jobId) => _box.delete(jobId);

  @override
  Future<void> clearAll() => _box.clear();

  @override
  Stream<int> watchPendingCount() async* {
    yield _countPending();
    await for (final BoxEvent _ in _box.watch()) {
      yield _countPending();
    }
  }

  @override
  Stream<int> watchFailedCount() async* {
    yield _countFailed();
    await for (final BoxEvent _ in _box.watch()) {
      yield _countFailed();
    }
  }

  int _countPending() => _box.values
      .whereType<Map<Object?, Object?>>()
      .map((e) => SyncJob.fromJson(e.map((k, v) => MapEntry(k.toString(), v))))
      .where((j) => j.status == SyncJobStatus.pending || j.status == SyncJobStatus.syncing)
      .length;

  int _countFailed() => _box.values
      .whereType<Map<Object?, Object?>>()
      .map((e) => SyncJob.fromJson(e.map((k, v) => MapEntry(k.toString(), v))))
      .where((j) => j.status == SyncJobStatus.failed || j.status == SyncJobStatus.conflict)
      .length;
}
