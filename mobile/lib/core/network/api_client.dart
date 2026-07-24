import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/security/certificate_context_factory.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class ApiClient {
  Future<Response<T>> delete<T>(
    String path, {
    Map<String, Object?>? queryParameters,
  });

  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
  });

  Future<Response<T>> patch<T>(String path, {Object? data});

  Future<Response<T>> post<T>(String path, {Object? data});
}

abstract interface class TokenRefreshHandler {
  Future<SessionTokens?> refresh(SessionTokens currentSession);
}

final class DioApiClient implements ApiClient {
  DioApiClient(this._dio);

  final Dio _dio;

  @override
  Future<Response<T>> delete<T>(
    String path, {
    Map<String, Object?>? queryParameters,
  }) => _dio.delete<T>(path, queryParameters: queryParameters);

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
  }) => _dio.get<T>(path, queryParameters: queryParameters);

  @override
  Future<Response<T>> patch<T>(String path, {Object? data}) =>
      _dio.patch<T>(path, data: data);

  @override
  Future<Response<T>> post<T>(String path, {Object? data}) =>
      _dio.post<T>(path, data: data);
}

final class ApiClientFactory {
  const ApiClientFactory._();

  static Future<ApiClient> create({
    required AppConfig config,
    required SessionManager sessionManager,
    required AppLogger logger,
    required CertificateContextFactory certificateContextFactory,
    TokenRefreshHandler? tokenRefreshHandler,
  }) async {
    final SecurityContext securityContext = await certificateContextFactory
        .create();
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl.toString(),
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        sendTimeout: AppConstants.sendTimeout,
        contentType: Headers.jsonContentType,
      ),
    );
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => HttpClient(context: securityContext),
    );
    dio.interceptors.addAll(<Interceptor>[
      _SessionInterceptor(
        dio: dio,
        sessionManager: sessionManager,
        refreshHandler: tokenRefreshHandler,
      ),
      _SafeNetworkLoggingInterceptor(logger),
    ]);
    return DioApiClient(dio);
  }
}

final class _SessionInterceptor extends QueuedInterceptor {
  _SessionInterceptor({
    required this.dio,
    required this.sessionManager,
    required this.refreshHandler,
  });

  static const String _retriedKey = 'session_retry';

  final Dio dio;
  final TokenRefreshHandler? refreshHandler;
  final SessionManager sessionManager;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final bool canRefresh =
        err.response?.statusCode == HttpStatus.unauthorized &&
        err.requestOptions.extra[_retriedKey] != true &&
        refreshHandler != null;
    if (!canRefresh) {
      handler.next(err);
      return;
    }

    final SessionTokens? current = await sessionManager.read();
    if (current == null) {
      handler.next(err);
      return;
    }

    final SessionTokens? refreshed = await refreshHandler!.refresh(current);
    if (refreshed == null) {
      await sessionManager.clear();
      handler.next(err);
      return;
    }

    await sessionManager.save(refreshed);
    final RequestOptions request = err.requestOptions;
    request.extra[_retriedKey] = true;
    request.headers[HttpHeaders.authorizationHeader] =
        'Bearer ${refreshed.accessToken}';
    try {
      handler.resolve(await dio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final SessionTokens? session = await sessionManager.read();
    if (session != null) {
      options.headers[HttpHeaders.authorizationHeader] =
          'Bearer ${session.accessToken}';
    }
    handler.next(options);
  }
}

final class _SafeNetworkLoggingInterceptor extends Interceptor {
  _SafeNetworkLoggingInterceptor(this._logger);

  final AppLogger _logger;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning('API request failed', <String, Object?>{
      'method': err.requestOptions.method,
      'path': err.requestOptions.path,
      'statusCode': err.response?.statusCode,
      'type': err.type.name,
    });
    handler.next(err);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.debug('API request completed', <String, Object?>{
      'method': response.requestOptions.method,
      'path': response.requestOptions.path,
      'statusCode': response.statusCode,
    });
    handler.next(response);
  }
}
