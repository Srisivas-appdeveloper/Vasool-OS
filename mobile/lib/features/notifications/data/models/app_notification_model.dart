import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

final class AppNotificationModel {
  const AppNotificationModel(this.notification);

  factory AppNotificationModel.fromDomain(AppNotification notification) =>
      AppNotificationModel(notification);

  factory AppNotificationModel.fromJson(Map<String, Object?> json) =>
      AppNotificationModel(AppNotification.fromJson(json));

  final AppNotification notification;

  AppNotification toDomain() => notification;

  Map<String, Object?> toJson() => notification.toJson();
}
