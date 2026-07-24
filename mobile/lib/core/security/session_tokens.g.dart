// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_tokens.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SessionTokens _$SessionTokensFromJson(Map<String, dynamic> json) =>
    _SessionTokens(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      accessTokenExpiresAt: DateTime.parse(
        json['accessTokenExpiresAt'] as String,
      ),
      refreshTokenExpiresAt: json['refreshTokenExpiresAt'] == null
          ? null
          : DateTime.parse(json['refreshTokenExpiresAt'] as String),
      businessId: json['businessId'] as String?,
    );

Map<String, dynamic> _$SessionTokensToJson(
  _SessionTokens instance,
) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'refreshToken': instance.refreshToken,
  'accessTokenExpiresAt': instance.accessTokenExpiresAt.toIso8601String(),
  'refreshTokenExpiresAt': instance.refreshTokenExpiresAt?.toIso8601String(),
  'businessId': instance.businessId,
};
