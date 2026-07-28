import 'package:equatable/equatable.dart';

enum AuthFailureType {
  invalidCredentials,
  sessionExpired,
  network,
  connectionRefused,
  timeout,
  serverUnavailable,
  forbidden,
  notFound,
  validation,
  server,
  malformedResponse,
  storage,
  usernameTaken,
  unknown,
}

final class AuthFailure extends Equatable implements Exception {
  const AuthFailure(this.type, {this.serverMessage, this.technicalMessage});

  final AuthFailureType type;

  /// The backend's own human-readable error message (e.g. "This username is
  /// already taken."), when one was returned — safe to show to the user
  /// as-is, and preferred over the generic per-[type] message so the UI
  /// reflects what actually went wrong instead of a canned guess. Never
  /// present for pure connectivity failures (no internet, timeout,
  /// connection refused), since no response was ever received.
  final String? serverMessage;

  /// Debug-only detail (raw exception text, stack info) — never shown to
  /// the user, only written to logs via [AppLogger].
  final String? technicalMessage;

  @override
  List<Object?> get props => <Object?>[type, serverMessage, technicalMessage];

  @override
  String toString() => 'AuthFailure($type, serverMessage: $serverMessage, technicalMessage: $technicalMessage)';
}
