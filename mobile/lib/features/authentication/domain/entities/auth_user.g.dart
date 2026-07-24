// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthUser _$AuthUserFromJson(Map<String, dynamic> json) => _AuthUser(
  id: json['id'] as String,
  displayName: json['displayName'] as String,
  businessId: json['businessId'] as String,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  roles:
      (json['roles'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$AuthUserToJson(_AuthUser instance) => <String, dynamic>{
  'id': instance.id,
  'displayName': instance.displayName,
  'businessId': instance.businessId,
  'phone': instance.phone,
  'email': instance.email,
  'roles': instance.roles,
};
