import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

enum AppPermission { camera, notifications, photos, storage, location }

enum AppPermissionStatus { denied, granted, permanentlyDenied, restricted, limited }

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
    PermissionStatus.granted => AppPermissionStatus.granted,
    // iOS limited photo access — treat as granted so picker still works
    PermissionStatus.limited => AppPermissionStatus.limited,
    PermissionStatus.permanentlyDenied => AppPermissionStatus.permanentlyDenied,
    PermissionStatus.restricted => AppPermissionStatus.restricted,
    PermissionStatus.denied ||
    PermissionStatus.provisional => AppPermissionStatus.denied,
  };

  Permission _toPlatform(AppPermission permission) => switch (permission) {
    AppPermission.camera => Permission.camera,
    AppPermission.notifications => Permission.notification,
    AppPermission.photos => _galleryPermission(),
    AppPermission.storage => Permission.storage,
    AppPermission.location => Permission.locationWhenInUse,
  };

  /// Returns the correct gallery permission per platform and API level.
  ///
  /// - Android 13+ (API 33+): READ_MEDIA_IMAGES
  /// - Android ≤12:           READ_EXTERNAL_STORAGE (mapped via Permission.storage)
  /// - iOS:                   NSPhotoLibraryUsageDescription via Permission.photos
  Permission _galleryPermission() {
    if (Platform.isAndroid) {
      // permission_handler maps Permission.photos to READ_MEDIA_IMAGES on API 33+
      // and to READ_EXTERNAL_STORAGE on older APIs automatically.
      return Permission.photos;
    }
    // iOS
    return Permission.photos;
  }
}
