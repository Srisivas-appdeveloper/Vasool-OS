import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/network/interceptors/auth_interceptor.dart';
import 'package:vasool_os/core/network/interceptors/error_interceptor.dart';
import 'package:vasool_os/core/network/interceptors/logging_interceptor.dart';
import 'package:vasool_os/core/network/interceptors/refresh_token_interceptor.dart';
import 'package:vasool_os/core/network/interceptors/retry_interceptor.dart';
import 'package:vasool_os/core/security/certificate_context_factory.dart';
import 'package:vasool_os/core/security/certificate_pinning.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/services/app_logger.dart';

abstract interface class ApiClient {
  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  });

  Future<Response<dynamic>> download(
    String urlPath,
    Object savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  });

  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  });

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  });

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  });

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  });

  Future<Response<T>> upload<T>(
    String path, {
    required FormData formData,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    bool authenticated = true,
  });
}

abstract interface class TokenRefreshHandler {
  Future<SessionTokens?> refresh(SessionTokens currentSession);
}

abstract interface class SessionInvalidationHandler {
  Future<void> invalidate();
}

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
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.delete<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  @override
  Future<Response<dynamic>> download(
    String urlPath,
    Object savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.download(
    urlPath,
    savePath,
    onReceiveProgress: onReceiveProgress,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.get<T>(
    path,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.patch<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.post<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, Object?>? queryParameters,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.put<T>(
    path,
    data: data,
    queryParameters: queryParameters,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  @override
  Future<Response<T>> upload<T>(
    String path, {
    required FormData formData,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) => _dio.post<T>(
    path,
    data: formData,
    onSendProgress: onSendProgress,
    cancelToken: cancelToken,
    options: _options(authenticated),
  );

  Options _options(bool authenticated) => Options(
    extra: <String, Object?>{
      AuthInterceptor.authenticationRequiredKey: authenticated,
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
    CertificatePinningValidator? certificatePinningValidator,
    TokenRefreshHandler? tokenRefreshHandler,
    SessionInvalidationHandler? sessionInvalidationHandler,
  }) async {
    final SecurityContext securityContext = await certificateContextFactory
        .create();
    final String configuredBaseUrl = config.apiBaseUrl.toString().replaceAll(
      RegExp(r'/+$'),
      '',
    );
    final String versionedBaseUrl = configuredBaseUrl.endsWith('/api/v1')
        ? configuredBaseUrl
        : '$configuredBaseUrl/api/v1';
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: versionedBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        sendTimeout: AppConstants.sendTimeout,
        contentType: Headers.jsonContentType,
      ),
    );

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => HttpClient(context: securityContext),
      validateCertificate: certificatePinningValidator == null
          ? null
          : (X509Certificate? cert, String host, int port) {
              if (cert == null) return false;
              final List<int> derBytes = cert.der;
              final Digest digest = sha256.convert(derBytes);
              final String sha256Base64 = base64.encode(digest.bytes);
              final String formattedPin = 'sha256/$sha256Base64';
              return certificatePinningValidator.validateServerFingerprint(
                host,
                formattedPin,
              );
            },
    );

    dio.interceptors.addAll(<Interceptor>[
      AuthInterceptor(sessionManager: sessionManager),
      RefreshTokenInterceptor(
        dio: dio,
        sessionManager: sessionManager,
        refreshHandler: tokenRefreshHandler,
        invalidationHandler: sessionInvalidationHandler,
      ),
      RetryInterceptor(dio: dio, logger: logger),
      LoggingInterceptor(logger),
      ErrorInterceptor(logger),
    ]);

    return DioApiClient(dio);
  }
}
