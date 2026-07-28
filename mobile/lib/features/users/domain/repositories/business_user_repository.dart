import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

/// Team-member accounts are backend-authoritative (unlike Customers and
/// Collections, which stay local-first) — a Partner logging in on their own
/// phone must be verified against the same backend record this repository
/// writes to. Every mutating method calls the backend synchronously first
/// and only caches the confirmed result locally afterward; reads are served
/// from that local cache for speed/offline access.
abstract interface class BusinessUserRepository {
  Future<BusinessUserPage> getUsers(BusinessUserQuery query);

  Future<BusinessUser?> getUser(String userId);

  Future<BusinessUser?> findByUsername(String username);

  Future<bool> isUsernameTaken(String username, {String? excludingUserId});

  /// Creates a team member on the backend first, then caches the confirmed
  /// profile locally. `businessId`/`status`/`id`/timestamps are all assigned
  /// server-side, so they aren't accepted here.
  Future<BusinessUser> createUser({
    required String fullName,
    required String username,
    required String phone,
    required String password,
    required UserRole role,
    String? email,
  });

  /// Updates an existing team member's profile, role, or status on the
  /// backend first, then caches the confirmed result locally.
  Future<BusinessUser> updateUser(BusinessUser user);

  /// Resets a team member's password on the backend — there is no local
  /// password store to keep in sync (see [BusinessUserRepository] doc).
  Future<void> resetPassword({
    required String userId,
    required String newPassword,
  });

  /// Refreshes the local cache from the backend's full user list — called
  /// after login/registration (see the post-login hydration usecase) and
  /// on-demand pull-to-refresh.
  Future<void> refreshFromBackend();
}
