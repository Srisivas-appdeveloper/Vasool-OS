import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/app_lock_service.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DefaultAppLockService Lifecycle & PIN Lockout', () {
    late InMemorySecureStorageService storage;
    late DefaultMpinService mpinService;
    late MockBiometricService bioService;
    late DefaultAppLockService lockService;

    setUp(() async {
      storage = InMemorySecureStorageService();
      mpinService = DefaultMpinService(storage);
      await mpinService.createMpin('1234');
      bioService = MockBiometricService(secureStorage: storage);
      lockService = DefaultAppLockService(
        biometricService: bioService,
        mpinService: mpinService,
        inactivityLockThreshold: const Duration(milliseconds: 10),
      );
    });

    test('verifies correct PIN and unlocks app', () async {
      expect(await lockService.isPinSet(), isTrue);
      final result = await lockService.verifyPin('1234');
      expect(result, isTrue);
      expect(await lockService.isAppLocked(), isFalse);
    });

    test('locks out user after 5 failed PIN attempts', () async {
      for (int i = 0; i < 4; i++) {
        expect(await lockService.verifyPin('0000'), isFalse);
        expect(await lockService.isLockedOut(), isFalse);
      }

      // 5th failed attempt triggers lockout
      expect(await lockService.verifyPin('0000'), isFalse);
      expect(await lockService.isLockedOut(), isTrue);
      expect(lockService.remainingLockoutSeconds, greaterThan(0));

      // Even correct PIN is rejected during lockout
      expect(await lockService.verifyPin('1234'), isFalse);
    });

    test('unlocks via biometrics', () async {
      await bioService.setBiometricsEnabled(true);
      await lockService.lockApp();
      expect(await lockService.isAppLocked(), isTrue);

      final result = await lockService.unlockWithBiometrics();
      expect(result, isTrue);
      expect(await lockService.isAppLocked(), isFalse);
    });

    test('locks app when backgrounded beyond threshold', () async {
      expect(await lockService.isAppLocked(), isFalse);

      lockService.onAppLifecycleStateChanged(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      lockService.onAppLifecycleStateChanged(AppLifecycleState.resumed);
      await Future<void>.delayed(Duration.zero);

      expect(await lockService.isAppLocked(), isTrue);
    });
  });
}
