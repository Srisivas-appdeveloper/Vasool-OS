import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/notifications/notification_handler.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

void main() {
  group('DefaultNotificationHandler Deep Link Resolution', () {
    const handler = DefaultNotificationHandler();

    test('returns explicit deepLinkRoute when provided', () {
      final notification = AppNotification(
        id: '1',
        title: 'Title',
        body: 'Body',
        category: NotificationCategory.business,
        timestamp: DateTime.now().toUtc(),
        deepLinkRoute: '/reports/outstanding',
      );

      final route = handler.resolveDeepLinkRoute(notification);
      expect(route, equals('/reports/outstanding'));
    });

    test('resolves customerDetails route from payload customerId', () {
      final notification = AppNotification(
        id: '2',
        title: 'Customer Added',
        body: 'New Customer',
        category: NotificationCategory.business,
        timestamp: DateTime.now().toUtc(),
        payload: const <String, Object?>{'customerId': 'cust_999'},
      );

      final route = handler.resolveDeepLinkRoute(notification);
      expect(route, equals('/customers/cust_999'));
    });

    test('resolves collectionDetails route from payload collectionId', () {
      final notification = AppNotification(
        id: '3',
        title: 'Collection Due',
        body: 'Due',
        category: NotificationCategory.business,
        timestamp: DateTime.now().toUtc(),
        payload: const <String, Object?>{'collectionId': 'col_888'},
      );

      final route = handler.resolveDeepLinkRoute(notification);
      expect(route, equals('/collections/col_888'));
    });

    test('defaults to dashboard route when payload is empty', () {
      final notification = AppNotification(
        id: '4',
        title: 'System Alert',
        body: 'Update Available',
        category: NotificationCategory.system,
        timestamp: DateTime.now().toUtc(),
      );

      final route = handler.resolveDeepLinkRoute(notification);
      expect(route, equals('/dashboard'));
    });
  });
}
