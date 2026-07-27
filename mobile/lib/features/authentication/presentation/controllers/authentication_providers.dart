import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_local_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/local_authentication_data_source.dart';
import 'package:vasool_os/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/login.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/logout.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/refresh_authentication.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/restore_authentication.dart';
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

// On-device auth until a real backend registration/authentication API
// exists — see `LocalAuthenticationDataSource`'s doc comment. Swapping this
// back to `ApiAuthenticationRemoteDataSource(ref.watch(apiClientProvider))`
// is the only change needed to move to a real backend.
final Provider<AuthenticationRemoteDataSource>
authenticationRemoteDataSourceProvider =
    Provider<AuthenticationRemoteDataSource>(
      (Ref ref) => LocalAuthenticationDataSource(
        ref.watch(businessUserRepositoryProvider),
        ref.watch(userPasswordServiceProvider),
        ref.watch(settingsRepositoryProvider),
        ref.watch(customerUuidGeneratorProvider),
        ref.watch(auditLoggerProvider),
      ),
    );

final Provider<AuthenticationRepository> authenticationRepositoryProvider =
    Provider<AuthenticationRepository>(
      (Ref ref) => AuthenticationRepositoryImpl(
        remote: ref.watch(authenticationRemoteDataSourceProvider),
        local: ref.watch(authenticationLocalDataSourceProvider),
        deviceIdentification: ref.watch(deviceIdentificationServiceProvider),
        logger: ref.watch(appLoggerProvider),
      ),
    );

final Provider<Login> loginProvider = Provider<Login>(
  (Ref ref) => Login(ref.watch(authenticationRepositoryProvider)),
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
