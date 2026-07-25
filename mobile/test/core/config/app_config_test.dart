import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/config/app_config.dart';

AppConfig _configFor(String url) => AppConfig(
  environment: AppEnvironment.development,
  apiBaseUrl: Uri.parse(url),
  enableCertificatePinning: false,
);

void main() {
  group('AppConfig.hasBackendConfigured', () {
    test('is false for the built-in placeholder host', () {
      expect(_configFor('https://api.invalid').hasBackendConfigured, isFalse);
    });

    test('is false for the placeholder host with a path/port', () {
      expect(
        _configFor('https://api.invalid:8080/v1').hasBackendConfigured,
        isFalse,
      );
    });

    test('is true once a real host is configured', () {
      expect(
        _configFor('https://api.vasool.example.com').hasBackendConfigured,
        isTrue,
      );
    });
  });
}
