import 'package:permission_handler/permission_handler.dart';
import 'package:vasool_os/core/notifications/notification_permissions.dart';

final class PlatformNotificationPermissions implements NotificationPermissions {
  const PlatformNotificationPermissions();

  @override
  Future<NotificationPermissionStatus> checkPermission() async {
    final status = await Permission.notification.status;
    return _map(status);
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    final status = await Permission.notification.request();
    return _map(status);
  }

  NotificationPermissionStatus _map(PermissionStatus status) => switch (status) {
        PermissionStatus.granted ||
        PermissionStatus.limited ||
        PermissionStatus.provisional =>
          NotificationPermissionStatus.granted,
        PermissionStatus.permanentlyDenied =>
          NotificationPermissionStatus.permanentlyDenied,
        PermissionStatus.denied ||
        PermissionStatus.restricted =>
          NotificationPermissionStatus.denied,
      };
}
