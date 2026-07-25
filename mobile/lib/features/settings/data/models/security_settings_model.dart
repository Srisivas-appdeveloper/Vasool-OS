import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';

class TrustedDeviceModel extends TrustedDevice {
  const TrustedDeviceModel({
    required super.id,
    required super.deviceName,
    required super.lastActive,
    required super.isCurrentDevice,
  });

  factory TrustedDeviceModel.fromEntity(TrustedDevice entity) {
    return TrustedDeviceModel(
      id: entity.id,
      deviceName: entity.deviceName,
      lastActive: entity.lastActive,
      isCurrentDevice: entity.isCurrentDevice,
    );
  }

  factory TrustedDeviceModel.fromJson(Map<String, dynamic> json) {
    return TrustedDeviceModel(
      id: json['id'] as String? ?? 'dev_unknown',
      deviceName: json['deviceName'] as String? ?? 'Unknown Device',
      lastActive: json['lastActive'] != null
          ? DateTime.parse(json['lastActive'] as String)
          : DateTime.now(),
      isCurrentDevice: json['isCurrentDevice'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'deviceName': deviceName,
      'lastActive': lastActive.toIso8601String(),
      'isCurrentDevice': isCurrentDevice,
    };
  }
}

class SecuritySettingsModel extends SecuritySettings {
  const SecuritySettingsModel({
    required super.biometricEnabled,
    required super.autoLogoutMinutes,
    required super.pinConfigured,
    required super.trustedDevices,
  });

  factory SecuritySettingsModel.fromEntity(SecuritySettings entity) {
    return SecuritySettingsModel(
      biometricEnabled: entity.biometricEnabled,
      autoLogoutMinutes: entity.autoLogoutMinutes,
      pinConfigured: entity.pinConfigured,
      trustedDevices: entity.trustedDevices,
    );
  }

  factory SecuritySettingsModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic>? rawDevices = json['trustedDevices'] as List<dynamic>?;
    final List<TrustedDevice> devices = rawDevices != null
        ? rawDevices
            .map((dynamic d) => TrustedDeviceModel.fromJson(
                Map<String, dynamic>.from(d as Map<dynamic, dynamic>)))
            .toList()
        : SecuritySettings.defaultSettings.trustedDevices;

    return SecuritySettingsModel(
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
      autoLogoutMinutes: json['autoLogoutMinutes'] as int? ?? 15,
      pinConfigured: json['pinConfigured'] as bool? ?? false,
      trustedDevices: devices,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'biometricEnabled': biometricEnabled,
      'autoLogoutMinutes': autoLogoutMinutes,
      'pinConfigured': pinConfigured,
      'trustedDevices': trustedDevices
          .map((TrustedDevice d) => TrustedDeviceModel.fromEntity(d).toJson())
          .toList(),
    };
  }
}
