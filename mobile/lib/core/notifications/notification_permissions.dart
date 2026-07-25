enum NotificationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
}

abstract interface class NotificationPermissions {
  Future<NotificationPermissionStatus> checkPermission();

  Future<NotificationPermissionStatus> requestPermission();
}

final class MockNotificationPermissions implements NotificationPermissions {
  MockNotificationPermissions({NotificationPermissionStatus initialStatus = NotificationPermissionStatus.granted})
      : _status = initialStatus;

  NotificationPermissionStatus _status;

  @override
  Future<NotificationPermissionStatus> checkPermission() async => _status;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    if (_status == NotificationPermissionStatus.denied) {
      _status = NotificationPermissionStatus.granted;
    }
    return _status;
  }
}
