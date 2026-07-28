import 'package:equatable/equatable.dart';

/// Base class for all network-related exceptions in Vasool OS.
sealed class NetworkException extends Equatable implements Exception {
  const NetworkException({
    required this.message,
    this.statusCode,
    this.technicalMessage,
    this.responseBody,
  });

  final String message;
  final int? statusCode;
  final String? technicalMessage;
  final Object? responseBody;

  @override
  List<Object?> get props => <Object?>[message, statusCode, technicalMessage, responseBody];

  @override
  String toString() => '$runtimeType(statusCode: $statusCode, message: $message)';
}

final class NoInternetException extends NetworkException {
  const NoInternetException({
    super.message = 'No internet connection. Please check your network.',
    super.technicalMessage,
  });
}

/// The device has network connectivity and resolved the host, but nothing
/// is listening on the configured host/port (TCP `ECONNREFUSED`). This
/// almost always means the API base URL is misconfigured for the current
/// platform (wrong host/port, or the backend process isn't running) — a
/// distinct, more actionable condition than [NoInternetException].
final class ConnectionRefusedException extends NetworkException {
  const ConnectionRefusedException({
    super.message = 'Could not connect to the server. Please try again shortly.',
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
    super.responseBody,
  });
}

final class ForbiddenException extends NetworkException {
  const ForbiddenException({
    super.message = 'You do not have permission to access this resource.',
    super.statusCode = 403,
    super.technicalMessage,
    super.responseBody,
  });
}

final class NotFoundException extends NetworkException {
  const NotFoundException({
    super.message = 'The requested resource was not found.',
    super.statusCode = 404,
    super.technicalMessage,
    super.responseBody,
  });
}

final class ConflictException extends NetworkException {
  const ConflictException({
    super.message = 'A data conflict occurred. Please refresh and try again.',
    super.statusCode = 409,
    super.responseBody,
    super.technicalMessage,
  });
}

final class ValidationException extends NetworkException {
  const ValidationException({
    super.message = 'Validation failed for request payload.',
    super.statusCode = 422,
    this.fieldErrors = const <String, String>{},
    super.technicalMessage,
    super.responseBody,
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
    super.responseBody,
  });
}

final class ServerErrorException extends NetworkException {
  const ServerErrorException({
    super.message = 'Server error encountered. Please try again later.',
    super.statusCode = 500,
    super.technicalMessage,
    super.responseBody,
  });
}

/// HTTP 503 — the server process responded but reported it cannot currently
/// handle the request (e.g. a dependency like the database is down), unlike
/// [ServerErrorException] (an application-level crash) or
/// [ConnectionRefusedException]/[NoInternetException] (nothing reachable at
/// all).
final class ServiceUnavailableException extends NetworkException {
  const ServiceUnavailableException({
    super.message = 'The service is temporarily unavailable. Please try again shortly.',
    super.statusCode = 503,
    super.technicalMessage,
    super.responseBody,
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
    super.responseBody,
  });
}
