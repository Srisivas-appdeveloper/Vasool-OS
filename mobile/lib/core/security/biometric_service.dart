import 'package:local_auth/local_auth.dart' as local_auth;
import 'package:vasool_os/core/storage/secure_storage_service.dart';

enum BiometricType {
  fingerprint,
  face,
  iris,
}

abstract interface class BiometricService {
  Future<bool> isBiometricsAvailable();

  Future<List<BiometricType>> getAvailableBiometrics();

  Future<bool> isBiometricsEnabled();

  Future<void> setBiometricsEnabled(bool enabled);

  Future<bool> authenticateWithBiometrics({required String reason});
}

/// Backed by the platform biometric APIs (fingerprint/Face ID) through
/// `local_auth`. `isBiometricsEnabled`/`setBiometricsEnabled` only track the
/// user's in-app preference; `authenticateWithBiometrics` always shows the
/// real OS prompt when hardware is available and the preference is on.
final class DefaultBiometricService implements BiometricService {
  DefaultBiometricService({
    required this.secureStorage,
    local_auth.LocalAuthentication? localAuth,
  }) : _localAuth = localAuth ?? local_auth.LocalAuthentication();

  final SecureStorageService secureStorage;
  final local_auth.LocalAuthentication _localAuth;

  static const String _biometricPrefKey = 'vasool_os_biometric_enabled';

  @override
  Future<bool> isBiometricsAvailable() async {
    try {
      final bool canCheck = await _localAuth.canCheckBiometrics;
      final bool isSupported = await _localAuth.isDeviceSupported();
      return canCheck && isSupported;
    } on Exception {
      return false;
    }
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      final List<local_auth.BiometricType> available =
          await _localAuth.getAvailableBiometrics();
      return available
          .map(_mapType)
          .whereType<BiometricType>()
          .toList(growable: false);
    } on Exception {
      return const <BiometricType>[];
    }
  }

  @override
  Future<bool> isBiometricsEnabled() async {
    final String? val = await secureStorage.read(_biometricPrefKey);
    return val == 'true';
  }

  @override
  Future<void> setBiometricsEnabled(bool enabled) async {
    await secureStorage.write(_biometricPrefKey, enabled ? 'true' : 'false');
  }

  @override
  Future<bool> authenticateWithBiometrics({required String reason}) async {
    final bool available = await isBiometricsAvailable();
    if (!available) return false;

    final bool enabled = await isBiometricsEnabled();
    if (!enabled) return false;

    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: const local_auth.AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on Exception {
      return false;
    }
  }

  BiometricType? _mapType(local_auth.BiometricType type) => switch (type) {
    local_auth.BiometricType.face => BiometricType.face,
    local_auth.BiometricType.fingerprint => BiometricType.fingerprint,
    local_auth.BiometricType.iris => BiometricType.iris,
    local_auth.BiometricType.strong ||
    local_auth.BiometricType.weak => null,
  };
}

final class MockBiometricService implements BiometricService {
  MockBiometricService({
    this.isAvailable = true,
    this.shouldAuthenticateSuccessfully = true,
    List<BiometricType>? availableBiometrics,
    this.secureStorage,
  }) : _availableBiometrics = availableBiometrics ??
            const <BiometricType>[
              BiometricType.fingerprint,
              BiometricType.face,
            ];

  final bool isAvailable;
  final bool shouldAuthenticateSuccessfully;
  final List<BiometricType> _availableBiometrics;
  final SecureStorageService? secureStorage;

  static const String _biometricPrefKey = 'vasool_os_biometric_enabled';
  bool _mockEnabled = true;

  @override
  Future<bool> isBiometricsAvailable() async => isAvailable;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async =>
      isAvailable ? _availableBiometrics : const <BiometricType>[];

  @override
  Future<bool> isBiometricsEnabled() async {
    if (secureStorage != null) {
      final String? val = await secureStorage!.read(_biometricPrefKey);
      return val == 'true';
    }
    return _mockEnabled;
  }

  @override
  Future<void> setBiometricsEnabled(bool enabled) async {
    if (secureStorage != null) {
      await secureStorage!.write(_biometricPrefKey, enabled ? 'true' : 'false');
    }
    _mockEnabled = enabled;
  }

  @override
  Future<bool> authenticateWithBiometrics({required String reason}) async {
    if (!isAvailable) return false;
    final bool enabled = await isBiometricsEnabled();
    if (!enabled) return false;
    return shouldAuthenticateSuccessfully;
  }
}
