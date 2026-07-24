import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

final class DeviceIdentity extends Equatable {
  const DeviceIdentity({
    required this.installationId,
    required this.platform,
    required this.model,
    required this.operatingSystemVersion,
  });

  final String installationId;
  final String platform;
  final String model;
  final String operatingSystemVersion;

  @override
  List<Object?> get props => <Object?>[
    installationId,
    platform,
    model,
    operatingSystemVersion,
  ];
}

abstract interface class DeviceIdentificationService {
  Future<DeviceIdentity> identify();
}

final class PrivacyPreservingDeviceIdentificationService
    implements DeviceIdentificationService {
  PrivacyPreservingDeviceIdentificationService(
    this._secureStorage, {
    DeviceInfoPlugin? plugin,
  }) : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;
  final SecureStorageService _secureStorage;

  @override
  Future<DeviceIdentity> identify() async {
    final String installationId = await _getOrCreateInstallationId();
    if (Platform.isAndroid) {
      final AndroidDeviceInfo info = await _plugin.androidInfo;
      return DeviceIdentity(
        installationId: installationId,
        platform: 'android',
        model: info.model,
        operatingSystemVersion: info.version.release,
      );
    }
    if (Platform.isIOS) {
      final IosDeviceInfo info = await _plugin.iosInfo;
      return DeviceIdentity(
        installationId: installationId,
        platform: 'ios',
        model: info.utsname.machine,
        operatingSystemVersion: info.systemVersion,
      );
    }
    throw UnsupportedError('Vasool OS supports Android and iOS devices.');
  }

  Future<String> _getOrCreateInstallationId() async {
    final String? existing = await _secureStorage.read(
      AppConstants.installationIdKeyName,
    );
    if (existing != null) {
      return existing;
    }

    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(24, (_) => random.nextInt(256));
    final String id = base64UrlEncode(bytes).replaceAll('=', '');
    await _secureStorage.write(AppConstants.installationIdKeyName, id);
    return id;
  }
}
