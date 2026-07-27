import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

abstract interface class MpinService {
  Future<bool> isMpinSet(String userId);

  Future<bool> createMpin(String userId, String pin);

  Future<bool> validateMpin(String userId, String pin);

  Future<bool> changeMpin({
    required String userId,
    required String oldPin,
    required String newPin,
  });

  Future<bool> removeMpin(String userId, String pin);

  Future<bool> isLockedOut(String userId);

  int remainingLockoutSeconds(String userId);

  int failedAttempts(String userId);
}

final class _LockoutState {
  int failedAttempts = 0;
  DateTime? lockoutUntil;
}

/// Each user gets their own MPIN, hashed and salted independently — one
/// person enabling/using a PIN never affects another user of the same
/// device. Per-user secure-storage keys (`vasool_os_user_{id}_mpin_*`) and
/// per-user in-memory lockout tracking.
final class DefaultMpinService implements MpinService {
  DefaultMpinService(this._secureStorage);

  final SecureStorageService _secureStorage;

  final Map<String, _LockoutState> _lockouts = <String, _LockoutState>{};

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  String _mpinKey(String userId) => 'vasool_os_user_${userId}_mpin_hash';

  String _saltKey(String userId) => 'vasool_os_user_${userId}_mpin_salt';

  _LockoutState _lockoutFor(String userId) =>
      _lockouts.putIfAbsent(userId, _LockoutState.new);

  /// One-way SHA-256 hash salted with a random, per-user value generated on
  /// first use and kept in secure storage — the raw PIN is never
  /// recoverable from what's persisted.
  Future<String> _hashPin(String userId, String pin) async {
    final String salt = await _getOrCreateSalt(userId);
    final List<int> bytes = utf8.encode('$salt:$pin');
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
  int failedAttempts(String userId) => _lockoutFor(userId).failedAttempts;

  @override
  Future<bool> isMpinSet(String userId) async {
    final String? mpin = await _secureStorage.read(_mpinKey(userId));
    return mpin != null && mpin.isNotEmpty;
  }

  @override
  Future<bool> createMpin(String userId, String pin) async {
    if (pin.length != 4 || int.tryParse(pin) == null) {
      return false;
    }
    final String hashed = await _hashPin(userId, pin);
    await _secureStorage.write(_mpinKey(userId), hashed);
    final _LockoutState lockout = _lockoutFor(userId);
    lockout.failedAttempts = 0;
    lockout.lockoutUntil = null;
    return true;
  }

  @override
  Future<bool> validateMpin(String userId, String pin) async {
    if (await isLockedOut(userId)) return false;

    final String? stored = await _secureStorage.read(_mpinKey(userId));
    if (stored == null) return false;

    final String hashedInput = await _hashPin(userId, pin);
    final _LockoutState lockout = _lockoutFor(userId);
    if (stored == hashedInput) {
      lockout.failedAttempts = 0;
      lockout.lockoutUntil = null;
      return true;
    } else {
      lockout.failedAttempts += 1;
      if (lockout.failedAttempts >= maxFailedAttempts) {
        lockout.lockoutUntil = DateTime.now().toUtc().add(lockoutDuration);
      }
      return false;
    }
  }

  @override
  Future<bool> changeMpin({
    required String userId,
    required String oldPin,
    required String newPin,
  }) async {
    final bool valid = await validateMpin(userId, oldPin);
    if (!valid) return false;
    return createMpin(userId, newPin);
  }

  @override
  Future<bool> removeMpin(String userId, String pin) async {
    final bool valid = await validateMpin(userId, pin);
    if (!valid) return false;
    await _secureStorage.delete(_mpinKey(userId));
    await _secureStorage.delete(_saltKey(userId));
    final _LockoutState lockout = _lockoutFor(userId);
    lockout.failedAttempts = 0;
    lockout.lockoutUntil = null;
    return true;
  }

  @override
  Future<bool> isLockedOut(String userId) async {
    final _LockoutState lockout = _lockoutFor(userId);
    if (lockout.lockoutUntil == null) return false;
    if (DateTime.now().toUtc().isAfter(lockout.lockoutUntil!)) {
      lockout.lockoutUntil = null;
      lockout.failedAttempts = 0;
      return false;
    }
    return true;
  }

  @override
  int remainingLockoutSeconds(String userId) {
    final _LockoutState lockout = _lockoutFor(userId);
    if (lockout.lockoutUntil == null) return 0;
    final int diff =
        lockout.lockoutUntil!.difference(DateTime.now().toUtc()).inSeconds;
    return diff > 0 ? diff : 0;
  }
}
