import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/data/datasources/business_user_local_data_source.dart';
import 'package:vasool_os/features/users/data/repositories/business_user_repository_impl.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';
import 'package:vasool_os/features/users/domain/usecases/change_user_role.dart';
import 'package:vasool_os/features/users/domain/usecases/create_user.dart';
import 'package:vasool_os/features/users/domain/usecases/deactivate_user.dart';
import 'package:vasool_os/features/users/domain/usecases/get_users.dart';
import 'package:vasool_os/features/users/domain/usecases/reset_user_mpin.dart';
import 'package:vasool_os/features/users/domain/usecases/reset_user_password.dart';
import 'package:vasool_os/features/users/domain/usecases/update_user.dart';

final Provider<UuidGenerator> businessUserUuidGeneratorProvider =
    Provider<UuidGenerator>((Ref ref) => SecureUuidV4Generator());

final Provider<BusinessUserLocalDataSource> businessUserLocalDataSourceProvider =
    Provider<BusinessUserLocalDataSource>(
      (Ref ref) =>
          HiveBusinessUserLocalDataSource(ref.watch(localDatabaseProvider).users),
    );

final Provider<BusinessUserRepository> businessUserRepositoryProvider =
    Provider<BusinessUserRepository>((Ref ref) {
      return BusinessUserRepositoryImpl(
        local: ref.watch(businessUserLocalDataSourceProvider),
        syncQueue: ref.watch(syncQueueProvider),
        syncEngine: ref.watch(gatedSyncEngineProvider),
        logger: ref.watch(appLoggerProvider),
        uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
      );
    });

final Provider<GetUsers> getUsersProvider = Provider<GetUsers>(
  (Ref ref) => GetUsers(ref.watch(businessUserRepositoryProvider)),
);

final Provider<CreateUser> createUserProvider = Provider<CreateUser>(
  (Ref ref) => CreateUser(
    repository: ref.watch(businessUserRepositoryProvider),
    passwordService: ref.watch(userPasswordServiceProvider),
    mpinService: ref.watch(mpinServiceProvider),
    uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
    auditLogger: ref.watch(auditLoggerProvider),
  ),
);

final Provider<UpdateUser> updateUserProvider = Provider<UpdateUser>(
  (Ref ref) => UpdateUser(
    repository: ref.watch(businessUserRepositoryProvider),
    uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
    auditLogger: ref.watch(auditLoggerProvider),
  ),
);

final Provider<DeactivateUser> deactivateUserProvider =
    Provider<DeactivateUser>(
      (Ref ref) => DeactivateUser(
        repository: ref.watch(businessUserRepositoryProvider),
        uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
        auditLogger: ref.watch(auditLoggerProvider),
      ),
    );

final Provider<ChangeUserRole> changeUserRoleProvider =
    Provider<ChangeUserRole>(
      (Ref ref) => ChangeUserRole(
        repository: ref.watch(businessUserRepositoryProvider),
        uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
        auditLogger: ref.watch(auditLoggerProvider),
      ),
    );

final Provider<ResetUserPassword> resetUserPasswordProvider =
    Provider<ResetUserPassword>(
      (Ref ref) => ResetUserPassword(
        repository: ref.watch(businessUserRepositoryProvider),
        passwordService: ref.watch(userPasswordServiceProvider),
        uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
        auditLogger: ref.watch(auditLoggerProvider),
      ),
    );

final Provider<ResetUserMpin> resetUserMpinProvider = Provider<ResetUserMpin>(
  (Ref ref) => ResetUserMpin(
    repository: ref.watch(businessUserRepositoryProvider),
    mpinService: ref.watch(mpinServiceProvider),
    uuidGenerator: ref.watch(businessUserUuidGeneratorProvider),
    auditLogger: ref.watch(auditLoggerProvider),
  ),
);
