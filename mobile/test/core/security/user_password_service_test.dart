import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/user_password_service.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

class _InMemorySecureStorageService implements SecureStorageService {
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
  group('DefaultUserPasswordService', () {
    const String userId = 'user-1';
    late _InMemorySecureStorageService storage;
    late DefaultUserPasswordService service;

    setUp(() {
      storage = _InMemorySecureStorageService();
      service = DefaultUserPasswordService(storage);
    });

    test('is not registered until register() is called', () async {
      expect(await service.isRegistered(userId), isFalse);

      await service.register(userId: userId, password: 'Sup3r!Secret');

      expect(await service.isRegistered(userId), isTrue);
    });

    test('verifies a matching password', () async {
      await service.register(userId: userId, password: 'Sup3r!Secret');

      expect(
        await service.verifyPassword(userId: userId, password: 'Sup3r!Secret'),
        isTrue,
      );
    });

    test('rejects a wrong password', () async {
      await service.register(userId: userId, password: 'Sup3r!Secret');

      expect(
        await service.verifyPassword(userId: userId, password: 'wrong-password'),
        isFalse,
      );
    });

    test('rejects any password before registration', () async {
      expect(
        await service.verifyPassword(userId: userId, password: 'x'),
        isFalse,
      );
    });

    test('removePassword clears registration', () async {
      await service.register(userId: userId, password: 'Sup3r!Secret');
      await service.removePassword(userId);

      expect(await service.isRegistered(userId), isFalse);
      expect(
        await service.verifyPassword(userId: userId, password: 'Sup3r!Secret'),
        isFalse,
      );
    });

    test('stores a salted SHA-256 hash, never the raw password', () async {
      await service.register(userId: userId, password: 'Sup3r!Secret');

      final String? stored = await storage.read(
        'vasool_os_user_${userId}_password_hash',
      );
      expect(stored, isNotNull);
      expect(stored, isNot('Sup3r!Secret'));
      expect(stored, hasLength(64));

      final _InMemorySecureStorageService otherStorage =
          _InMemorySecureStorageService();
      final DefaultUserPasswordService otherService =
          DefaultUserPasswordService(otherStorage);
      await otherService.register(userId: userId, password: 'Sup3r!Secret');
      final String? otherStored = await otherStorage.read(
        'vasool_os_user_${userId}_password_hash',
      );
      expect(otherStored, isNot(stored));
    });

    test('keeps passwords isolated per user — same password hashes differently', () async {
      const String otherUserId = 'user-2';
      await service.register(userId: userId, password: 'Sup3r!Secret');
      await service.register(userId: otherUserId, password: 'Sup3r!Secret');

      final String? hashA = await storage.read(
        'vasool_os_user_${userId}_password_hash',
      );
      final String? hashB = await storage.read(
        'vasool_os_user_${otherUserId}_password_hash',
      );
      expect(hashA, isNot(hashB));
    });

    test('one user\'s password never verifies for another user', () async {
      const String otherUserId = 'user-2';
      await service.register(userId: userId, password: 'AlicePass1!');
      await service.register(userId: otherUserId, password: 'BobPass1!');

      expect(
        await service.verifyPassword(
          userId: otherUserId,
          password: 'AlicePass1!',
        ),
        isFalse,
      );
      expect(
        await service.verifyPassword(userId: userId, password: 'BobPass1!'),
        isFalse,
      );
    });
  });
}
