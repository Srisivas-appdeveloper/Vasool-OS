import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

class InMemorySecureStorageService implements SecureStorageService {
  final Map<String, String> _storage = <String, String>{};

  @override
  Future<void> delete(String key) async => _storage.remove(key);

  @override
  Future<void> deleteAll() async => _storage.clear();

  @override
  Future<String?> read(String key) async => _storage[key];

  @override
  Future<void> write(String key, String value) async => _storage[key] = value;
}

void main() {
  group('DefaultBiometricService & MockBiometricService', () {
    late InMemorySecureStorageService storage;

    setUp(() {
      storage = InMemorySecureStorageService();
    });

    test('DefaultBiometricService persists preference in SecureStorage', () async {
      final service = DefaultBiometricService(secureStorage: storage);
      expect(await service.isBiometricsEnabled(), isFalse);

      await service.setBiometricsEnabled(true);
      expect(await service.isBiometricsEnabled(), isTrue);

      final val = await storage.read('vasool_os_biometric_enabled');
      expect(val, 'true');
    });

    test('returns available biometrics list when enabled', () async {
      final service = MockBiometricService(secureStorage: storage);
      expect(await service.isBiometricsAvailable(), isTrue);

      final biometrics = await service.getAvailableBiometrics();
      expect(biometrics, contains(BiometricType.fingerprint));
      expect(biometrics, contains(BiometricType.face));
    });

    test('returns empty list and false auth when unavailable', () async {
      final service = MockBiometricService(isAvailable: false, secureStorage: storage);
      expect(await service.isBiometricsAvailable(), isFalse);
      expect(await service.getAvailableBiometrics(), isEmpty);

      final result = await service.authenticateWithBiometrics(reason: 'Test');
      expect(result, isFalse);
    });

    test('authenticates successfully when enabled', () async {
      final service = MockBiometricService(secureStorage: storage);
      await service.setBiometricsEnabled(true);
      final result = await service.authenticateWithBiometrics(reason: 'Unlock');
      expect(result, isTrue);
    });
  });
}
