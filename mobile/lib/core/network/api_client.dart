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
    bool authenticated = true,
  });

  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    bool authenticated = true,
  });

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    bool authenticated = true,
  });

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    bool authenticated = true,
  });
}

abstract interface class TokenRefreshHandler {
  Future<SessionTokens?> refresh(SessionTokens currentSession);
}

abstract interface class SessionInvalidationHandler {
  Future<void> invalidate();
}

/// Breaks the bootstrap cycle between Dio and the authentication repository.
///
/// Dio can safely be constructed before the feature repository exists. The
/// authentication providers bind the delegate before the first authenticated
/// request is made.
final class DelegatingTokenRefreshHandler implements TokenRefreshHandler {
  TokenRefreshHandler? delegate;

  @override
  Future<SessionTokens?> refresh(SessionTokens currentSession) =>
      delegate?.refresh(currentSession) ?? Future<SessionTokens?>.value();
}

final class DelegatingSessionInvalidationHandler
    implements SessionInvalidationHandler {
  SessionInvalidationHandler? delegate;

  @override
  Future<void> invalidate() => delegate?.invalidate() ?? Future<void>.value();
}

final class DioApiClient implements ApiClient {
  DioApiClient(this._dio);

  final Dio _dio;

  @override
  Future<Response<T>> delete<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    bool authenticated = true,
  }) => _dio.delete<T>(
    path,
    queryParameters: queryParameters,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    bool authenticated = true,
  }) => _dio.get<T>(
    path,
    queryParameters: queryParameters,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    bool authenticated = true,
  }) => _dio.patch<T>(path, data: data, options: _options(authenticated));

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    bool authenticated = true,
  }) => _dio.post<T>(path, data: data, options: _options(authenticated));

  Options _options(bool authenticated) => Options(
    extra: <String, Object?>{
      _SessionInterceptor.authenticationRequiredKey: authenticated,
    },
  );
}

final class ApiClientFactory {
  const ApiClientFactory._();

  static Future<ApiClient> create({
    required AppConfig config,
    required SessionManager sessionManager,
    required AppLogger logger,
    required CertificateContextFactory certificateContextFactory,
    TokenRefreshHandler? tokenRefreshHandler,
    SessionInvalidationHandler? sessionInvalidationHandler,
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
        invalidationHandler: sessionInvalidationHandler,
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
    required this.invalidationHandler,
  });

  static const String _retriedKey = 'session_retry';
  static const String authenticationRequiredKey = 'authentication_required';

  final Dio dio;
  final TokenRefreshHandler? refreshHandler;
  final SessionInvalidationHandler? invalidationHandler;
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

    final String activeAuthorization = 'Bearer ${current.accessToken}';
    if (err.requestOptions.headers[HttpHeaders.authorizationHeader] !=
        activeAuthorization) {
      final RequestOptions request = err.requestOptions;
      request.extra[_retriedKey] = true;
      request.headers[HttpHeaders.authorizationHeader] = activeAuthorization;
      try {
        handler.resolve(await dio.fetch<Object?>(request));
      } on DioException catch (retryError) {
        handler.next(retryError);
      }
      return;
    }

    SessionTokens? refreshed;
    try {
      refreshed = await refreshHandler!.refresh(current);
    } on Object {
      // A transient refresh failure must not destroy a still-valid session.
      handler.next(err);
      return;
    }
    if (refreshed == null) {
      await sessionManager.clear();
      await invalidationHandler?.invalidate();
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
    if (options.extra[authenticationRequiredKey] == false) {
      handler.next(options);
      return;
    }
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
