import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_local_data_source.dart';
import 'package:vasool_os/features/authentication/data/data_sources/authentication_remote_data_source.dart';
import 'package:vasool_os/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:vasool_os/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/login.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/logout.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/refresh_authentication.dart';
import 'package:vasool_os/features/authentication/domain/use_cases/restore_authentication.dart';

final Provider<AuthenticationLocalDataSource>
authenticationLocalDataSourceProvider = Provider<AuthenticationLocalDataSource>(
  (Ref ref) => SecureAuthenticationLocalDataSource(
    ref.watch(sessionManagerProvider),
    ref.watch(secureStorageProvider),
  ),
);

final Provider<AuthenticationRemoteDataSource>
authenticationRemoteDataSourceProvider =
    Provider<AuthenticationRemoteDataSource>(
      (Ref ref) =>
          ApiAuthenticationRemoteDataSource(ref.watch(apiClientProvider)),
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
