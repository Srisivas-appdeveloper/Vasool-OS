import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';

abstract interface class AuthenticationService {
  Future<void> clearSession();

  Future<SessionTokens?> restoreSession();

  Future<void> saveSession(SessionTokens session);
}

final class SecureAuthenticationService implements AuthenticationService {
  SecureAuthenticationService(this._sessionManager);

  final SessionManager _sessionManager;

  @override
  Future<void> clearSession() => _sessionManager.clear();

  @override
  Future<SessionTokens?> restoreSession() async {
    final SessionTokens? session = await _sessionManager.read();
    final DateTime? refreshExpiry = session?.refreshTokenExpiresAt;
    if (refreshExpiry != null &&
        refreshExpiry.isBefore(DateTime.now().toUtc())) {
      await clearSession();
      return null;
    }
    return session;
  }

  @override
  Future<void> saveSession(SessionTokens session) =>
      _sessionManager.save(session);
}
