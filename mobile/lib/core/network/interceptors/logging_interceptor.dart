import 'package:dio/dio.dart';
import 'package:vasool_os/core/services/app_logger.dart';

/// Interceptor that logs network requests and responses safely without leaking secrets or tokens.
final class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._logger);

  final AppLogger _logger;
  static const String _startTimeKey = 'request_start_time';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;
    _logger.debug('API Request -> ${options.method} ${options.path}', <String, Object?>{
      'baseUrl': options.baseUrl,
      'queryParameters': options.queryParameters.keys.toList(),
    });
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

    _logger.debug(
      'API Response <- [${response.statusCode}] ${response.requestOptions.method} ${response.requestOptions.path} (${durationMs}ms)',
      <String, Object?>{
        'statusCode': response.statusCode,
        'durationMs': durationMs,
      },
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      'API Error <- [${err.response?.statusCode ?? 'NoStatus'}] ${err.requestOptions.method} ${err.requestOptions.path}',
      <String, Object?>{
        'type': err.type.name,
        'statusCode': err.response?.statusCode,
        'error': err.message,
      },
    );
    handler.next(err);
  }
}
