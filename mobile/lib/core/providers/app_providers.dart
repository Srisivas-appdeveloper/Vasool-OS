import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/network/backend_reachability_service.dart';
import 'package:vasool_os/core/security/device_identification_service.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/services/api/business_user_api_service.dart';
import 'package:vasool_os/core/services/api/collection_api_service.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/api/dashboard_api_service.dart';
import 'package:vasool_os/core/services/api/report_api_service.dart';
import 'package:vasool_os/core/services/api/settings_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/services/app_metadata_service.dart';
import 'package:vasool_os/core/services/authentication_service.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/core/services/external_app_launcher.dart';
import 'package:vasool_os/core/services/file_service.dart';
import 'package:vasool_os/core/services/location_service.dart';
import 'package:vasool_os/core/services/permission_service.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';
import 'package:vasool_os/core/storage/hive_local_database.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/core/utils/currency_formatter.dart';
import 'package:vasool_os/core/utils/date_formatter.dart';

final Provider<AppConfig> appConfigProvider = Provider<AppConfig>(
  (Ref ref) => throw UnimplementedError('AppConfig must be overridden.'),
);

final Provider<AppLogger> appLoggerProvider = Provider<AppLogger>(
  (Ref ref) => throw UnimplementedError('AppLogger must be overridden.'),
);

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>(
  (Ref ref) => throw UnimplementedError('ApiClient must be overridden.'),
);

final Provider<DelegatingTokenRefreshHandler> tokenRefreshHandlerProvider =
    Provider<DelegatingTokenRefreshHandler>(
      (Ref ref) =>
          throw UnimplementedError('TokenRefreshHandler must be overridden.'),
    );

final Provider<DelegatingSessionInvalidationHandler>
sessionInvalidationHandlerProvider =
    Provider<DelegatingSessionInvalidationHandler>(
      (Ref ref) => throw UnimplementedError(
        'SessionInvalidationHandler must be overridden.',
      ),
    );

final Provider<AppPreferences> appPreferencesProvider =
    Provider<AppPreferences>(
      (Ref ref) =>
          throw UnimplementedError('AppPreferences must be overridden.'),
    );

final Provider<LocalDatabase> localDatabaseProvider = Provider<LocalDatabase>(
  (Ref ref) => throw UnimplementedError('LocalDatabase must be overridden.'),
);

final Provider<SecureStorageService> secureStorageProvider =
    Provider<SecureStorageService>(
      (Ref ref) =>
          throw UnimplementedError('SecureStorageService must be overridden.'),
    );

final Provider<SessionManager> sessionManagerProvider =
    Provider<SessionManager>(
      (Ref ref) =>
          throw UnimplementedError('SessionManager must be overridden.'),
    );

final Provider<AuthenticationService> authenticationServiceProvider =
    Provider<AuthenticationService>(
      (Ref ref) =>
          SecureAuthenticationService(ref.watch(sessionManagerProvider)),
    );

final Provider<ConnectivityService> connectivityServiceProvider =
    Provider<ConnectivityService>((Ref ref) => ConnectivityPlusService());

final Provider<BackendReachabilityService> backendReachabilityServiceProvider =
    Provider<BackendReachabilityService>(
      (Ref ref) => DioBackendReachabilityService(
        config: ref.watch(appConfigProvider),
        logger: ref.watch(appLoggerProvider),
      ),
    );

final Provider<CustomerApiService> customerApiServiceProvider =
    Provider<CustomerApiService>(
      (Ref ref) => DioCustomerApiService(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

final Provider<CollectionApiService> collectionApiServiceProvider =
    Provider<CollectionApiService>(
      (Ref ref) => DioCollectionApiService(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

final Provider<DashboardApiService> dashboardApiServiceProvider =
    Provider<DashboardApiService>(
      (Ref ref) => DioDashboardApiService(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

final Provider<ReportApiService> reportApiServiceProvider =
    Provider<ReportApiService>(
      (Ref ref) => DioReportApiService(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

final Provider<SettingsApiService> settingsApiServiceProvider =
    Provider<SettingsApiService>(
      (Ref ref) => DioSettingsApiService(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

// User-account operations are backend-first and always-on, unlike
// Customer/Collection/Settings which stay gated by
// AppConfig.enableBackendSync — see BusinessUserRepositoryImpl.
final Provider<BusinessUserApiService> businessUserApiServiceProvider =
    Provider<BusinessUserApiService>(
      (Ref ref) => DioBusinessUserApiService(
        ref.watch(apiClientProvider),
        ref.watch(appLoggerProvider),
      ),
    );

final Provider<FileService> fileServiceProvider = Provider<FileService>(
  (Ref ref) => AppFileService(),
);

final Provider<PermissionService> permissionServiceProvider =
    Provider<PermissionService>((Ref ref) => PlatformPermissionService());

final Provider<LocationService> locationServiceProvider =
    Provider<LocationService>((Ref ref) => const GeolocatorLocationService());

final Provider<ExternalAppLauncher> externalAppLauncherProvider =
    Provider<ExternalAppLauncher>((Ref ref) => const ExternalAppLauncher());

final Provider<AppMetadataService> appMetadataServiceProvider =
    Provider<AppMetadataService>((Ref ref) => PackageAppMetadataService());

final Provider<DeviceIdentificationService>
deviceIdentificationServiceProvider = Provider<DeviceIdentificationService>(
  (Ref ref) => PrivacyPreservingDeviceIdentificationService(
    ref.watch(secureStorageProvider),
  ),
);

final Provider<AppDateFormatter> dateFormatterProvider =
    Provider<AppDateFormatter>((Ref ref) => const AppDateFormatter());

final Provider<AppCurrencyFormatter> currencyFormatterProvider =
    Provider<AppCurrencyFormatter>((Ref ref) => const AppCurrencyFormatter());
