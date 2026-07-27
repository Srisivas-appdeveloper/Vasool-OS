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

  Future<bool> isBiometricsEnabled(String userId);

  Future<void> setBiometricsEnabled(String userId, bool enabled);

  Future<bool> authenticateWithBiometrics({
    required String userId,
    required String reason,
  });
}

/// Backed by the platform biometric APIs (fingerprint/Face ID) through
/// `local_auth`. The enabled/disabled *preference* is tracked per user (so
/// one person opting in doesn't silently unlock the app for whoever logs in
/// next on a shared device) — `authenticateWithBiometrics` always shows the
/// real OS prompt when hardware is available and that user's preference is
/// on.
final class DefaultBiometricService implements BiometricService {
  DefaultBiometricService({
    required this.secureStorage,
    local_auth.LocalAuthentication? localAuth,
  }) : _localAuth = localAuth ?? local_auth.LocalAuthentication();

  final SecureStorageService secureStorage;
  final local_auth.LocalAuthentication _localAuth;

  String _biometricPrefKey(String userId) =>
      'vasool_os_user_${userId}_biometric_enabled';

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
  Future<bool> isBiometricsEnabled(String userId) async {
    final String? val = await secureStorage.read(_biometricPrefKey(userId));
    return val == 'true';
  }

  @override
  Future<void> setBiometricsEnabled(String userId, bool enabled) async {
    await secureStorage.write(
      _biometricPrefKey(userId),
      enabled ? 'true' : 'false',
    );
  }

  @override
  Future<bool> authenticateWithBiometrics({
    required String userId,
    required String reason,
  }) async {
    final bool available = await isBiometricsAvailable();
    if (!available) return false;

    final bool enabled = await isBiometricsEnabled(userId);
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

  final Map<String, bool> _mockEnabled = <String, bool>{};

  String _biometricPrefKey(String userId) =>
      'vasool_os_user_${userId}_biometric_enabled';

  @override
  Future<bool> isBiometricsAvailable() async => isAvailable;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async =>
      isAvailable ? _availableBiometrics : const <BiometricType>[];

  @override
  Future<bool> isBiometricsEnabled(String userId) async {
    if (secureStorage != null) {
      final String? val = await secureStorage!.read(_biometricPrefKey(userId));
      return val == 'true';
    }
    return _mockEnabled[userId] ?? true;
  }

  @override
  Future<void> setBiometricsEnabled(String userId, bool enabled) async {
    if (secureStorage != null) {
      await secureStorage!.write(
        _biometricPrefKey(userId),
        enabled ? 'true' : 'false',
      );
    }
    _mockEnabled[userId] = enabled;
  }

  @override
  Future<bool> authenticateWithBiometrics({
    required String userId,
    required String reason,
  }) async {
    if (!isAvailable) return false;
    final bool enabled = await isBiometricsEnabled(userId);
    if (!enabled) return false;
    return shouldAuthenticateSuccessfully;
  }
}
