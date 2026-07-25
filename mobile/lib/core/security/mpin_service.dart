import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

abstract interface class MpinService {
  Future<bool> isMpinSet();

  Future<bool> createMpin(String pin);

  Future<bool> validateMpin(String pin);

  Future<bool> changeMpin({required String oldPin, required String newPin});

  Future<bool> removeMpin(String pin);

  Future<bool> isLockedOut();

  int get remainingLockoutSeconds;

  int get failedAttempts;
}

final class DefaultMpinService implements MpinService {
  DefaultMpinService(this._secureStorage);

  final SecureStorageService _secureStorage;
  static const String _mpinKey = 'vasool_os_user_mpin_hash';
  static const String _saltKey = 'vasool_os_user_mpin_salt';

  int _failedAttempts = 0;
  DateTime? _lockoutUntil;

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  /// One-way SHA-256 hash salted with a random, per-install value generated
  /// on first use and kept in secure storage — the raw PIN is never
  /// recoverable from what's persisted.
  Future<String> _hashPin(String pin) async {
    final String salt = await _getOrCreateSalt();
    final List<int> bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  Future<String> _getOrCreateSalt() async {
    final String? existing = await _secureStorage.read(_saltKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final String salt = base64UrlEncode(bytes);
    await _secureStorage.write(_saltKey, salt);
    return salt;
  }

  @override
  int get failedAttempts => _failedAttempts;

  @override
  Future<bool> isMpinSet() async {
    final String? mpin = await _secureStorage.read(_mpinKey);
    return mpin != null && mpin.isNotEmpty;
  }

  @override
  Future<bool> createMpin(String pin) async {
    if (pin.length != 4 || int.tryParse(pin) == null) {
      return false;
    }
    final String hashed = await _hashPin(pin);
    await _secureStorage.write(_mpinKey, hashed);
    _failedAttempts = 0;
    _lockoutUntil = null;
    return true;
  }

  @override
  Future<bool> validateMpin(String pin) async {
    if (await isLockedOut()) return false;

    final String? stored = await _secureStorage.read(_mpinKey);
    if (stored == null) return false;

    final String hashedInput = await _hashPin(pin);
    if (stored == hashedInput) {
      _failedAttempts = 0;
      _lockoutUntil = null;
      return true;
    } else {
      _failedAttempts += 1;
      if (_failedAttempts >= maxFailedAttempts) {
        _lockoutUntil = DateTime.now().toUtc().add(lockoutDuration);
      }
      return false;
    }
  }

  @override
  Future<bool> changeMpin({
    required String oldPin,
    required String newPin,
  }) async {
    final bool valid = await validateMpin(oldPin);
    if (!valid) return false;
    return createMpin(newPin);
  }

  @override
  Future<bool> removeMpin(String pin) async {
    final bool valid = await validateMpin(pin);
    if (!valid) return false;
    await _secureStorage.delete(_mpinKey);
    await _secureStorage.delete(_saltKey);
    _failedAttempts = 0;
    _lockoutUntil = null;
    return true;
  }

  @override
  Future<bool> isLockedOut() async {
    if (_lockoutUntil == null) return false;
    if (DateTime.now().toUtc().isAfter(_lockoutUntil!)) {
      _lockoutUntil = null;
      _failedAttempts = 0;
      return false;
    }
    return true;
  }

  @override
  int get remainingLockoutSeconds {
    if (_lockoutUntil == null) return 0;
    final int diff = _lockoutUntil!.difference(DateTime.now().toUtc()).inSeconds;
    return diff > 0 ? diff : 0;
  }
}
