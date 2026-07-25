import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

void main() {
  group('MockLocalNotificationService & MockPushNotificationService', () {
    late MockLocalNotificationService localService;
    late MockPushNotificationService pushService;

    setUp(() {
      localService = MockLocalNotificationService();
      pushService = MockPushNotificationService();
    });

    tearDown(() {
      pushService.dispose();
    });

    test('shows and schedules local notifications correctly', () async {
      final notification = AppNotification(
        id: 'n1',
        title: 'Collection Due',
        body: 'Payment due for Customer A',
        category: NotificationCategory.business,
        timestamp: DateTime.now().toUtc(),
      );

      await localService.showNotification(notification);
      expect(localService.displayedNotifications.length, equals(1));
      expect(localService.displayedNotifications.first.id, equals('n1'));

      final scheduledDate = DateTime.now().toUtc().add(const Duration(hours: 2));
      await localService.scheduleNotification(
        notification: notification,
        scheduledDate: scheduledDate,
      );
      expect(localService.scheduledNotifications.length, equals(1));

      await localService.cancelNotification('n1');
      expect(localService.scheduledNotifications, isEmpty);
    });

    test('provides FCM device token and streams incoming push notifications', () async {
      final token = await pushService.getDeviceToken();
      expect(token, isNotNull);
      expect(token, contains('mock_fcm_token'));

      final notification = AppNotification(
        id: 'push_1',
        title: 'Payment Alert',
        body: 'Payment received: ₹500',
        category: NotificationCategory.business,
        timestamp: DateTime.now().toUtc(),
      );

      late AppNotification received;
      pushService.onMessageReceived.listen((n) => received = n);

      pushService.simulateIncomingPush(notification);
      await Future<void>.delayed(Duration.zero);

      expect(received.id, equals('push_1'));
      expect(received.title, equals('Payment Alert'));
    });
  });
}
