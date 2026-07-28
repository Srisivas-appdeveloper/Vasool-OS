import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/register_business_credentials.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class Register {
  const Register(this._repository);

  final AuthenticationRepository _repository;

  Future<AuthSession> call(RegisterBusinessCredentials credentials) =>
      _repository.register(credentials);
}
