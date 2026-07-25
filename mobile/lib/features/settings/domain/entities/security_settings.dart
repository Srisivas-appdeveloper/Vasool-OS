import 'package:equatable/equatable.dart';

class TrustedDevice extends Equatable {
  const TrustedDevice({
    required this.id,
    required this.deviceName,
    required this.lastActive,
    required this.isCurrentDevice,
  });

  final String id;
  final String deviceName;
  final DateTime lastActive;
  final bool isCurrentDevice;

  @override
  List<Object?> get props => <Object?>[
        id,
        deviceName,
        lastActive,
        isCurrentDevice,
      ];
}

class SecuritySettings extends Equatable {
  const SecuritySettings({
    required this.biometricEnabled,
    required this.autoLogoutMinutes,
    required this.pinConfigured,
    required this.trustedDevices,
  });

  static SecuritySettings get defaultSettings => SecuritySettings(
        biometricEnabled: false,
        autoLogoutMinutes: 15,
        pinConfigured: false,
        trustedDevices: <TrustedDevice>[
          TrustedDevice(
            id: 'dev_primary',
            deviceName: 'Primary Mobile Device (Current)',
            lastActive: DateTime.now(),
            isCurrentDevice: true,
          ),
          TrustedDevice(
            id: 'dev_tablet',
            deviceName: 'Collection Field Tablet (Android)',
            lastActive: DateTime.now().subtract(const Duration(days: 2)),
            isCurrentDevice: false,
          ),
        ],
      );

  final bool biometricEnabled;
  final int autoLogoutMinutes;
  final bool pinConfigured;
  final List<TrustedDevice> trustedDevices;

  SecuritySettings copyWith({
    bool? biometricEnabled,
    int? autoLogoutMinutes,
    bool? pinConfigured,
    List<TrustedDevice>? trustedDevices,
  }) {
    return SecuritySettings(
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      autoLogoutMinutes: autoLogoutMinutes ?? this.autoLogoutMinutes,
      pinConfigured: pinConfigured ?? this.pinConfigured,
      trustedDevices: trustedDevices ?? this.trustedDevices,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        biometricEnabled,
        autoLogoutMinutes,
        pinConfigured,
        trustedDevices,
      ];
}
