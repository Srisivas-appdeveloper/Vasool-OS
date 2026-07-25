import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/encrypted_hive_storage.dart';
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
  group('DefaultEncryptedHiveStorage Encryption Key Generation', () {
    late InMemorySecureStorageService storage;
    late DefaultEncryptedHiveStorage encryptedHiveStorage;

    setUp(() {
      storage = InMemorySecureStorageService();
      encryptedHiveStorage = DefaultEncryptedHiveStorage(storage);
    });

    test('generates 256-bit (32 byte) key and persists in SecureStorage', () async {
      final key1 = await encryptedHiveStorage.getOrCreateEncryptionKey();
      expect(key1.length, 32);

      final storedKey = await storage.read('vasool_os_hive_aes256_key');
      expect(storedKey, isNotNull);

      final key2 = await encryptedHiveStorage.getOrCreateEncryptionKey();
      expect(key2, equals(key1));
    });
  });
}
