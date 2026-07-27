import 'package:flutter_test/flutter_test.dart';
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

  Future<Map<String, String>> readAll() async => Map<String, String>.from(_storage);

  @override
  Future<void> write(String key, String value) async => _storage[key] = value;
}

void main() {
  group('DefaultMpinService Lifecycle & Lockout', () {
    const String userId = 'user-1';
    late InMemorySecureStorageService storage;
    late DefaultMpinService mpinService;

    setUp(() {
      storage = InMemorySecureStorageService();
      mpinService = DefaultMpinService(storage);
    });

    test('creates and validates 4-digit MPIN', () async {
      expect(await mpinService.isMpinSet(userId), isFalse);

      // Rejects non-4-digit MPIN
      final createdInvalid = await mpinService.createMpin(userId, '123');
      expect(createdInvalid, isFalse);

      // Accepts 4-digit numeric MPIN
      final createdValid = await mpinService.createMpin(userId, '4321');
      expect(createdValid, isTrue);
      expect(await mpinService.isMpinSet(userId), isTrue);

      final valid = await mpinService.validateMpin(userId, '4321');
      expect(valid, isTrue);
    });

    test('changes MPIN when old MPIN is valid', () async {
      await mpinService.createMpin(userId, '1111');
      final changed = await mpinService.changeMpin(
        userId: userId,
        oldPin: '1111',
        newPin: '2222',
      );
      expect(changed, isTrue);

      expect(await mpinService.validateMpin(userId, '2222'), isTrue);
    });

    test('locks out after 5 consecutive failed MPIN validations', () async {
      await mpinService.createMpin(userId, '9999');

      for (int i = 0; i < 4; i++) {
        expect(await mpinService.validateMpin(userId, '0000'), isFalse);
        expect(await mpinService.isLockedOut(userId), isFalse);
      }

      // 5th failed attempt triggers lockout
      expect(await mpinService.validateMpin(userId, '0000'), isFalse);
      expect(await mpinService.isLockedOut(userId), isTrue);

      // Even correct MPIN is rejected during lockout
      expect(await mpinService.validateMpin(userId, '9999'), isFalse);
    });

    test('removes MPIN securely', () async {
      await mpinService.createMpin(userId, '8888');
      final removed = await mpinService.removeMpin(userId, '8888');
      expect(removed, isTrue);
      expect(await mpinService.isMpinSet(userId), isFalse);
    });

    test('stores a salted SHA-256 hash, never the raw PIN', () async {
      await mpinService.createMpin(userId, '4321');

      final stored = await storage.read('vasool_os_user_${userId}_mpin_hash');
      expect(stored, isNotNull);
      expect(stored, isNot('4321'));
      expect(stored, hasLength(64)); // SHA-256 hex digest length

      // Two independently-salted services hash the same PIN differently.
      final otherStorage = InMemorySecureStorageService();
      final otherService = DefaultMpinService(otherStorage);
      await otherService.createMpin(userId, '4321');
      final otherStored = await otherStorage.read(
        'vasool_os_user_${userId}_mpin_hash',
      );
      expect(otherStored, isNot(stored));
    });

    test('keeps MPIN and lockout state independent per user', () async {
      const String otherUserId = 'user-2';
      await mpinService.createMpin(userId, '1234');
      await mpinService.createMpin(otherUserId, '5678');

      // A wrong PIN for one user never locks out or leaks into another's.
      for (int i = 0; i < 5; i++) {
        await mpinService.validateMpin(userId, '0000');
      }
      expect(await mpinService.isLockedOut(userId), isTrue);
      expect(await mpinService.isLockedOut(otherUserId), isFalse);
      expect(await mpinService.validateMpin(otherUserId, '5678'), isTrue);
    });
  });
}
