import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/interceptors/auth_interceptor.dart';
import 'package:vasool_os/core/network/interceptors/error_interceptor.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/app_logger.dart';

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

    test(
      'maps a connection-refused socket error distinctly from generic connection loss',
      () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
          error: const SocketException(
            'Connection failed',
            osError: OSError('Connection refused', 61),
          ),
        );

        final mapped = ErrorInterceptor.mapDioException(dioException);
        expect(mapped, isA<ConnectionRefusedException>());
      },
    );

    test(
      'maps other connection errors (e.g. no network) to NoInternetException',
      () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionError,
          error: const SocketException('Network is unreachable'),
        );

        final mapped = ErrorInterceptor.mapDioException(dioException);
        expect(mapped, isA<NoInternetException>());
        expect(mapped, isNot(isA<ConnectionRefusedException>()));
      },
    );

    test('maps 503 to ServiceUnavailableException', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 503,
        ),
      );

      final mapped = ErrorInterceptor.mapDioException(dioException);
      expect(mapped, isA<ServiceUnavailableException>());
    });

    test(
      "extracts the server's actual message from the backend's real error envelope",
      () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 404,
            data: <String, Object?>{
              'error': <String, Object?>{
                'code': 'not_found',
                'message': 'Business not found.',
                'details': <Object?>[],
              },
              'request_id': 'req-123',
            },
          ),
        );

        final mapped = ErrorInterceptor.mapDioException(dioException);
        expect(mapped, isA<NotFoundException>());
        expect(mapped.message, 'Business not found.');
      },
    );

    test(
      'extracts field errors from the backend real validation envelope',
      () {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/test'),
          response: Response(
            requestOptions: RequestOptions(path: '/test'),
            statusCode: 422,
            data: <String, Object?>{
              'error': <String, Object?>{
                'code': 'request_validation_failed',
                'message': 'The request payload is invalid.',
                'details': <Object?>[
                  <String, Object?>{
                    'location': <Object?>['body', 'business_mobile'],
                    'message': 'Mobile number must be 10 digits',
                    'type': 'value_error',
                  },
                ],
              },
              'request_id': 'req-456',
            },
          ),
        );

        final mapped = ErrorInterceptor.mapDioException(dioException);
        expect(mapped, isA<ValidationException>());
        final validation = mapped as ValidationException;
        expect(mapped.message, 'The request payload is invalid.');
        expect(
          validation.fieldErrors['business_mobile'],
          'Mobile number must be 10 digits',
        );
      },
    );

    test(
      'logs a redacted diagnostic dump and preserves the mapped exception '
      'through a real request/response cycle',
      () async {
        final logger = _RecordingLogger();
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FailingHttpClientAdapter(
          ResponseBody.fromString(
            jsonEncode(<String, Object?>{
              'error': <String, Object?>{
                'code': 'authentication_failed',
                'message': 'Invalid username or password.',
              },
            }),
            401,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          ),
        );
        dio.interceptors.add(ErrorInterceptor(logger));

        try {
          await dio.post<Object?>(
            '/auth/login',
            data: <String, Object?>{
              'password': 'hunter2',
              'identifier': 'kumar',
            },
            options: Options(
              headers: <String, Object?>{'Authorization': 'Bearer secret-token'},
            ),
          );
          fail('expected a DioException');
        } on DioException catch (e) {
          expect(e.error, isA<UnauthorizedException>());
          expect(
            (e.error! as UnauthorizedException).message,
            'Invalid username or password.',
          );
        }

        expect(logger.errorMessages, isNotEmpty);
        final Map<String, Object?> context = logger.errorContexts.single;
        expect(context['url'], contains('/auth/login'));
        expect(context['method'], 'POST');
        expect(context['responseStatusCode'], 401);
        // The password/token must never reach the log, even redacted-map
        // stringification.
        expect(context['requestBody'].toString(), isNot(contains('hunter2')));
        expect(
          context['requestHeaders'].toString(),
          isNot(contains('secret-token')),
        );
      },
    );
  });
}

final class _FailingHttpClientAdapter implements HttpClientAdapter {
  _FailingHttpClientAdapter(this._response);

  final ResponseBody _response;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _response;
}

final class _RecordingLogger implements AppLogger {
  final List<Map<String, Object?>> errorContexts = <Map<String, Object?>>[];
  final List<String> errorMessages = <String>[];

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {
    errorMessages.add(message);
    errorContexts.add(context);
  }

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}
