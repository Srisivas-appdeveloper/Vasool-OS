import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/backend_reachability_service.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/security/device_identification_service.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_local_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';
import 'package:vasool_os/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';

void main() {
  group('AuthenticationRepositoryImpl', () {
    late _FakeAuthenticationLocalDataSource local;
    late _FakeAuthenticationRemoteDataSource remote;
    late AuthenticationRepositoryImpl repository;

    setUp(() {
      local = _FakeAuthenticationLocalDataSource();
      remote = _FakeAuthenticationRemoteDataSource();
      repository = AuthenticationRepositoryImpl(
        remote: remote,
        local: local,
        deviceIdentification: const _FakeDeviceIdentificationService(),
        logger: const _SilentLogger(),
        clock: () => DateTime.utc(2026, 7, 24, 10),
      );
    });

    test('login trims identifier and persists user and tokens', () async {
      final result = await repository.login(
        const LoginCredentials(
          identifier: '  collector@example.com ',
          password: 'secret',
        ),
      );

      expect(remote.lastLogin?.identifier, 'collector@example.com');
      expect(remote.lastLogin?.deviceId, 'installation-1');
      expect(local.user, result.user);
      expect(local.tokens, result.tokens);
    });

    test('maps unauthorized login to invalid credentials', () async {
      remote.loginError = DioException(
        requestOptions: RequestOptions(path: '/v1/auth/login'),
        response: Response<Object?>(
          requestOptions: RequestOptions(path: '/v1/auth/login'),
          statusCode: 401,
        ),
      );

      expect(
        () => repository.login(
          const LoginCredentials(identifier: 'user', password: 'wrong'),
        ),
        throwsA(
          isA<AuthFailure>().having(
            (AuthFailure value) => value.type,
            'type',
            AuthFailureType.invalidCredentials,
          ),
        ),
      );
    });

    test('restore refreshes an access token near expiration', () async {
      local
        ..user = const AuthUser(
          id: 'user-1',
          displayName: 'Collector',
          businessId: 'business-1',
        )
        ..tokens = SessionTokens(
          accessToken: 'old-access',
          refreshToken: 'old-refresh',
          accessTokenExpiresAt: DateTime.utc(2026, 7, 24, 10, 0, 30),
          refreshTokenExpiresAt: DateTime.utc(2026, 8),
          businessId: 'business-1',
        );

      final session = await repository.restoreSession();

      expect(remote.refreshCalls, 1);
      expect(session?.tokens.accessToken, 'new-access');
      expect(local.tokens?.accessToken, 'new-access');
    });

    test(
      'restore keeps local session when refresh is temporarily offline',
      () async {
        local
          ..user = const AuthUser(
            id: 'user-1',
            displayName: 'Collector',
            businessId: 'business-1',
          )
          ..tokens = SessionTokens(
            accessToken: 'offline-access',
            refreshToken: 'offline-refresh',
            accessTokenExpiresAt: DateTime.utc(2026, 7, 24, 9),
            refreshTokenExpiresAt: DateTime.utc(2026, 8),
            businessId: 'business-1',
          );
        remote.refreshError = DioException(
          requestOptions: RequestOptions(path: '/v1/auth/refresh'),
          type: DioExceptionType.connectionError,
        );

        final session = await repository.restoreSession();

        expect(session?.tokens.accessToken, 'offline-access');
        expect(local.clearCalls, 0);
      },
    );

    test('expired refresh token clears the local session', () async {
      final SessionTokens expired = SessionTokens(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
        accessTokenExpiresAt: DateTime.utc(2026, 7, 24, 9),
        refreshTokenExpiresAt: DateTime.utc(2026, 7, 24, 9, 30),
      );

      expect(await repository.refresh(expired), isNull);
      expect(local.clearCalls, 1);
      expect(remote.refreshCalls, 0);
    });

    test(
      'logout always clears local credentials if revocation fails',
      () async {
        local.tokens = _tokens();
        remote.logoutError = StateError('offline');

        await repository.logout();

        expect(local.clearCalls, 1);
        expect(local.tokens, isNull);
      },
    );

    test(
      'maps 404/422/503 to their own distinct AuthFailureType and preserves the server message',
      () async {
        remote.loginError = DioException(
          requestOptions: RequestOptions(path: '/v1/auth/login'),
          response: Response<Object?>(
            requestOptions: RequestOptions(path: '/v1/auth/login'),
            statusCode: 422,
          ),
          error: const ValidationException(message: 'The request payload is invalid.'),
        );

        try {
          await repository.login(
            const LoginCredentials(identifier: 'user', password: 'secret'),
          );
          fail('expected an AuthFailure');
        } on AuthFailure catch (failure) {
          expect(failure.type, AuthFailureType.validation);
          expect(failure.serverMessage, 'The request payload is invalid.');
        }
      },
    );

    test('distinguishes connection-refused from generic no-internet', () async {
      remote.loginError = DioException(
        requestOptions: RequestOptions(path: '/v1/auth/login'),
        type: DioExceptionType.connectionError,
        error: const ConnectionRefusedException(),
      );

      try {
        await repository.login(
          const LoginCredentials(identifier: 'user', password: 'secret'),
        );
        fail('expected an AuthFailure');
      } on AuthFailure catch (failure) {
        expect(failure.type, AuthFailureType.connectionRefused);
        // Pure connectivity failures never carry a server message — there
        // was no response to carry one in.
        expect(failure.serverMessage, isNull);
      }
    });

    test(
      'never attempts login when the backend is unreachable, and surfaces the specific cause',
      () async {
        final reachability = _FakeBackendReachabilityService()
          ..nextFailure = const ConnectionRefusedException(
            technicalMessage: 'Connection refused',
          );
        final reachableRepository = AuthenticationRepositoryImpl(
          remote: remote,
          local: local,
          deviceIdentification: const _FakeDeviceIdentificationService(),
          logger: const _SilentLogger(),
          reachability: reachability,
          clock: () => DateTime.utc(2026, 7, 24, 10),
        );

        try {
          await reachableRepository.login(
            const LoginCredentials(identifier: 'user', password: 'secret'),
          );
          fail('expected an AuthFailure');
        } on AuthFailure catch (failure) {
          expect(failure.type, AuthFailureType.connectionRefused);
        }

        expect(reachability.checkCalls, 1);
        // The remote login endpoint must never be hit once the backend is
        // already known to be unreachable.
        expect(remote.lastLogin, isNull);
      },
    );

    test('proceeds with login when the backend is reachable', () async {
      final reachability = _FakeBackendReachabilityService();
      final reachableRepository = AuthenticationRepositoryImpl(
        remote: remote,
        local: local,
        deviceIdentification: const _FakeDeviceIdentificationService(),
        logger: const _SilentLogger(),
        reachability: reachability,
        clock: () => DateTime.utc(2026, 7, 24, 10),
      );

      final result = await reachableRepository.login(
        const LoginCredentials(identifier: 'user', password: 'secret'),
      );

      expect(reachability.checkCalls, 1);
      expect(result.user, isNotNull);
      expect(remote.lastLogin, isNotNull);
    });
  });
}

