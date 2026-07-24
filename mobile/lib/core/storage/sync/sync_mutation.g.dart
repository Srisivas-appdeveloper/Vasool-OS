// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_mutation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SyncMutation _$SyncMutationFromJson(Map<String, dynamic> json) =>
    _SyncMutation(
      id: json['id'] as String,
      businessId: json['businessId'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String,
      operation: $enumDecode(_$SyncOperationEnumMap, json['operation']),
      payload: json['payload'] as Map<String, dynamic>,
      occurredAt: DateTime.parse(json['occurredAt'] as String),
      attemptCount: (json['attemptCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$SyncMutationToJson(_SyncMutation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'businessId': instance.businessId,
      'entityType': instance.entityType,
      'entityId': instance.entityId,
      'operation': _$SyncOperationEnumMap[instance.operation]!,
      'payload': instance.payload,
      'occurredAt': instance.occurredAt.toIso8601String(),
      'attemptCount': instance.attemptCount,
    };

const _$SyncOperationEnumMap = {
  SyncOperation.create: 'create',
  SyncOperation.update: 'update',
  SyncOperation.delete: 'delete',
};
