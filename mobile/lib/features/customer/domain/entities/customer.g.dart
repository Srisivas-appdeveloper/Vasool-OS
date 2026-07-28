// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoanInformation _$LoanInformationFromJson(Map<String, dynamic> json) =>
    _LoanInformation(
      loanAmountMinor: (json['loanAmountMinor'] as num).toInt(),
      interestType: $enumDecode(_$InterestTypeEnumMap, json['interestType']),
      interestRateBasisPoints: (json['interestRateBasisPoints'] as num).toInt(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      collectionType: $enumDecode(
        _$CollectionTypeEnumMap,
        json['collectionType'],
      ),
      collectionAmountMinor: (json['collectionAmountMinor'] as num).toInt(),
      outstandingAmountMinor: (json['outstandingAmountMinor'] as num).toInt(),
      totalPaidMinor: (json['totalPaidMinor'] as num).toInt(),
      balanceMinor: (json['balanceMinor'] as num).toInt(),
    );

Map<String, dynamic> _$LoanInformationToJson(_LoanInformation instance) =>
    <String, dynamic>{
      'loanAmountMinor': instance.loanAmountMinor,
      'interestType': _$InterestTypeEnumMap[instance.interestType]!,
      'interestRateBasisPoints': instance.interestRateBasisPoints,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'collectionType': _$CollectionTypeEnumMap[instance.collectionType]!,
      'collectionAmountMinor': instance.collectionAmountMinor,
      'outstandingAmountMinor': instance.outstandingAmountMinor,
      'totalPaidMinor': instance.totalPaidMinor,
      'balanceMinor': instance.balanceMinor,
    };

const _$InterestTypeEnumMap = {
  InterestType.flat: 'flat',
  InterestType.reducingBalance: 'reducingBalance',
  InterestType.none: 'none',
};

const _$CollectionTypeEnumMap = {
  CollectionType.daily: 'daily',
  CollectionType.weekly: 'weekly',
  CollectionType.monthly: 'monthly',
  CollectionType.custom: 'custom',
};

_Customer _$CustomerFromJson(Map<String, dynamic> json) => _Customer(
  id: json['id'] as String,
  customerCode: json['customerCode'] as String,
  fullName: json['fullName'] as String,
  mobileNumber: json['mobileNumber'] as String,
  address: json['address'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
  pinCode: json['pinCode'] as String,
  status: $enumDecode(_$CustomerStatusEnumMap, json['status']),
  notes: json['notes'] as String,
  loan: LoanInformation.fromJson(json['loan'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  alternateNumber: json['alternateNumber'] as String?,
  email: json['email'] as String?,
  aadhaarNumber: json['aadhaarNumber'] as String?,
  panNumber: json['panNumber'] as String?,
  photoPath: json['photoPath'] as String?,
  deletedAt: json['deletedAt'] == null
      ? null
      : DateTime.parse(json['deletedAt'] as String),
  collectionLocations:
      (json['collectionLocations'] as List<dynamic>?)
          ?.map((e) => CollectionLocation.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <CollectionLocation>[],
);

Map<String, dynamic> _$CustomerToJson(_Customer instance) => <String, dynamic>{
  'id': instance.id,
  'customerCode': instance.customerCode,
  'fullName': instance.fullName,
  'mobileNumber': instance.mobileNumber,
  'address': instance.address,
  'city': instance.city,
  'state': instance.state,
  'pinCode': instance.pinCode,
  'status': _$CustomerStatusEnumMap[instance.status]!,
  'notes': instance.notes,
  'loan': instance.loan,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'alternateNumber': instance.alternateNumber,
  'email': instance.email,
  'aadhaarNumber': instance.aadhaarNumber,
  'panNumber': instance.panNumber,
  'photoPath': instance.photoPath,
  'deletedAt': instance.deletedAt?.toIso8601String(),
  'collectionLocations': instance.collectionLocations,
};

const _$CustomerStatusEnumMap = {
  CustomerStatus.active: 'active',
  CustomerStatus.inactive: 'inactive',
  CustomerStatus.pendingDelete: 'pendingDelete',
  CustomerStatus.archived: 'archived',
};
