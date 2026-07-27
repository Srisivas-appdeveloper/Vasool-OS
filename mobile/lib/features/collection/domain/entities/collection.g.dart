// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Collection _$CollectionFromJson(Map<String, dynamic> json) => _Collection(
  id: json['id'] as String,
  collectionCode: json['collectionCode'] as String,
  customerId: json['customerId'] as String,
  scheduledDate: DateTime.parse(json['scheduledDate'] as String),
  dueAmountMinor: (json['dueAmountMinor'] as num).toInt(),
  paidAmountMinor: (json['paidAmountMinor'] as num).toInt(),
  remainingAmountMinor: (json['remainingAmountMinor'] as num).toInt(),
  status: $enumDecode(_$PaymentStatusEnumMap, json['status']),
  paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
  collectorId: json['collectorId'] as String,
  notes: json['notes'] as String,
  syncStatus: $enumDecode(_$CollectionSyncStatusEnumMap, json['syncStatus']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  paymentDate: json['paymentDate'] == null
      ? null
      : DateTime.parse(json['paymentDate'] as String),
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  lastSyncError: json['lastSyncError'] as String?,
  syncAttemptCount: (json['syncAttemptCount'] as num?)?.toInt() ?? 0,
  skipReason: $enumDecodeNullable(
    _$CollectionSkipReasonEnumMap,
    json['skipReason'],
  ),
);

Map<String, dynamic> _$CollectionToJson(_Collection instance) =>
    <String, dynamic>{
      'id': instance.id,
      'collectionCode': instance.collectionCode,
      'customerId': instance.customerId,
      'scheduledDate': instance.scheduledDate.toIso8601String(),
      'dueAmountMinor': instance.dueAmountMinor,
      'paidAmountMinor': instance.paidAmountMinor,
      'remainingAmountMinor': instance.remainingAmountMinor,
      'status': _$PaymentStatusEnumMap[instance.status]!,
      'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
      'collectorId': instance.collectorId,
      'notes': instance.notes,
      'syncStatus': _$CollectionSyncStatusEnumMap[instance.syncStatus]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'paymentDate': instance.paymentDate?.toIso8601String(),
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'lastSyncError': instance.lastSyncError,
      'syncAttemptCount': instance.syncAttemptCount,
      'skipReason': _$CollectionSkipReasonEnumMap[instance.skipReason],
    };

const _$PaymentStatusEnumMap = {
  PaymentStatus.pending: 'pending',
  PaymentStatus.paid: 'paid',
  PaymentStatus.partial: 'partial',
  PaymentStatus.missed: 'missed',
  PaymentStatus.cancelled: 'cancelled',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.upi: 'upi',
  PaymentMethod.bankTransfer: 'bankTransfer',
  PaymentMethod.card: 'card',
  PaymentMethod.other: 'other',
};

const _$CollectionSyncStatusEnumMap = {
  CollectionSyncStatus.pending: 'pending',
  CollectionSyncStatus.synced: 'synced',
  CollectionSyncStatus.failed: 'failed',
};

const _$CollectionSkipReasonEnumMap = {
  CollectionSkipReason.shopClosed: 'shopClosed',
  CollectionSkipReason.customerNotAvailable: 'customerNotAvailable',
  CollectionSkipReason.willPayLater: 'willPayLater',
  CollectionSkipReason.phoneSwitchedOff: 'phoneSwitchedOff',
  CollectionSkipReason.requestedEveningVisit: 'requestedEveningVisit',
};
