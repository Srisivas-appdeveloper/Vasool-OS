import 'dart:async';
import 'dart:convert';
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

  int _failedAttempts = 0;
  DateTime? _lockoutUntil;

  static const int maxFailedAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);

  static String _hashPin(String pin) {
    final bytes = utf8.encode('vasool_os_salted_secret_$pin');
    return base64Url.encode(bytes);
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
    final String hashed = _hashPin(pin);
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

    final String hashedInput = _hashPin(pin);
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
