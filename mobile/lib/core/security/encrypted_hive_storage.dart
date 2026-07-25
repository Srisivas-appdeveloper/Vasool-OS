import 'dart:convert';
import 'dart:math';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

abstract interface class EncryptedHiveStorage {
  Future<List<int>> getOrCreateEncryptionKey();
}

final class DefaultEncryptedHiveStorage implements EncryptedHiveStorage {
  DefaultEncryptedHiveStorage(this._secureStorage);

  final SecureStorageService _secureStorage;
  static const String _hiveKeyName = 'vasool_os_hive_aes256_key';

  @override
  Future<List<int>> getOrCreateEncryptionKey() async {
    final String? existingKeyBase64 = await _secureStorage.read(_hiveKeyName);
    if (existingKeyBase64 != null) {
      return base64Decode(existingKeyBase64);
    }

    final Random secureRandom = Random.secure();
    final List<int> newKey = List<int>.generate(32, (_) => secureRandom.nextInt(256));
    final String encodedKey = base64Encode(newKey);
    await _secureStorage.write(_hiveKeyName, encodedKey);
    return newKey;
  }
}
