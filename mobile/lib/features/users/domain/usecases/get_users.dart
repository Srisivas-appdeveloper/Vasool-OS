import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

final class GetUsers {
  const GetUsers(this._repository);

  final BusinessUserRepository _repository;

  Future<BusinessUserPage> call(BusinessUserQuery query) =>
      _repository.getUsers(query);
}
