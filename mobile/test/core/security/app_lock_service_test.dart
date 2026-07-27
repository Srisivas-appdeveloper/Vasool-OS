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
    const String userId = 'user-1';
    late InMemorySecureStorageService storage;
    late DefaultMpinService mpinService;
    late MockBiometricService bioService;
    late DefaultAppLockService lockService;

    setUp(() async {
      storage = InMemorySecureStorageService();
      mpinService = DefaultMpinService(storage);
      await mpinService.createMpin(userId, '1234');
      bioService = MockBiometricService(secureStorage: storage);
      lockService = DefaultAppLockService(
        biometricService: bioService,
        mpinService: mpinService,
        currentUserId: () => userId,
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
      await bioService.setBiometricsEnabled(userId, true);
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

    test(
      'a real device delivers inactive on both the way out and the way '
      'back in; the second one must not reset the pause clock',
      () async {
        // Regression: observed on-device via logcat as
        // resumed -> inactive -> hidden -> paused (backgrounding), then
        // paused -> hidden -> inactive -> resumed (foregrounding). The
        // second `inactive` used to overwrite `_pausedAt` with a
        // just-now timestamp moments before `resumed`, so the elapsed
        // time always looked like ~0ms and the app never locked.
        expect(await lockService.isAppLocked(), isFalse);

        lockService.onAppLifecycleStateChanged(AppLifecycleState.inactive);
        lockService.onAppLifecycleStateChanged(AppLifecycleState.hidden);
        lockService.onAppLifecycleStateChanged(AppLifecycleState.paused);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        lockService.onAppLifecycleStateChanged(AppLifecycleState.hidden);
        lockService.onAppLifecycleStateChanged(AppLifecycleState.inactive);
        lockService.onAppLifecycleStateChanged(AppLifecycleState.resumed);
        await Future<void>.delayed(Duration.zero);

        expect(await lockService.isAppLocked(), isTrue);
      },
    );

    test('lockedListenable and isLockedSync track state reactively', () async {
      final List<bool> observed = <bool>[];
      lockService.lockedListenable.addListener(
        () => observed.add(lockService.isLockedSync),
      );

      expect(lockService.isLockedSync, isFalse);

      await lockService.lockApp();
      expect(lockService.isLockedSync, isTrue);

      final bool unlocked = await lockService.verifyPin('1234');
      expect(unlocked, isTrue);
      expect(lockService.isLockedSync, isFalse);

      expect(observed, <bool>[true, false]);
    });
  });
}
