import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

abstract interface class NotificationHandler {
  String resolveDeepLinkRoute(AppNotification notification);
}

final class DefaultNotificationHandler implements NotificationHandler {
  const DefaultNotificationHandler();

  @override
  String resolveDeepLinkRoute(AppNotification notification) {
    if (notification.deepLinkRoute != null &&
        notification.deepLinkRoute!.isNotEmpty) {
      return notification.deepLinkRoute!;
    }

    final Map<String, Object?> payload = notification.payload;
    if (payload.containsKey('customerId')) {
      final String id = payload['customerId'].toString();
      return AppRoutes.customerDetails(id);
    }
    if (payload.containsKey('collectionId')) {
      final String id = payload['collectionId'].toString();
      return AppRoutes.collectionDetails(id);
    }
    if (payload.containsKey('reportType')) {
      return AppRoutes.reports;
    }

    return AppRoutes.dashboard;
  }
}
