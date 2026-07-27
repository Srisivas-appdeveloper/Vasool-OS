// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CollectionLocation _$CollectionLocationFromJson(Map<String, dynamic> json) =>
    _CollectionLocation(
      id: json['id'] as String,
      type: $enumDecode(_$CollectionLocationTypeEnumMap, json['type']),
      label: json['label'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      pinCode: json['pinCode'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isDefault: json['isDefault'] as bool? ?? false,
    );

Map<String, dynamic> _$CollectionLocationToJson(_CollectionLocation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$CollectionLocationTypeEnumMap[instance.type]!,
      'label': instance.label,
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'pinCode': instance.pinCode,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'isDefault': instance.isDefault,
    };

const _$CollectionLocationTypeEnumMap = {
  CollectionLocationType.shop: 'shop',
  CollectionLocationType.home: 'home',
  CollectionLocationType.office: 'office',
  CollectionLocationType.market: 'market',
  CollectionLocationType.other: 'other',
};
