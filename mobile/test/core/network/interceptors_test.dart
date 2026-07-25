import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/interceptors/auth_interceptor.dart';
import 'package:vasool_os/core/network/interceptors/error_interceptor.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';

class FakeSessionManager implements SessionManager {
  SessionTokens? tokens;

  @override
  Future<void> clear() async => tokens = null;

  @override
  Future<SessionTokens?> read() async => tokens;

  @override
  Future<void> save(SessionTokens session) async => tokens = session;
}

void main() {
  group('AuthInterceptor', () {
    test('attaches bearer token when session exists', () async {
      final fakeSessionManager = FakeSessionManager()
        ..tokens = SessionTokens(
          accessToken: 'test_jwt_access_token',
          refreshToken: 'test_jwt_refresh_token',
          accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
        );

      final interceptor = AuthInterceptor(sessionManager: fakeSessionManager);
      final options = RequestOptions(path: '/customers');
      final handler = RequestInterceptorHandler();

      await interceptor.onRequest(options, handler);

      expect(
        options.headers['Authorization'],
        equals('Bearer test_jwt_access_token'),
      );
    });

    test('skips authorization header when authenticated = false', () async {
      final fakeSessionManager = FakeSessionManager()
        ..tokens = SessionTokens(
          accessToken: 'test_jwt_access_token',
          refreshToken: 'test_jwt_refresh_token',
          accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
        );

      final interceptor = AuthInterceptor(sessionManager: fakeSessionManager);
      final options = RequestOptions(
        path: '/auth/login',
        extra: <String, Object?>{
          AuthInterceptor.authenticationRequiredKey: false,
        },
      );
      final handler = RequestInterceptorHandler();

      await interceptor.onRequest(options, handler);

      expect(options.headers['Authorization'], isNull);
    });
  });

  group('ErrorInterceptor', () {
    test('maps 401 response to UnauthorizedException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
        ),
      );

      final mapped = ErrorInterceptor.mapDioException(dioException);
      expect(mapped, isA<UnauthorizedException>());
    });

    test('maps 422 validation response with detail array', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 422,
          data: <String, Object?>{
            'detail': <Object?>[
              <String, Object?>{
                'loc': <Object?>['body', 'mobile_number'],
                'msg': 'Mobile number must be 10 digits',
              }
            ],
          },
        ),
      );

      final mapped = ErrorInterceptor.mapDioException(dioException);
      expect(mapped, isA<ValidationException>());
      final validation = mapped as ValidationException;
      expect(validation.fieldErrors['mobile_number'], equals('Mobile number must be 10 digits'));
    });

    test('maps connection timeout to NetworkTimeoutException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final mapped = ErrorInterceptor.mapDioException(dioException);
      expect(mapped, isA<NetworkTimeoutException>());
    });
  });
}
