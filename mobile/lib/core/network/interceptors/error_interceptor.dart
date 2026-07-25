import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';

/// Interceptor that transforms raw DioExceptions into domain-specific NetworkExceptions.
final class ErrorInterceptor extends Interceptor {
  const ErrorInterceptor();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final NetworkException mappedException = mapDioException(err);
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
      return NoInternetException(
        technicalMessage: err.message,
      );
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
          technicalMessage: err.message,
        ),
      403 => ForbiddenException(
          message: serverMessage ?? 'Access denied.',
          technicalMessage: err.message,
        ),
      404 => NotFoundException(
          message: serverMessage ?? 'Resource not found.',
          technicalMessage: err.message,
        ),
      409 => ConflictException(
          message: serverMessage ?? 'Data conflict occurred.',
          responseBody: response.data,
          technicalMessage: err.message,
        ),
      422 => ValidationException(
          message: serverMessage ?? 'Validation failed.',
          fieldErrors: _extractFieldErrors(response.data),
          technicalMessage: err.message,
        ),
      429 => RateLimitException(
          message: serverMessage ?? 'Rate limit exceeded.',
          technicalMessage: err.message,
        ),
      >= 500 && <= 599 => ServerErrorException(
          message: serverMessage ?? 'Server error occurred.',
          statusCode: statusCode,
          technicalMessage: err.message,
        ),
      _ => UnknownNetworkException(
          message: serverMessage ?? 'Unexpected network status code.',
          statusCode: statusCode,
          technicalMessage: err.message,
        ),
    };
  }

  static String? _extractServerMessage(Object? data) {
    if (data is Map<String, Object?>) {
      if (data['detail'] is String) {
        return data['detail'] as String;
      }
      if (data['message'] is String) {
        return data['message'] as String;
      }
    }
    return null;
  }

  static Map<String, String> _extractFieldErrors(Object? data) {
    final Map<String, String> errors = <String, String>{};
    if (data is Map<String, Object?> && data['detail'] is List<Object?>) {
      final List<Object?> details = data['detail'] as List<Object?>;
      for (final Object? item in details) {
        if (item is Map<String, Object?>) {
          final List<Object?>? loc = item['loc'] as List<Object?>?;
          final String field = loc?.last.toString() ?? 'field';
          final String msg = item['msg']?.toString() ?? 'Invalid value';
          errors[field] = msg;
        }
      }
    }
    return errors;
  }
}
