import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/login_credentials.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class Login {
  const Login(this._repository);

  final AuthenticationRepository _repository;

  Future<AuthSession> call(LoginCredentials credentials) =>
      _repository.login(credentials);
}
