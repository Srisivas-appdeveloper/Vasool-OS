import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';

void main() {
  test('authentication requests use the backend API v1 prefix', () async {
    final List<String> paths = <String>[];
    final Dio dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8000'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                paths.add(options.path);
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: switch (options.path) {
                      '/auth/login' => _loginResponse,
                      '/auth/register' => _registerResponse,
                      '/auth/refresh' => <String, Object?>{'data': _tokens},
                      _ => <String, Object?>{
                        'data': <String, Object?>{'revoked': true},
                      },
                    },
                  ),
                );
              },
        ),
      );
    final AuthenticationRemoteDataSource source =
        ApiAuthenticationRemoteDataSource(DioApiClient(dio), const _SilentLogger());

    await source.login(
      const LoginRequestModel(
        identifier: 'owner@vasool.local',
        password: 'VasoolDev#2026',
        deviceId: 'installation-1',
      ),
    );
    await source.register(
      const RegisterBusinessRequestModel(
        businessName: 'Test Traders',
        businessType: 'financeCompany',
        businessMobile: '9876543210',
        fullName: 'Kumar',
        adminMobile: '9876543211',
        username: 'kumar123',
        password: 'Sup3r!Secret',
        deviceId: 'installation-1',
      ),
    );
    await source.refresh(
      const RefreshTokenRequestModel(
        refreshToken: 'refresh-token-long-enough',
        deviceId: 'installation-1',
      ),
    );
    await source.logout(
      const RefreshTokenRequestModel(
        refreshToken: 'refresh-token-long-enough',
        deviceId: 'installation-1',
      ),
    );

    expect(paths, <String>[
      '/auth/login',
      '/auth/register',
      '/auth/refresh',
      '/auth/logout',
    ]);
  });

  test('register() parses a mobile-compatible session', () async {
    final Dio dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8000'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: _registerResponse,
                  ),
                );
              },
        ),
      );
    final AuthenticationRemoteDataSource source =
        ApiAuthenticationRemoteDataSource(DioApiClient(dio), const _SilentLogger());

    final AuthenticationResponseModel response = await source.register(
      const RegisterBusinessRequestModel(
        businessName: 'Test Traders',
        businessType: 'financeCompany',
        businessMobile: '9876543210',
        fullName: 'Kumar',
        adminMobile: '9876543211',
        username: 'kumar123',
        password: 'Sup3r!Secret',
        deviceId: 'installation-1',
      ),
    );

    expect(response.user.roles, <String>['superAdmin']);
    expect(response.user.displayName, 'Kumar');
    expect(response.tokens.accessToken, 'access');
  });
}

final Map<String, Object?> _registerResponse = <String, Object?>{
  'data': <String, Object?>{
    'user': <String, Object?>{
      'id': 'user-1',
      'display_name': 'Kumar',
      'business_id': 'business-1',
      'phone': '9876543211',
      'roles': <String>['superAdmin'],
    },
    'tokens': _tokens,
  },
};

final Map<String, Object?> _tokens = <String, Object?>{
  'access_token': 'access',
  'refresh_token': 'refresh',
  'access_token_expires_at': '2026-07-25T12:00:00.000Z',
  'refresh_token_expires_at': '2026-08-25T12:00:00.000Z',
  'business_id': 'business-1',
};

final Map<String, Object?> _loginResponse = <String, Object?>{
  'data': <String, Object?>{
    'user': <String, Object?>{
      'id': 'user-1',
      'display_name': 'Vasool Owner',
      'business_id': 'business-1',
      'roles': <String>['owner'],
    },
    'tokens': _tokens,
  },
};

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
