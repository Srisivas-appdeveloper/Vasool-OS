import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/interceptors/log_redaction.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/app_logger.dart';

/// Transforms raw DioExceptions into domain-specific [NetworkException]s and
/// is the single place that logs the full failure diagnostic — request
/// URL/method/headers/body, response status/body, and the resulting mapped
/// exception — since it's the interceptor that actually computes that
/// mapping. See [LogRedaction] for what gets stripped before logging.
final class ErrorInterceptor extends Interceptor {
  ErrorInterceptor(this._logger);

  final AppLogger _logger;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final NetworkException mappedException = mapDioException(err);
    _logDiagnostics(err, mappedException);
    handler.next(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: mappedException,
        message: mappedException.message,
      ),
    );
  }

  void _logDiagnostics(DioException err, NetworkException mapped) {
    final RequestOptions request = err.requestOptions;
    final Response<Object?>? response = err.response;
    _logger.error(
      'API request failed: ${mapped.runtimeType} — ${mapped.message}',
      error: err.error ?? err,
      stackTrace: err.stackTrace,
      context: <String, Object?>{
        'url': request.uri.toString(),
        'method': request.method,
        'requestHeaders': LogRedaction.redact(request.headers),
        'requestBody': LogRedaction.describeBody(request.data),
        'responseStatusCode': response?.statusCode,
        'responseBody': LogRedaction.describeBody(response?.data),
        'dioExceptionType': err.type.name,
        'dioMessage': err.message,
        'mappedException': mapped.runtimeType.toString(),
        'technicalMessage': mapped.technicalMessage,
      },
    );
  }

  static NetworkException mapDioException(DioException err) {
    if (err.error is NetworkException) {
      return err.error as NetworkException;
    }

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      return NetworkTimeoutException(
        technicalMessage: err.message,
      );
    }

    if (err.type == DioExceptionType.connectionError ||
        err.error is SocketException) {
      return _mapConnectionFailure(err);
    }

    if (err.type == DioExceptionType.badCertificate) {
      return SslFailureException(
        technicalMessage: err.message,
      );
    }

    final Response<Object?>? response = err.response;
    if (response == null) {
      return UnknownNetworkException(
        message: err.message ?? 'Network connection issue.',
        technicalMessage: err.toString(),
      );
    }

    final int statusCode = response.statusCode ?? 500;
    final String? serverMessage = _extractServerMessage(response.data);

    return switch (statusCode) {
      401 => UnauthorizedException(
          message: serverMessage ?? 'Session expired. Please sign in again.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      403 => ForbiddenException(
          message: serverMessage ?? 'Access denied.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      404 => NotFoundException(
          message: serverMessage ?? 'Resource not found.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      409 => ConflictException(
          message: serverMessage ?? 'Data conflict occurred.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      422 => ValidationException(
          message: serverMessage ?? 'Validation failed.',
          statusCode: statusCode,
          responseBody: response.data,
          fieldErrors: _extractFieldErrors(response.data),
          technicalMessage: err.message,
        ),
      429 => RateLimitException(
          message: serverMessage ?? 'Rate limit exceeded.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      503 => ServiceUnavailableException(
          message: serverMessage ??
              'The service is temporarily unavailable. Please try again shortly.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      >= 400 && <= 499 => UnknownNetworkException(
          message: serverMessage ?? 'Request failed with status $statusCode.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      >= 500 && <= 599 => ServerErrorException(
          message: serverMessage ?? 'Server error occurred.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      _ => UnknownNetworkException(
          message: serverMessage ?? 'Unexpected network status code.',
          statusCode: statusCode,
          responseBody: response.data,
          technicalMessage: err.message,
        ),
    };
  }

  /// `DioExceptionType.connectionError` covers everything from "no network
  /// hardware up" to "DNS didn't resolve" to "TCP connect refused" — these
  /// have very different causes (device offline vs. wrong API base URL for
  /// this platform vs. backend process not running) and should not all
  /// produce the same "check your internet connection" message.
  static NetworkException _mapConnectionFailure(DioException err) {
    final Object? inner = err.error;
    if (inner is SocketException) {
      final String combinedMessage =
          '${inner.message} ${inner.osError?.message ?? ''}'.toLowerCase();
      if (combinedMessage.contains('connection refused')) {
        return ConnectionRefusedException(technicalMessage: inner.toString());
      }
    }
    return NoInternetException(
      technicalMessage: inner?.toString() ?? err.message,
    );
  }

  /// The backend's actual error envelope (see
  /// `backend/app/core/exception_handlers.py::_error_response`) is
  /// `{"error": {"code", "message", "details"}, "request_id"}` — checked
  /// first. The flatter `{"detail": ...}` / `{"message": ...}` shapes are
  /// kept as a fallback for responses that never reach the app's custom
  /// exception handler (e.g. an upstream proxy/gateway error page, or raw
  /// FastAPI validation errors).
  static String? _extractServerMessage(Object? data) {
    if (data is! Map<String, Object?>) {
      return null;
    }
    final Object? errorField = data['error'];
    if (errorField is Map<String, Object?> && errorField['message'] is String) {
      return errorField['message'] as String;
    }
    if (data['detail'] is String) {
      return data['detail'] as String;
    }
    if (data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }

  static Map<String, String> _extractFieldErrors(Object? data) {
    if (data is! Map<String, Object?>) {
      return const <String, String>{};
    }

    final Object? errorField = data['error'];
    if (errorField is Map<String, Object?> && errorField['details'] is List<Object?>) {
      final Map<String, String> errors = _fieldErrorsFrom(
        errorField['details'] as List<Object?>,
        locationKey: 'location',
        messageKey: 'message',
      );
      if (errors.isNotEmpty) {
        return errors;
      }
    }

    if (data['detail'] is List<Object?>) {
      return _fieldErrorsFrom(
        data['detail'] as List<Object?>,
        locationKey: 'loc',
        messageKey: 'msg',
      );
    }

    return const <String, String>{};
  }

  static Map<String, String> _fieldErrorsFrom(
    List<Object?> items, {
    required String locationKey,
    required String messageKey,
  }) {
    final Map<String, String> errors = <String, String>{};
    for (final Object? item in items) {
      if (item is Map<String, Object?>) {
        final List<Object?>? loc = item[locationKey] as List<Object?>?;
        final String field = loc?.last.toString() ?? 'field';
        final String msg = item[messageKey]?.toString() ?? 'Invalid value';
        errors[field] = msg;
      }
    }
    return errors;
  }
}
