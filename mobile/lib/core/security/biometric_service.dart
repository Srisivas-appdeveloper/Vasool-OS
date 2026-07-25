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

final class DefaultBiometricService implements BiometricService {
  DefaultBiometricService({
    required this.secureStorage,
    this.isHardwareAvailable = true,
    this.supportedTypes = const <BiometricType>[
      BiometricType.fingerprint,
      BiometricType.face,
    ],
  });

  final SecureStorageService secureStorage;
  final bool isHardwareAvailable;
  final List<BiometricType> supportedTypes;

  static const String _biometricPrefKey = 'vasool_os_biometric_enabled';

  @override
  Future<bool> isBiometricsAvailable() async => isHardwareAvailable;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async =>
      isHardwareAvailable ? supportedTypes : const <BiometricType>[];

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

    return true;
  }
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
