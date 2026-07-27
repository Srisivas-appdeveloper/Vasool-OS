import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';

abstract interface class BusinessUserRepository {
  Future<BusinessUserPage> getUsers(BusinessUserQuery query);

  Future<BusinessUser?> getUser(String userId);

  Future<BusinessUser?> findByUsername(String username);

  Future<bool> isUsernameTaken(String username, {String? excludingUserId});

  Future<BusinessUser> saveUser(BusinessUser user);
}
