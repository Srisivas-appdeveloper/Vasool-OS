import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

/// Maps an [AuthFailure] (or any other thrown error) into user-facing text.
/// Always prefers the backend's own message when one was returned (see
/// [AuthFailure.serverMessage]) over a canned per-type guess, and always
/// falls back to a specific, non-generic message for connectivity failures
/// (no internet / connection refused / timeout / server unavailable) rather
/// than one catch-all string.
///
/// Shared by every screen that can surface a login/registration failure
/// (`LoginPage`, `BusinessRegistrationPage`) so this mapping — and any
/// future refinement of it — lives in exactly one place.
String authFailureMessage(AppLocalizations strings, Object error) {
  if (error is! AuthFailure) {
    return strings.authenticationUnknownError;
  }
  final String? serverMessage = error.serverMessage;
  if (serverMessage != null && serverMessage.trim().isNotEmpty) {
    return serverMessage;
  }
  return switch (error.type) {
    AuthFailureType.invalidCredentials => strings.invalidCredentials,
    AuthFailureType.sessionExpired => strings.sessionExpired,
    AuthFailureType.network => strings.authenticationNetworkError,
    AuthFailureType.connectionRefused => strings.authenticationConnectionRefusedError,
    AuthFailureType.timeout => strings.authenticationTimeoutError,
    AuthFailureType.serverUnavailable => strings.authenticationServerUnavailableError,
    AuthFailureType.forbidden => strings.authenticationForbiddenError,
    AuthFailureType.notFound => strings.authenticationNotFoundError,
    AuthFailureType.validation => strings.authenticationValidationError,
    AuthFailureType.server => strings.authenticationServerError,
    AuthFailureType.usernameTaken => strings.usernameTaken,
    AuthFailureType.malformedResponse ||
    AuthFailureType.storage ||
    AuthFailureType.unknown => strings.authenticationUnknownError,
  };
}
