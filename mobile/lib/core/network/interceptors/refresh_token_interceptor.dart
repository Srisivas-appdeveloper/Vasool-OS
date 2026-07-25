import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';

/// Interceptor that handles HTTP 401 Unauthorized errors by refreshing access tokens
/// via POST /auth/refresh, saving updated tokens, and retrying the original request.
final class RefreshTokenInterceptor extends QueuedInterceptor {
  RefreshTokenInterceptor({
    required this.dio,
    required this.sessionManager,
    required this.refreshHandler,
    required this.invalidationHandler,
  });

  static const String _retriedKey = 'session_retry';

  final Dio dio;
  final SessionInvalidationHandler? invalidationHandler;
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
      await _handleInvalidation();
      handler.next(err);
      return;
    }

    final String activeAuth = 'Bearer ${current.accessToken}';
    if (err.requestOptions.headers[HttpHeaders.authorizationHeader] != activeAuth) {
      final RequestOptions request = err.requestOptions;
      request.extra[_retriedKey] = true;
      request.headers[HttpHeaders.authorizationHeader] = activeAuth;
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
      handler.next(err);
      return;
    }

    if (refreshed == null) {
      await _handleInvalidation();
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

  Future<void> _handleInvalidation() async {
    await sessionManager.clear();
    await invalidationHandler?.invalidate();
  }
}
