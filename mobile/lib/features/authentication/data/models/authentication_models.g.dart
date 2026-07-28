// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'authentication_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginRequestModel _$LoginRequestModelFromJson(Map<String, dynamic> json) =>
    _LoginRequestModel(
      identifier: json['identifier'] as String,
      password: json['password'] as String,
      deviceId: json['device_id'] as String,
    );

Map<String, dynamic> _$LoginRequestModelToJson(_LoginRequestModel instance) =>
    <String, dynamic>{
      'identifier': instance.identifier,
      'password': instance.password,
      'device_id': instance.deviceId,
    };

_RegisterBusinessRequestModel _$RegisterBusinessRequestModelFromJson(
  Map<String, dynamic> json,
) => _RegisterBusinessRequestModel(
  businessName: json['business_name'] as String,
  businessType: json['business_type'] as String,
  businessMobile: json['business_mobile'] as String,
  fullName: json['full_name'] as String,
  adminMobile: json['admin_mobile'] as String,
  username: json['username'] as String,
  password: json['password'] as String,
  deviceId: json['device_id'] as String,
  businessEmail: json['business_email'] as String?,
  gstNumber: json['gst_number'] as String?,
  address: json['address'] as String?,
  city: json['city'] as String?,
  state: json['state'] as String?,
  country: json['country'] as String?,
  pinCode: json['pin_code'] as String?,
  adminEmail: json['admin_email'] as String?,
);

Map<String, dynamic> _$RegisterBusinessRequestModelToJson(
  _RegisterBusinessRequestModel instance,
) => <String, dynamic>{
  'business_name': instance.businessName,
  'business_type': instance.businessType,
  'business_mobile': instance.businessMobile,
  'full_name': instance.fullName,
  'admin_mobile': instance.adminMobile,
  'username': instance.username,
  'password': instance.password,
  'device_id': instance.deviceId,
  'business_email': instance.businessEmail,
  'gst_number': instance.gstNumber,
  'address': instance.address,
  'city': instance.city,
  'state': instance.state,
  'country': instance.country,
  'pin_code': instance.pinCode,
  'admin_email': instance.adminEmail,
};

_RefreshTokenRequestModel _$RefreshTokenRequestModelFromJson(
  Map<String, dynamic> json,
) => _RefreshTokenRequestModel(
  refreshToken: json['refresh_token'] as String,
  deviceId: json['device_id'] as String,
);

Map<String, dynamic> _$RefreshTokenRequestModelToJson(
  _RefreshTokenRequestModel instance,
) => <String, dynamic>{
  'refresh_token': instance.refreshToken,
  'device_id': instance.deviceId,
};

_AuthUserModel _$AuthUserModelFromJson(Map<String, dynamic> json) =>
    _AuthUserModel(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      businessId: json['business_id'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      roles:
          (json['roles'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
    );

Map<String, dynamic> _$AuthUserModelToJson(_AuthUserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'display_name': instance.displayName,
      'business_id': instance.businessId,
      'phone': instance.phone,
      'email': instance.email,
      'roles': instance.roles,
    };

_SessionTokensModel _$SessionTokensModelFromJson(Map<String, dynamic> json) =>
    _SessionTokensModel(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      accessTokenExpiresAt: DateTime.parse(
        json['access_token_expires_at'] as String,
      ),
      refreshTokenExpiresAt: json['refresh_token_expires_at'] == null
          ? null
          : DateTime.parse(json['refresh_token_expires_at'] as String),
      businessId: json['business_id'] as String?,
    );

Map<String, dynamic> _$SessionTokensModelToJson(
  _SessionTokensModel instance,
) => <String, dynamic>{
  'access_token': instance.accessToken,
  'refresh_token': instance.refreshToken,
  'access_token_expires_at': instance.accessTokenExpiresAt.toIso8601String(),
  'refresh_token_expires_at': instance.refreshTokenExpiresAt?.toIso8601String(),
  'business_id': instance.businessId,
};

_AuthenticationResponseModel _$AuthenticationResponseModelFromJson(
  Map<String, dynamic> json,
) => _AuthenticationResponseModel(
  user: AuthUserModel.fromJson(json['user'] as Map<String, dynamic>),
  tokens: SessionTokensModel.fromJson(json['tokens'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AuthenticationResponseModelToJson(
  _AuthenticationResponseModel instance,
) => <String, dynamic>{'user': instance.user, 'tokens': instance.tokens};
