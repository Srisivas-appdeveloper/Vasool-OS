import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_local_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/login.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/logout.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/refresh_authentication.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/register_business.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/restore_authentication.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/sync_after_login.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';
import 'package:vasool_os/features/users/presentation/providers/business_user_providers.dart';

final Provider<AuthenticationLocalDataSource>
authenticationLocalDataSourceProvider = Provider<AuthenticationLocalDataSource>(
  (Ref ref) => SecureAuthenticationLocalDataSource(
    ref.watch(sessionManagerProvider),
    ref.watch(secureStorageProvider),
  ),
);

// Authentication and business registration are backend-first: they always
// require connectivity and are the source of truth for accounts, unlike
// Customer/Collection/Settings data which stay local-first and sync in the
// background (see AppConfig.enableBackendSync).
final Provider<AuthenticationRemoteDataSource>
authenticationRemoteDataSourceProvider =
    Provider<AuthenticationRemoteDataSource>(
      (Ref ref) => ApiAuthenticationRemoteDataSource(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

final Provider<AuthenticationRepository> authenticationRepositoryProvider =
    Provider<AuthenticationRepository>(
      (Ref ref) => AuthenticationRepositoryImpl(
        remote: ref.watch(authenticationRemoteDataSourceProvider),
        local: ref.watch(authenticationLocalDataSourceProvider),
        deviceIdentification: ref.watch(deviceIdentificationServiceProvider),
        logger: ref.watch(appLoggerProvider),
        reachability: ref.watch(backendReachabilityServiceProvider),
      ),
    );

final Provider<Login> loginProvider = Provider<Login>(
  (Ref ref) => Login(ref.watch(authenticationRepositoryProvider)),
);

final Provider<Register> registerProvider = Provider<Register>(
  (Ref ref) => Register(ref.watch(authenticationRepositoryProvider)),
);

final Provider<Logout> logoutProvider = Provider<Logout>(
  (Ref ref) => Logout(ref.watch(authenticationRepositoryProvider)),
);

final Provider<RestoreAuthentication> restoreAuthenticationProvider =
    Provider<RestoreAuthentication>(
      (Ref ref) =>
          RestoreAuthentication(ref.watch(authenticationRepositoryProvider)),
    );

final Provider<RefreshAuthentication> refreshAuthenticationProvider =
    Provider<RefreshAuthentication>(
      (Ref ref) =>
          RefreshAuthentication(ref.watch(authenticationRepositoryProvider)),
    );

final Provider<SyncAfterLogin> syncAfterLoginProvider =
    Provider<SyncAfterLogin>(
      (Ref ref) => SyncAfterLogin(
        settingsRepository: ref.watch(settingsRepositoryProvider),
        businessUserRepository: ref.watch(businessUserRepositoryProvider),
        customerApiService: ref.watch(customerApiServiceProvider),
        collectionApiService: ref.watch(collectionApiServiceProvider),
        customerLocalDataSource: ref.watch(customerLocalDataSourceProvider),
        collectionLocalDataSource: ref.watch(collectionLocalDataSourceProvider),
        invalidateApp: () =>
            ref.read(appInvalidatorProvider).invalidateAll(),
        logger: ref.watch(appLoggerProvider),
      ),
    );
