import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vasool_os/core/network/interceptors/log_redaction.dart';
import 'package:vasool_os/core/services/app_logger.dart';

/// Interceptor that logs network requests and responses. Method/path/status
/// are always logged (useful in release logs for support triage); headers
/// and bodies are additionally logged only in debug builds ([kDebugMode]),
/// since they can contain PII/secrets even after redaction misses an
/// unexpected key — never worth the risk in a production build.
final class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final AppLogger _logger;
  static const String _startTimeKey = 'request_start_time';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
    final Map<String, Object?> context = <String, Object?>{
      'url': options.uri.toString(),
      'baseUrl': options.baseUrl,
      'queryParameters': options.queryParameters.keys.toList(),
    };
    if (kDebugMode) {
      context['headers'] = LogRedaction.redact(options.headers);
      context['body'] = LogRedaction.describeBody(options.data);
    }
    _logger.debug('API Request -> ${options.method} ${options.path}', context);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    final int? startTime = response.requestOptions.extra[_startTimeKey] as int?;
    final int durationMs = startTime != null
        ? DateTime.now().millisecondsSinceEpoch - startTime
        : 0;

    final Map<String, Object?> context = <String, Object?>{
      'statusCode': response.statusCode,
      'durationMs': durationMs,
    };
    if (kDebugMode) {
      context['body'] = LogRedaction.describeBody(response.data);
    }
    _logger.debug(
      'API Response <- [${response.statusCode}] ${response.requestOptions.method} ${response.requestOptions.path} (${durationMs}ms)',
      context,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Kept lightweight: ErrorInterceptor is the single place that logs the
    // full request/response diagnostic dump plus the mapped
    // NetworkException, since it's the interceptor that actually computes
    // that mapping. This entry just guarantees basic visibility even if
    // ErrorInterceptor is ever removed from the pipeline (e.g. in a test
    // harness with a trimmed interceptor list).
    _logger.warning(
      'API Error <- [${err.response?.statusCode ?? 'NoStatus'}] ${err.requestOptions.method} ${err.requestOptions.path}',
      <String, Object?>{
        'url': err.requestOptions.uri.toString(),
        'type': err.type.name,
        'statusCode': err.response?.statusCode,
        'error': err.message,
      },
    );
    handler.next(err);
  }
}
