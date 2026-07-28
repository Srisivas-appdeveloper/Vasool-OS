import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';

abstract interface class AuthenticationRemoteDataSource {
  Future<AuthenticationResponseModel> login(LoginRequestModel request);

  Future<AuthenticationResponseModel> register(
    RegisterBusinessRequestModel request,
  );

  Future<void> logout(RefreshTokenRequestModel request);

  Future<SessionTokensModel> refresh(RefreshTokenRequestModel request);
}

/// Logs the start/outcome of every call at the business-operation level
/// (`login`, `register`, ...) — distinct from `ErrorInterceptor`'s generic
/// per-HTTP-request diagnostic dump — so a failure here reads as "business
/// registration failed: `<reason>`" rather than only a raw `POST /auth/register`
/// trace, and always reaches the console: see `SafeAppLogger` for why these
/// calls used to be silently dropped outside debug builds.
final class ApiAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  const ApiAuthenticationRemoteDataSource(this._client, this._logger);

  static const String _loginPath = '/auth/login';
  static const String _registerPath = '/auth/register';
  static const String _logoutPath = '/auth/logout';
  static const String _refreshPath = '/auth/refresh';

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<AuthenticationResponseModel> login(LoginRequestModel request) async {
    _logger.info('Login requested', <String, Object?>{
      'path': _loginPath,
      'identifier': request.identifier,
    });
    try {
      final Response<Object?> response = await _client.post<Object?>(
        _loginPath,
        data: request.toJson(),
        authenticated: false,
      );
      final AuthenticationResponseModel parsed = AuthenticationResponseModel
          .fromJson(_payload(response.data));
      _logger.info('Login succeeded', <String, Object?>{'path': _loginPath});
      return parsed;
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Login request failed',
        error: error,
        stackTrace: stackTrace,
        context: <String, Object?>{'path': _loginPath},
      );
      rethrow;
    }
  }

  @override
  Future<AuthenticationResponseModel> register(
    RegisterBusinessRequestModel request,
  ) async {
    _logger.info('Business registration requested', <String, Object?>{
      'path': _registerPath,
      'username': request.username,
    });
    try {
      final Response<Object?> response = await _client.post<Object?>(
        _registerPath,
        data: request.toJson(),
        authenticated: false,
      );
      final AuthenticationResponseModel parsed = AuthenticationResponseModel
          .fromJson(_payload(response.data));
      _logger.info('Business registration succeeded', <String, Object?>{
        'path': _registerPath,
      });
      return parsed;
    } on Object catch (error, stackTrace) {
      // This is the log to look for after tapping "Confirm Registration":
      // `error` carries the exact NetworkException (mapped by
      // ErrorInterceptor) — no internet / connection refused / timeout /
      // 401 / 403 / 404 / 409 (username taken) / 422 / 500 / 503 — with the
      // backend's own message where one was returned.
      _logger.error(
        'Business registration request failed',
        error: error,
        stackTrace: stackTrace,
        context: <String, Object?>{'path': _registerPath},
      );
      rethrow;
    }
  }

  @override
  Future<void> logout(RefreshTokenRequestModel request) async {
    _logger.info('Logout requested', <String, Object?>{'path': _logoutPath});
    try {
      await _client.post<Object?>(
        _logoutPath,
        data: request.toJson(),
        authenticated: false,
      );
      _logger.info('Logout succeeded', <String, Object?>{'path': _logoutPath});
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Logout request failed',
        error: error,
        stackTrace: stackTrace,
        context: <String, Object?>{'path': _logoutPath},
      );
      rethrow;
    }
  }

  @override
  Future<SessionTokensModel> refresh(RefreshTokenRequestModel request) async {
    _logger.debug('Token refresh requested', <String, Object?>{
      'path': _refreshPath,
    });
    try {
      final Response<Object?> response = await _client.post<Object?>(
        _refreshPath,
        data: request.toJson(),
        authenticated: false,
      );
      final Map<String, Object?> payload = _payload(response.data);
      final Object? tokens = payload['tokens'];
      final SessionTokensModel parsed = SessionTokensModel.fromJson(
        tokens is Map<String, Object?> ? tokens : payload,
      );
      _logger.debug('Token refresh succeeded', <String, Object?>{
        'path': _refreshPath,
      });
      return parsed;
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Token refresh request failed',
        error: error,
        stackTrace: stackTrace,
        context: <String, Object?>{'path': _refreshPath},
      );
      rethrow;
    }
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
