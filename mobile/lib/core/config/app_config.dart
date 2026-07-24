enum AppEnvironment { development, staging, production }

final class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableCertificatePinning,
  });

  factory AppConfig.fromEnvironment() {
    const String environmentName = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    const String apiBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.invalid',
    );
    const bool certificatePinning = bool.fromEnvironment(
      'ENABLE_CERTIFICATE_PINNING',
    );

    return AppConfig(
      environment: AppEnvironment.values.firstWhere(
        (AppEnvironment value) => value.name == environmentName,
        orElse: () => AppEnvironment.development,
      ),
      apiBaseUrl: Uri.parse(apiBaseUrl),
      enableCertificatePinning: certificatePinning,
    );
  }

  final AppEnvironment environment;
  final Uri apiBaseUrl;
  final bool enableCertificatePinning;

  bool get isProduction => environment == AppEnvironment.production;
}
