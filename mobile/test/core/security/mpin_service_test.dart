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
    late InMemorySecureStorageService storage;
    late DefaultMpinService mpinService;

    setUp(() {
      storage = InMemorySecureStorageService();
      mpinService = DefaultMpinService(storage);
    });

    test('creates and validates 4-digit MPIN', () async {
      expect(await mpinService.isMpinSet(), isFalse);

      // Rejects non-4-digit MPIN
      final createdInvalid = await mpinService.createMpin('123');
      expect(createdInvalid, isFalse);

      // Accepts 4-digit numeric MPIN
      final createdValid = await mpinService.createMpin('4321');
      expect(createdValid, isTrue);
      expect(await mpinService.isMpinSet(), isTrue);

      final valid = await mpinService.validateMpin('4321');
      expect(valid, isTrue);
    });

    test('changes MPIN when old MPIN is valid', () async {
      await mpinService.createMpin('1111');
      final changed = await mpinService.changeMpin(oldPin: '1111', newPin: '2222');
      expect(changed, isTrue);

      expect(await mpinService.validateMpin('2222'), isTrue);
    });

    test('locks out after 5 consecutive failed MPIN validations', () async {
      await mpinService.createMpin('9999');

      for (int i = 0; i < 4; i++) {
        expect(await mpinService.validateMpin('0000'), isFalse);
        expect(await mpinService.isLockedOut(), isFalse);
      }

      // 5th failed attempt triggers lockout
      expect(await mpinService.validateMpin('0000'), isFalse);
      expect(await mpinService.isLockedOut(), isTrue);

      // Even correct MPIN is rejected during lockout
      expect(await mpinService.validateMpin('9999'), isFalse);
    });

    test('removes MPIN securely', () async {
      await mpinService.createMpin('8888');
      final removed = await mpinService.removeMpin('8888');
      expect(removed, isTrue);
      expect(await mpinService.isMpinSet(), isFalse);
    });

    test('stores a salted SHA-256 hash, never the raw PIN', () async {
      await mpinService.createMpin('4321');

      final stored = await storage.read('vasool_os_user_mpin_hash');
      expect(stored, isNotNull);
      expect(stored, isNot('4321'));
      expect(stored, hasLength(64)); // SHA-256 hex digest length

      // Two independently-salted services hash the same PIN differently.
      final otherStorage = InMemorySecureStorageService();
      final otherService = DefaultMpinService(otherStorage);
      await otherService.createMpin('4321');
      final otherStored = await otherStorage.read('vasool_os_user_mpin_hash');
      expect(otherStored, isNot(stored));
    });
  });
}
