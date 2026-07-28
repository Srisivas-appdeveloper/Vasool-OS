import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';

part 'authentication_models.freezed.dart';
part 'authentication_models.g.dart';

@freezed
abstract class LoginRequestModel with _$LoginRequestModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory LoginRequestModel({
    required String identifier,
    required String password,
    required String deviceId,
  }) = _LoginRequestModel;

  factory LoginRequestModel.fromJson(Map<String, Object?> json) =>
      _$LoginRequestModelFromJson(json);
}

@freezed
abstract class RegisterBusinessRequestModel with _$RegisterBusinessRequestModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory RegisterBusinessRequestModel({
    required String businessName,
    required String businessType,
    required String businessMobile,
    required String fullName,
    required String adminMobile,
    required String username,
    required String password,
    required String deviceId,
    String? businessEmail,
    String? gstNumber,
    String? address,
    String? city,
    String? state,
    String? country,
    String? pinCode,
    String? adminEmail,
  }) = _RegisterBusinessRequestModel;

  factory RegisterBusinessRequestModel.fromJson(Map<String, Object?> json) =>
      _$RegisterBusinessRequestModelFromJson(json);
}

@freezed
abstract class RefreshTokenRequestModel with _$RefreshTokenRequestModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory RefreshTokenRequestModel({
    required String refreshToken,
    required String deviceId,
  }) = _RefreshTokenRequestModel;

  factory RefreshTokenRequestModel.fromJson(Map<String, Object?> json) =>
      _$RefreshTokenRequestModelFromJson(json);
}

@freezed
abstract class AuthUserModel with _$AuthUserModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory AuthUserModel({
    required String id,
    required String displayName,
    required String businessId,
    String? phone,
    String? email,
    @Default(<String>[]) List<String> roles,
  }) = _AuthUserModel;

  const AuthUserModel._();

  factory AuthUserModel.fromJson(Map<String, Object?> json) =>
      _$AuthUserModelFromJson(json);

  AuthUser toDomain() => AuthUser(
    id: id,
    displayName: displayName,
    businessId: businessId,
    phone: phone,
    email: email,
    roles: roles,
  );
}

@freezed
abstract class SessionTokensModel with _$SessionTokensModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory SessionTokensModel({
    required String accessToken,
    required String refreshToken,
    required DateTime accessTokenExpiresAt,
    DateTime? refreshTokenExpiresAt,
    String? businessId,
  }) = _SessionTokensModel;

  const SessionTokensModel._();

  factory SessionTokensModel.fromJson(Map<String, Object?> json) =>
      _$SessionTokensModelFromJson(json);

  SessionTokens toDomain() => SessionTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
    accessTokenExpiresAt: accessTokenExpiresAt,
    refreshTokenExpiresAt: refreshTokenExpiresAt,
    businessId: businessId,
  );
}

@freezed
abstract class AuthenticationResponseModel with _$AuthenticationResponseModel {
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory AuthenticationResponseModel({
    required AuthUserModel user,
    required SessionTokensModel tokens,
  }) = _AuthenticationResponseModel;

  const AuthenticationResponseModel._();

  factory AuthenticationResponseModel.fromJson(Map<String, Object?> json) =>
      _$AuthenticationResponseModelFromJson(json);

  AuthSession toDomain() =>
      AuthSession(user: user.toDomain(), tokens: tokens.toDomain());
}
