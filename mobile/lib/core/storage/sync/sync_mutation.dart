import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_mutation.freezed.dart';
part 'sync_mutation.g.dart';

enum SyncOperation { create, update, delete }

@freezed
abstract class SyncMutation with _$SyncMutation {
  const factory SyncMutation({
    required String id,
    required String businessId,
    required String entityType,
    required String entityId,
    required SyncOperation operation,
    required Map<String, Object?> payload,
    required DateTime occurredAt,
    @Default(0) int attemptCount,
  }) = _SyncMutation;

  factory SyncMutation.fromJson(Map<String, Object?> json) =>
      _$SyncMutationFromJson(json);
}
