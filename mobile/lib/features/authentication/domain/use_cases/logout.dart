import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';

final class Logout {
  const Logout(this._repository);

  final AuthenticationRepository _repository;

  Future<void> call() => _repository.logout();
}
