import 'package:google_fonts/google_fonts.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/network/api_client.dart';
import 'package:vasool_os/core/security/certificate_context_factory.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';
import 'package:vasool_os/core/storage/hive_local_database.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/core/storage/sync/pending_changes_queue.dart';

final class AppDependencies {
  const AppDependencies({
    required this.config,
    required this.logger,
    required this.apiClient,
    required this.preferences,
    required this.localDatabase,
    required this.pendingChangesQueue,
    required this.secureStorage,
    required this.sessionManager,
    required this.tokenRefreshHandler,
    required this.sessionInvalidationHandler,
  });

  final ApiClient apiClient;
  final AppConfig config;
  final LocalDatabase localDatabase;
  final AppLogger logger;
  final PendingChangesQueue pendingChangesQueue;
  final AppPreferences preferences;
  final SecureStorageService secureStorage;
  final SessionManager sessionManager;
  final DelegatingTokenRefreshHandler tokenRefreshHandler;
  final DelegatingSessionInvalidationHandler sessionInvalidationHandler;
}

abstract final class AppBootstrap {
  static Future<AppDependencies> initialize({
    CertificateContextFactory certificateContextFactory =
        const SystemCertificateContextFactory(),
  }) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    final AppConfig config = AppConfig.fromEnvironment();
    if (config.enableCertificatePinning &&
        certificateContextFactory is SystemCertificateContextFactory) {
      throw StateError(
        'ENABLE_CERTIFICATE_PINNING requires a pinned certificate context.',
      );
    }

    final AppLogger logger = SafeAppLogger();
    final SecureStorageService secureStorage = FlutterSecureStorageService();
    final LocalDatabase localDatabase = HiveLocalDatabase(secureStorage);
    await localDatabase.initialize();

    final AppPreferences preferences = AppPreferences(
      localDatabase.preferences,
    );
    final PendingChangesQueue queue = HivePendingChangesQueue(
      localDatabase.syncQueue,
    );
    final SessionManager sessionManager = SessionManager(secureStorage);
    final DelegatingTokenRefreshHandler tokenRefreshHandler =
        DelegatingTokenRefreshHandler();
    final DelegatingSessionInvalidationHandler sessionInvalidationHandler =
        DelegatingSessionInvalidationHandler();
    final ApiClient apiClient = await ApiClientFactory.create(
      config: config,
      sessionManager: sessionManager,
      logger: logger,
      certificateContextFactory: certificateContextFactory,
      tokenRefreshHandler: tokenRefreshHandler,
      sessionInvalidationHandler: sessionInvalidationHandler,
    );

    logger.info('Application foundation initialized', <String, Object?>{
      'environment': config.environment.name,
    });

    return AppDependencies(
      config: config,
      logger: logger,
      apiClient: apiClient,
      preferences: preferences,
      localDatabase: localDatabase,
      pendingChangesQueue: queue,
      secureStorage: secureStorage,
      sessionManager: sessionManager,
      tokenRefreshHandler: tokenRefreshHandler,
      sessionInvalidationHandler: sessionInvalidationHandler,
    );
  }
}
