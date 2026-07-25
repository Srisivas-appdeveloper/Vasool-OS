import 'package:equatable/equatable.dart';

/// Base class for all network-related exceptions in Vasool OS.
sealed class NetworkException extends Equatable implements Exception {
  const NetworkException({
    required this.message,
    this.statusCode,
    this.technicalMessage,
  });

  final String message;
  final int? statusCode;
  final String? technicalMessage;

  @override
  List<Object?> get props => <Object?>[message, statusCode, technicalMessage];

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

final class NoInternetException extends NetworkException {
  const NoInternetException({
    super.message = 'No internet connection. Please check your network.',
    super.technicalMessage,
  });
}

final class NetworkTimeoutException extends NetworkException {
  const NetworkTimeoutException({
    super.message = 'Network request timed out. Please try again.',
    super.technicalMessage,
  });
}

final class UnauthorizedException extends NetworkException {
  const UnauthorizedException({
    super.message = 'Session expired. Please sign in again.',
    super.statusCode = 401,
    super.technicalMessage,
  });
}

final class ForbiddenException extends NetworkException {
  const ForbiddenException({
    super.message = 'You do not have permission to access this resource.',
    super.statusCode = 403,
    super.technicalMessage,
  });
}

final class NotFoundException extends NetworkException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.statusCode = 404,
    super.technicalMessage,
  });
}

final class ConflictException extends NetworkException {
  const ConflictException({
    super.message = 'A data conflict occurred. Please refresh and try again.',
    super.statusCode = 409,
    this.responseBody,
    super.technicalMessage,
  });

  final Object? responseBody;

  @override
  List<Object?> get props => <Object?>[...super.props, responseBody];
}

final class ValidationException extends NetworkException {
  const ValidationException({
    super.message = 'Validation failed for request payload.',
    super.statusCode = 422,
    this.fieldErrors = const <String, String>{},
    super.technicalMessage,
  });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => <Object?>[...super.props, fieldErrors];
}

final class RateLimitException extends NetworkException {
  const RateLimitException({
    super.message = 'Too many requests. Please wait a moment and try again.',
    super.statusCode = 429,
    super.technicalMessage,
  });
}

final class ServerErrorException extends NetworkException {
  const ServerErrorException({
    super.message = 'Server error encountered. Please try again later.',
    super.statusCode = 500,
    super.technicalMessage,
  });
}

final class SslFailureException extends NetworkException {
  const SslFailureException({
    super.message = 'Secure connection could not be established.',
    super.technicalMessage,
  });
}

final class UnknownNetworkException extends NetworkException {
  const UnknownNetworkException({
    super.message = 'An unexpected network error occurred.',
    super.statusCode,
    super.technicalMessage,
  });
}
