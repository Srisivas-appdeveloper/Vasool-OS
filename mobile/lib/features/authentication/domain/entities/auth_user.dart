import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

part 'auth_user.freezed.dart';
part 'auth_user.g.dart';

@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String displayName,
    required String businessId,
    String? phone,
    String? email,
    @Default(<String>[]) List<String> roles,
  }) = _AuthUser;

  factory AuthUser.fromJson(Map<String, Object?> json) =>
      _$AuthUserFromJson(json);
}

extension AuthUserX on AuthUser {
  UserRole get role {
    if (roles.contains('superAdmin')) return UserRole.superAdmin;
    if (roles.contains('partner')) return UserRole.partner;
    if (roles.contains('manager')) return UserRole.manager;
    return UserRole.collector;
  }
}
