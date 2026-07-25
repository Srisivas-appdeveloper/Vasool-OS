import 'dart:async';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

abstract interface class LocalNotificationService {
  Future<void> showNotification(AppNotification notification);

  Future<void> scheduleNotification({
    required AppNotification notification,
    required DateTime scheduledDate,
  });

  Future<void> cancelNotification(String notificationId);

  Future<void> cancelAllNotifications();
}

abstract interface class PushNotificationService {
  Future<String?> getDeviceToken();

  Stream<String> get onTokenRefresh;

  Stream<AppNotification> get onMessageReceived;

  Stream<AppNotification> get onNotificationOpened;
}

final class MockLocalNotificationService implements LocalNotificationService {
  final List<AppNotification> displayedNotifications = <AppNotification>[];
  final Map<String, (AppNotification, DateTime)> scheduledNotifications =
      <String, (AppNotification, DateTime)>{};

  @override
  Future<void> showNotification(AppNotification notification) async {
    displayedNotifications.add(notification);
  }

  @override
  Future<void> scheduleNotification({
    required AppNotification notification,
    required DateTime scheduledDate,
  }) async {
    scheduledNotifications[notification.id] = (notification, scheduledDate);
  }

  @override
  Future<void> cancelNotification(String notificationId) async {
    scheduledNotifications.remove(notificationId);
  }

  @override
  Future<void> cancelAllNotifications() async {
    scheduledNotifications.clear();
    displayedNotifications.clear();
  }
}

final class MockPushNotificationService implements PushNotificationService {
  MockPushNotificationService({String? token})
      : _token = token ?? 'mock_fcm_token_vasool_os_2026';

  final String _token;
  final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();
  final StreamController<AppNotification> _messageController =
      StreamController<AppNotification>.broadcast();
  final StreamController<AppNotification> _openedController =
      StreamController<AppNotification>.broadcast();

  @override
  Future<String?> getDeviceToken() async => _token;

  @override
  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  @override
  Stream<AppNotification> get onMessageReceived => _messageController.stream;

  @override
  Stream<AppNotification> get onNotificationOpened => _openedController.stream;

  void simulateIncomingPush(AppNotification notification) {
    _messageController.add(notification);
  }

  void simulateNotificationTap(AppNotification notification) {
    _openedController.add(notification);
  }

  void dispose() {
    unawaited(_tokenRefreshController.close());
    unawaited(_messageController.close());
    unawaited(_openedController.close());
  }
}
