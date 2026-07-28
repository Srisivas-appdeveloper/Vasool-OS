import 'dart:io';

enum AppEnvironment { development, staging, production }

final class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableCertificatePinning,
    this.enableBackendSync = false,
  });

  factory AppConfig.fromEnvironment() {
    const String environmentName = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    final String rawApiBaseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.invalid',
    );
    const bool certificatePinning = bool.fromEnvironment(
      'ENABLE_CERTIFICATE_PINNING',
    );
    // The backend persists customers/loans/collections in PostgreSQL, so
    // syncing is on by default; it can still be disabled at build time via
    // `--dart-define=ENABLE_BACKEND_SYNC=false` (e.g. offline demos).
    const bool backendSyncEnabled = bool.fromEnvironment(
      'ENABLE_BACKEND_SYNC',
      defaultValue: true,
    );

    String normalizedUrl = rawApiBaseUrl;
    const bool useEmulatorLoopback = bool.fromEnvironment('USE_EMULATOR_LOOPBACK');
    if (useEmulatorLoopback && Platform.isAndroid && normalizedUrl.contains('localhost')) {
      normalizedUrl = normalizedUrl.replaceAll('localhost', '10.0.2.2');
    }

    return AppConfig(
      environment: AppEnvironment.values.firstWhere(
        (AppEnvironment value) => value.name == environmentName,
        orElse: () => AppEnvironment.development,
      ),
      apiBaseUrl: Uri.parse(normalizedUrl),
      enableCertificatePinning: certificatePinning,
      enableBackendSync: backendSyncEnabled,
    );
  }


  final AppEnvironment environment;
  final Uri apiBaseUrl;
  final bool enableCertificatePinning;

  /// Product-stage switch for backend synchronization, independent of
  /// whether a real API URL is configured. Defaults to `true`; when `false`
  /// every repository treats it as "never call the network," full stop.
  /// Sync only actually runs when a non-placeholder [apiBaseUrl] is also
  /// configured — see [shouldSyncWithBackend].
  final bool enableBackendSync;

  bool get isProduction => environment == AppEnvironment.production;

  /// False when the app is still pointed at the built-in placeholder host
  /// (`api.invalid`, the default when `API_BASE_URL` was never set at build
  /// time). This is purely a URL-configuration check — see
  /// [shouldSyncWithBackend] for the actual "is it safe to call the network
  /// right now" gate that repositories should check.
  bool get hasBackendConfigured => apiBaseUrl.host != 'api.invalid';

  /// The single source of truth repositories should check before making
  /// any backend request: requires both a real (non-placeholder) API URL
  /// *and* [enableBackendSync] to be on.
  bool get shouldSyncWithBackend => enableBackendSync && hasBackendConfigured;
}