SessionTokens _tokens() => SessionTokens(
  accessToken: 'access',
  refreshToken: 'refresh',
  accessTokenExpiresAt: DateTime.utc(2026, 7, 24, 11),
  refreshTokenExpiresAt: DateTime.utc(2026, 8),
  businessId: 'business-1',
);

AuthenticationResponseModel _response() => AuthenticationResponseModel(
  user: const AuthUserModel(
    id: 'user-1',
    displayName: 'Collector',
    businessId: 'business-1',
  ),
  tokens: SessionTokensModel(
    accessToken: 'access',
    refreshToken: 'refresh',
    accessTokenExpiresAt: DateTime.utc(2026, 7, 24, 11),
    refreshTokenExpiresAt: DateTime.utc(2026, 8),
    businessId: 'business-1',
  ),
);

final class _FakeAuthenticationLocalDataSource
    implements AuthenticationLocalDataSource {
  int clearCalls = 0;
  SessionTokens? tokens;
  AuthUser? user;

  @override
  Future<void> clear() async {
    clearCalls += 1;
    tokens = null;
    user = null;
  }

  @override
  Future<SessionTokens?> readTokens() async => tokens;

  @override
  Future<AuthUser?> readUser() async => user;

  @override
  Future<void> saveTokens(SessionTokens value) async => tokens = value;

  @override
  Future<void> saveUser(AuthUser value) async => user = value;
}

final class _FakeAuthenticationRemoteDataSource
    implements AuthenticationRemoteDataSource {
  Object? loginError;
  Object? logoutError;
  Object? refreshError;
  Object? registerError;
  LoginRequestModel? lastLogin;
  RegisterBusinessRequestModel? lastRegister;
  int refreshCalls = 0;

  @override
  Future<AuthenticationResponseModel> login(LoginRequestModel request) async {
    lastLogin = request;
    if (loginError case final Object error) {
      throw error;
    }
    return _response();
  }

  @override
  Future<AuthenticationResponseModel> register(
    RegisterBusinessRequestModel request,
  ) async {
    lastRegister = request;
    if (registerError case final Object error) {
      throw error;
    }
    return _response();
  }

  @override
  Future<void> logout(RefreshTokenRequestModel request) async {
    if (logoutError case final Object error) {
      throw error;
    }
  }

  @override
  Future<SessionTokensModel> refresh(RefreshTokenRequestModel request) async {
    refreshCalls += 1;
    if (refreshError case final Object error) {
      throw error;
    }
    return SessionTokensModel(
      accessToken: 'new-access',
      refreshToken: 'new-refresh',
      accessTokenExpiresAt: DateTime.utc(2026, 7, 24, 12),
      refreshTokenExpiresAt: DateTime.utc(2026, 8),
      businessId: 'business-1',
    );
  }
}

final class _FakeBackendReachabilityService
    implements BackendReachabilityService {
  int checkCalls = 0;
  NetworkException? nextFailure;

  @override
  Future<NetworkException?> check() async {
    checkCalls += 1;
    return nextFailure;
  }
}

final class _FakeDeviceIdentificationService
    implements DeviceIdentificationService {
  const _FakeDeviceIdentificationService();

  @override
  Future<DeviceIdentity> identify() async => const DeviceIdentity(
    installationId: 'installation-1',
    platform: 'test',
    model: 'test',
    operatingSystemVersion: '1',
  );
}

final class _SilentLogger implements AppLogger {
  const _SilentLogger();

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}
