import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:vasool_os/core/services/app_logger.dart';

/// Interceptor that automatically retries idempotent API requests on network timeouts
/// or temporary 5xx server errors with exponential backoff.
final class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    required this.logger,
    this.maxRetries = 3,
    this.initialDelay = const Duration(milliseconds: 500),
  });

  final Dio dio;
  final Duration initialDelay;
  final AppLogger logger;
  final int maxRetries;

  static const String _retryCountKey = 'request_retry_count';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final int currentRetry =
        (err.requestOptions.extra[_retryCountKey] as int? ?? 0);

    if (!_shouldRetry(err) || currentRetry >= maxRetries) {
      handler.next(err);
      return;
    }

    final int nextRetry = currentRetry + 1;
    final Duration delay = initialDelay * math.pow(2, currentRetry);

    logger.warning('Retrying failed API request', <String, Object?>{
      'method': err.requestOptions.method,
      'path': err.requestOptions.path,
      'attempt': nextRetry,
      'delayMs': delay.inMilliseconds,
      'statusCode': err.response?.statusCode,
    });

    await Future<void>.delayed(delay);

    final RequestOptions request = err.requestOptions;
    request.extra[_retryCountKey] = nextRetry;

    try {
      handler.resolve(await dio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldRetry(DioException err) {
    // A host that can't be resolved at all (unconfigured/placeholder base
    // URL, typo'd domain, DNS outage) won't resolve any better a moment
    // later — retrying just multiplies the wait for a failure that was
    // already certain. Transient socket errors (connection refused/reset)
    // are still worth retrying below.
    if (_isHostLookupFailure(err.error)) {
      return false;
    }

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }

    final int? statusCode = err.response?.statusCode;
    if (statusCode != null && statusCode >= 500 && statusCode <= 599) {
      return true;
    }

    if (err.error is SocketException) {
      return true;
    }

    return false;
  }

  bool _isHostLookupFailure(Object? error) {
    if (error is! SocketException) {
      return false;
    }
    final String message = error.message.toLowerCase();
    return message.contains('failed host lookup') ||
        message.contains('nodename nor servname provided') ||
        error.osError?.errorCode == 7; // EAI_NONAME on Android/Linux
  }
}
