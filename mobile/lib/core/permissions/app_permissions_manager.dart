enum AppPermission {
  camera,
  storage,
  notifications,
  biometrics,
}

enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  limited,
}

abstract interface class AppPermissionsManager {
  Future<AppPermissionStatus> checkPermission(AppPermission permission);

  Future<AppPermissionStatus> requestPermission(AppPermission permission);

  String getRationale(AppPermission permission);
}

final class MockAppPermissionsManager implements AppPermissionsManager {
  MockAppPermissionsManager({
    Map<AppPermission, AppPermissionStatus>? initialStatuses,
  }) : _statuses = initialStatuses ??
            <AppPermission, AppPermissionStatus>{
              AppPermission.camera: AppPermissionStatus.granted,
              AppPermission.storage: AppPermissionStatus.granted,
              AppPermission.notifications: AppPermissionStatus.granted,
              AppPermission.biometrics: AppPermissionStatus.granted,
            };

  final Map<AppPermission, AppPermissionStatus> _statuses;

  @override
  Future<AppPermissionStatus> checkPermission(AppPermission permission) async {
    return _statuses[permission] ?? AppPermissionStatus.denied;
  }

  @override
  Future<AppPermissionStatus> requestPermission(AppPermission permission) async {
    final current = _statuses[permission] ?? AppPermissionStatus.denied;
    if (current == AppPermissionStatus.denied) {
      _statuses[permission] = AppPermissionStatus.granted;
    }
    return _statuses[permission]!;
  }

  @override
  String getRationale(AppPermission permission) => switch (permission) {
        AppPermission.camera =>
          'Camera permission is required to capture customer documents and receipts.',
        AppPermission.storage =>
          'Storage permission is required to save local reports and backups.',
        AppPermission.notifications =>
          'Notification permission is required to deliver collection reminders.',
        AppPermission.biometrics =>
          'Biometric permission is required for secure app unlock.',
      };
}
