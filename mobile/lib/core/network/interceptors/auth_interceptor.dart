import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';

final class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.sessionManager});

  static const String authenticationRequiredKey = 'authentication_required';

  final SessionManager sessionManager;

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
    if (session != null && session.accessToken.isNotEmpty) {
      options.headers[HttpHeaders.authorizationHeader] =
          'Bearer ${session.accessToken}';
    }
    handler.next(options);
  }
}
