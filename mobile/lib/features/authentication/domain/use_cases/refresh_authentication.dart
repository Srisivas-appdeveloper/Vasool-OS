import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class RefreshAuthentication {
  const RefreshAuthentication(this._repository);

  final AuthenticationRepository _repository;

  Future<SessionTokens?> call(SessionTokens currentSession) =>
      _repository.refresh(currentSession);
}
