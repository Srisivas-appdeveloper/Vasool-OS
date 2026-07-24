import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class RestoreAuthentication {
  const RestoreAuthentication(this._repository);

  final AuthenticationRepository _repository;

  Future<AuthSession?> call() => _repository.restoreSession();
}
