import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

/// Per-user login password storage — local-only, used until a real backend
/// registration/authentication API exists. Follows the exact salted-hash
/// pattern already established by [MpinService] so the two coexist as
/// sibling credential stores under secure storage rather than duplicating
/// crypto logic. Each user gets their own hash+salt slot, keyed by user id,
/// so a business with many users doesn't overwrite one user's password
/// when another is registered.
abstract interface class UserPasswordService {
  Future<bool> isRegistered(String userId);

  Future<void> register({required String userId, required String password});

  Future<bool> verifyPassword({
    required String userId,
    required String password,
  });

  Future<void> removePassword(String userId);
}

final class DefaultUserPasswordService implements UserPasswordService {
  DefaultUserPasswordService(this._secureStorage);

  final SecureStorageService _secureStorage;

  String _passwordHashKey(String userId) =>
      'vasool_os_user_${userId}_password_hash';

  String _saltKey(String userId) => 'vasool_os_user_${userId}_password_salt';

  Future<String> _hashPassword(String userId, String password) async {
    final String salt = await _getOrCreateSalt(userId);
    final List<int> bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  Future<String> _getOrCreateSalt(String userId) async {
    final String key = _saltKey(userId);
    final String? existing = await _secureStorage.read(key);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final String salt = base64UrlEncode(bytes);
    await _secureStorage.write(key, salt);
    return salt;
  }

  @override
  Future<bool> isRegistered(String userId) async {
    final String? hash = await _secureStorage.read(_passwordHashKey(userId));
    return hash != null && hash.isNotEmpty;
  }

  @override
  Future<void> register({
    required String userId,
    required String password,
  }) async {
    final String hashed = await _hashPassword(userId, password);
    await _secureStorage.write(_passwordHashKey(userId), hashed);
  }

  @override
  Future<bool> verifyPassword({
    required String userId,
    required String password,
  }) async {
    final String? stored = await _secureStorage.read(_passwordHashKey(userId));
    if (stored == null) {
      return false;
    }
    final String hashedInput = await _hashPassword(userId, password);
    return stored == hashedInput;
  }

  @override
  Future<void> removePassword(String userId) async {
    await _secureStorage.delete(_passwordHashKey(userId));
    await _secureStorage.delete(_saltKey(userId));
  }
}
