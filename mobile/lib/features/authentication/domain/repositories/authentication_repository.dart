import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';

abstract interface class AuthenticationRepository {
  Future<AuthSession> login(LoginCredentials credentials);

  Future<void> logout();

  Future<AuthSession?> restoreSession();

  Future<SessionTokens?> refresh(SessionTokens currentSession);
}
