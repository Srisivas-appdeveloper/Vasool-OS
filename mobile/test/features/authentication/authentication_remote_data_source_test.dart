import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/api_client.dart';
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
        ApiAuthenticationRemoteDataSource(DioApiClient(dio));

    await source.login(
      const LoginRequestModel(
        identifier: 'owner@vasool.local',
        password: 'VasoolDev#2026',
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

    expect(paths, <String>['/auth/login', '/auth/refresh', '/auth/logout']);
  });
}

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
