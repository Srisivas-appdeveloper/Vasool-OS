import 'package:equatable/equatable.dart';
import 'package:vasool_os/core/storage/sync/sync_mutation.dart';

enum ConflictDecision { acceptLocal, acceptRemote, merge, requireReview }

final class SyncConflict extends Equatable {
  const SyncConflict({
    required this.localMutation,
    required this.remoteVersion,
    required this.remoteUpdatedAt,
  });

  final SyncMutation localMutation;
  final Map<String, Object?> remoteVersion;
  final DateTime remoteUpdatedAt;

  @override
  List<Object?> get props => <Object?>[
    localMutation,
    remoteVersion,
    remoteUpdatedAt,
  ];
}

final class ConflictResolution extends Equatable {
  const ConflictResolution({
    required this.decision,
    this.mergedPayload,
    this.reason,
  });

  final ConflictDecision decision;
  final Map<String, Object?>? mergedPayload;
  final String? reason;

  @override
  List<Object?> get props => <Object?>[decision, mergedPayload, reason];
}

abstract interface class ConflictResolver {
  Future<ConflictResolution> resolve(SyncConflict conflict);
}
