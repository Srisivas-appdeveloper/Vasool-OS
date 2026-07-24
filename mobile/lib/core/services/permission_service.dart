import 'package:permission_handler/permission_handler.dart';

enum AppPermission { camera, notifications, photos, storage }

enum AppPermissionStatus { denied, granted, permanentlyDenied, restricted }

abstract interface class PermissionService {
  Future<AppPermissionStatus> check(AppPermission permission);

  Future<AppPermissionStatus> request(AppPermission permission);

  Future<bool> openSettings();
}

final class PlatformPermissionService implements PermissionService {
  @override
  Future<AppPermissionStatus> check(AppPermission permission) async =>
      _map(await _toPlatform(permission).status);

  @override
  Future<bool> openSettings() => openAppSettings();

  @override
  Future<AppPermissionStatus> request(AppPermission permission) async =>
      _map(await _toPlatform(permission).request());

  AppPermissionStatus _map(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited => AppPermissionStatus.granted,
    PermissionStatus.permanentlyDenied => AppPermissionStatus.permanentlyDenied,
    PermissionStatus.restricted => AppPermissionStatus.restricted,
    PermissionStatus.denied ||
    PermissionStatus.provisional => AppPermissionStatus.denied,
  };

  Permission _toPlatform(AppPermission permission) => switch (permission) {
    AppPermission.camera => Permission.camera,
    AppPermission.notifications => Permission.notification,
    AppPermission.photos => Permission.photos,
    AppPermission.storage => Permission.storage,
  };
}
