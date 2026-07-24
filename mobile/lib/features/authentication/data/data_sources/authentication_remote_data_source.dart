import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';

abstract interface class AuthenticationRemoteDataSource {
  Future<AuthenticationResponseModel> login(LoginRequestModel request);

  Future<void> logout(RefreshTokenRequestModel request);

  Future<SessionTokensModel> refresh(RefreshTokenRequestModel request);
}

final class ApiAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  const ApiAuthenticationRemoteDataSource(this._client);

  static const String _loginPath = '/v1/auth/login';
  static const String _logoutPath = '/v1/auth/logout';
  static const String _refreshPath = '/v1/auth/refresh';

  final ApiClient _client;

  @override
  Future<AuthenticationResponseModel> login(LoginRequestModel request) async {
    final Response<Object?> response = await _client.post<Object?>(
      _loginPath,
      data: request.toJson(),
      authenticated: false,
    );
    return AuthenticationResponseModel.fromJson(_payload(response.data));
  }

  @override
  Future<void> logout(RefreshTokenRequestModel request) async {
    await _client.post<Object?>(
      _logoutPath,
      data: request.toJson(),
      authenticated: false,
    );
  }

  @override
  Future<SessionTokensModel> refresh(RefreshTokenRequestModel request) async {
    final Response<Object?> response = await _client.post<Object?>(
      _refreshPath,
      data: request.toJson(),
      authenticated: false,
    );
    final Map<String, Object?> payload = _payload(response.data);
    final Object? tokens = payload['tokens'];
    return SessionTokensModel.fromJson(
      tokens is Map<String, Object?> ? tokens : payload,
    );
  }

  Map<String, Object?> _payload(Object? value) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Expected an authentication object.');
    }
    final Object? nested = value['data'];
    if (nested == null) {
      return value;
    }
    if (nested is! Map<String, Object?>) {
      throw const FormatException('Expected data to be an object.');
    }
    return nested;
  }
}
