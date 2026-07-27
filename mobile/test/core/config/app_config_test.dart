import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/config/app_config.dart';

AppConfig _configFor(String url, {bool enableBackendSync = false}) => AppConfig(
  environment: AppEnvironment.development,
  apiBaseUrl: Uri.parse(url),
  enableCertificatePinning: false,
  enableBackendSync: enableBackendSync,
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

  group('AppConfig.enableBackendSync', () {
    test('defaults to false when not specified', () {
      expect(_configFor('https://api.vasool.example.com').enableBackendSync, isFalse);
    });
  });

  group('AppConfig.shouldSyncWithBackend', () {
    test('is false when a real URL is configured but sync is disabled', () {
      expect(
        _configFor('https://api.vasool.example.com').shouldSyncWithBackend,
        isFalse,
      );
    });

    test('is false when sync is enabled but the URL is still the placeholder', () {
      expect(
        _configFor('https://api.invalid', enableBackendSync: true)
            .shouldSyncWithBackend,
        isFalse,
      );
    });

    test('is true only when both a real URL and enableBackendSync are set', () {
      expect(
        _configFor(
          'https://api.vasool.example.com',
          enableBackendSync: true,
        ).shouldSyncWithBackend,
        isTrue,
      );
    });
  });
}
