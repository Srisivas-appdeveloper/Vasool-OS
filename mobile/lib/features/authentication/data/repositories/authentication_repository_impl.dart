import 'package:dio/dio.dart';
import 'package:vasool_os/core/security/device_identification_service.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_local_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class AuthenticationRepositoryImpl implements AuthenticationRepository {
  factory AuthenticationRepositoryImpl({
    required AuthenticationRemoteDataSource remote,
    required AuthenticationLocalDataSource local,
    required DeviceIdentificationService deviceIdentification,
    required AppLogger logger,
    DateTime Function()? clock,
  }) => AuthenticationRepositoryImpl._(
    remote,
    local,
    deviceIdentification,
    logger,
    clock ?? DateTime.now,
  );

  AuthenticationRepositoryImpl._(
    this._remote,
    this._local,
    this._deviceIdentification,
    this._logger,
    this._clock,
  );

  static const Duration _refreshWindow = Duration(minutes: 1);

  final AuthenticationRemoteDataSource _remote;
  final AuthenticationLocalDataSource _local;
  final DeviceIdentificationService _deviceIdentification;
  final AppLogger _logger;
  final DateTime Function() _clock;

  @override
  Future<AuthSession> login(LoginCredentials credentials) async {
    try {
      final DeviceIdentity device = await _deviceIdentification.identify();
      final AuthenticationResponseModel response = await _remote.login(
        LoginRequestModel(
          identifier: credentials.identifier.trim(),
          password: credentials.password,
          deviceId: device.installationId,
        ),
      );
      final AuthSession session = response.toDomain();
      await _persist(session);
      _logger.info('Authentication succeeded');
      return session;
    } on Object catch (error, stackTrace) {
      throw _mapFailure(error, stackTrace);
    }
  }

  @override
  Future<void> logout() async {
    final SessionTokens? current = await _local.readTokens();
    try {
      if (current != null) {
        final DeviceIdentity device = await _deviceIdentification.identify();
        await _remote.logout(
          RefreshTokenRequestModel(
            refreshToken: current.refreshToken,
            deviceId: device.installationId,
          ),
        );
      }
    } on Object catch (error, stackTrace) {
      // Server revocation is best effort. Local credentials must always go.
      _logger.warning('Remote logout could not be completed', <String, Object?>{
        'errorType': error.runtimeType.toString(),
      });
      _logger.debug(stackTrace.toString());
    } finally {
      await _local.clear();
    }
  }

  @override
  Future<SessionTokens?> refresh(SessionTokens currentSession) async {
    final DateTime? refreshExpiry = currentSession.refreshTokenExpiresAt;
    if (refreshExpiry != null && !_clock().toUtc().isBefore(refreshExpiry)) {
      await _local.clear();
      return null;
    }
    try {
      final DeviceIdentity device = await _deviceIdentification.identify();
      final SessionTokens refreshed = (await _remote.refresh(
        RefreshTokenRequestModel(
          refreshToken: currentSession.refreshToken,
          deviceId: device.installationId,
        ),
      )).toDomain();
      await _local.saveTokens(refreshed);
      return refreshed;
    } on DioException catch (error, stackTrace) {
      if (error.response?.statusCode case 400 || 401 || 403) {
        await _local.clear();
        return null;
      }
      throw _mapFailure(error, stackTrace);
    } on Object catch (error, stackTrace) {
      throw _mapFailure(error, stackTrace);
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    try {
      final SessionTokens? tokens = await _local.readTokens();
      final user = await _local.readUser();
      if (tokens == null || user == null) {
        await _local.clear();
        return null;
      }

      final DateTime now = _clock().toUtc();
      final DateTime? refreshExpiry = tokens.refreshTokenExpiresAt;
      if (refreshExpiry != null && !now.isBefore(refreshExpiry)) {
        await _local.clear();
        return null;
      }

      SessionTokens activeTokens = tokens;
      if (!now.add(_refreshWindow).isBefore(tokens.accessTokenExpiresAt)) {
        try {
          final SessionTokens? refreshed = await refresh(tokens);
          if (refreshed == null) {
            return null;
          }
          activeTokens = refreshed;
        } on AuthFailure catch (failure) {
          if (failure.type != AuthFailureType.network &&
              failure.type != AuthFailureType.server) {
            rethrow;
          }
          // Offline-first startup may use local data while refresh retries.
          _logger.warning(
            'Session refresh deferred until connectivity returns',
          );
        }
      }
      return AuthSession(user: user, tokens: activeTokens);
    } on AuthFailure {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw _mapFailure(error, stackTrace);
    }
  }

  AuthFailure _mapFailure(Object error, StackTrace stackTrace) {
    _logger.error(
      'Authentication operation failed',
      error: error,
      stackTrace: stackTrace,
    );
    if (error is AuthFailure) {
      return error;
    }
    if (error is FormatException || error is TypeError) {
      return AuthFailure(
        AuthFailureType.malformedResponse,
        technicalMessage: error.toString(),
      );
    }
    if (error is DioException) {
      final int? status = error.response?.statusCode;
      if (status == 400 || status == 401 || status == 403) {
        return const AuthFailure(AuthFailureType.invalidCredentials);
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return const AuthFailure(AuthFailureType.network);
      }
      return AuthFailure(
        AuthFailureType.server,
        technicalMessage: 'HTTP ${status ?? 'unknown'}',
      );
    }
    return AuthFailure(
      AuthFailureType.unknown,
      technicalMessage: error.toString(),
    );
  }

  Future<void> _persist(AuthSession session) async {
    await _local.saveTokens(session.tokens);
    try {
      await _local.saveUser(session.user);
    } on Object {
      await _local.clear();
      rethrow;
    }
  }
}
