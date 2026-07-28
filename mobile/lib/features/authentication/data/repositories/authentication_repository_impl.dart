import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/backend_reachability_service.dart';
import 'package:vasool_os/core/network/interceptors/error_interceptor.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/security/device_identification_service.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_local_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';
import 'package:vasool_os/features/authentication/domain/entities/register_business_credentials.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class AuthenticationRepositoryImpl implements AuthenticationRepository {
  factory AuthenticationRepositoryImpl({
    required AuthenticationRemoteDataSource remote,
    required AuthenticationLocalDataSource local,
    required DeviceIdentificationService deviceIdentification,
    required AppLogger logger,
    BackendReachabilityService? reachability,
    DateTime Function()? clock,
  }) => AuthenticationRepositoryImpl._(
    remote,
    local,
    deviceIdentification,
    logger,
    reachability,
    clock ?? DateTime.now,
  );

  AuthenticationRepositoryImpl._(
    this._remote,
    this._local,
    this._deviceIdentification,
    this._logger,
    this._reachability,
    this._clock,
  );

  static const Duration _refreshWindow = Duration(minutes: 1);

  final AuthenticationRemoteDataSource _remote;
  final AuthenticationLocalDataSource _local;
  final DeviceIdentificationService _deviceIdentification;
  final AppLogger _logger;
  final BackendReachabilityService? _reachability;
  final DateTime Function() _clock;

  @override
  Future<AuthSession> login(LoginCredentials credentials) async {
    await _assertBackendReachable();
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
  Future<AuthSession> register(RegisterBusinessCredentials credentials) async {
    await _assertBackendReachable();
    try {
      final DeviceIdentity device = await _deviceIdentification.identify();
      final AuthenticationResponseModel response = await _remote.register(
        RegisterBusinessRequestModel(
          businessName: credentials.businessName,
          businessType: credentials.businessType,
          businessMobile: credentials.businessMobile,
          businessEmail: credentials.businessEmail,
          gstNumber: credentials.gstNumber,
          address: credentials.address,
          city: credentials.city,
          state: credentials.state,
          country: credentials.country,
          pinCode: credentials.pinCode,
          fullName: credentials.fullName,
          adminMobile: credentials.adminMobile,
          adminEmail: credentials.adminEmail,
          username: credentials.username,
          password: credentials.password,
          deviceId: device.installationId,
        ),
      );
      final AuthSession session = response.toDomain();
      await _persist(session);
      _logger.info('Business registration succeeded');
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
          const Set<AuthFailureType> transientTypes = <AuthFailureType>{
            AuthFailureType.network,
            AuthFailureType.connectionRefused,
            AuthFailureType.timeout,
            AuthFailureType.serverUnavailable,
            AuthFailureType.server,
          };
          if (!transientTypes.contains(failure.type)) {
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

  /// A fast, specific pre-flight check so a stale-configuration or
  /// backend-down scenario is diagnosed immediately with a clear cause
  /// (see [BackendReachabilityService]) instead of only surfacing once the
  /// real login/register request itself times out.
  Future<void> _assertBackendReachable() async {
    final BackendReachabilityService? reachability = _reachability;
    if (reachability == null) {
      return;
    }
    final NetworkException? failure = await reachability.check();
    if (failure != null) {
      throw _fromNetworkException(failure);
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
      // `ErrorInterceptor` already computed a specific NetworkException for
      // this failure (no internet / connection refused / timeout / 401 /
      // 403 / 404 / 422 / 500 / 503 / …) — use it directly instead of
      // re-deriving a coarser classification from the raw status code,
      // which previously collapsed everything down to just "network" or
      // "server" and discarded the backend's own error message. Falls back
      // to recomputing the mapping for callers that bypass the real
      // interceptor pipeline (e.g. unit tests constructing a bare
      // DioException).
      final Object? mapped = error.error;
      final NetworkException networkException = mapped is NetworkException
          ? mapped
          : ErrorInterceptor.mapDioException(error);
      return _fromNetworkException(networkException, status: error.response?.statusCode);
    }
    return AuthFailure(
      AuthFailureType.unknown,
      technicalMessage: error.toString(),
    );
  }

  AuthFailure _fromNetworkException(NetworkException exception, {int? status}) {
    // Only exceptions backed by an actual HTTP response carry a message
    // worth showing as the backend's own words — the connectivity-only
    // exceptions' `.message` is just a hardcoded client-side default, not
    // anything the server said (there was no response to say it in).
    final (AuthFailureType, String?) mapped = switch (exception) {
      NoInternetException() => (AuthFailureType.network, null),
      ConnectionRefusedException() => (AuthFailureType.connectionRefused, null),
      NetworkTimeoutException() => (AuthFailureType.timeout, null),
      SslFailureException() => (AuthFailureType.network, null),
      // Login/register only ever return 401 for bad credentials — that's
      // the one place this domain's semantics differ from the generic HTTP
      // mapping ErrorInterceptor performs. A 403 hitting an unauthenticated
      // auth endpoint is unusual (no principal exists yet to be forbidden)
      // and is more likely an infrastructure block (WAF/proxy/rate
      // limiter) than bad credentials — collapsing it into
      // invalidCredentials would hide that real cause, so it keeps its own
      // type.
      UnauthorizedException() => (AuthFailureType.invalidCredentials, exception.message),
      ForbiddenException() => (AuthFailureType.forbidden, exception.message),
      NotFoundException() => (AuthFailureType.notFound, exception.message),
      ConflictException() => (AuthFailureType.usernameTaken, exception.message),
      ValidationException() => (AuthFailureType.validation, exception.message),
      RateLimitException() => (AuthFailureType.server, exception.message),
      ServiceUnavailableException() => (AuthFailureType.serverUnavailable, exception.message),
      ServerErrorException() => (AuthFailureType.server, exception.message),
      UnknownNetworkException() => (AuthFailureType.unknown, exception.message),
    };
    final (AuthFailureType type, String? serverMessage) = mapped;
    return AuthFailure(
      type,
      serverMessage: serverMessage,
      technicalMessage: exception.technicalMessage ?? 'HTTP ${status ?? exception.statusCode ?? 'unknown'}',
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
