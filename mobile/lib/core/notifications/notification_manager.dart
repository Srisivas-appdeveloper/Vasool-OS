import 'dart:async';
import 'package:vasool_os/core/notifications/notification_permissions.dart';
import 'package:vasool_os/core/notifications/notification_repository.dart';
import 'package:vasool_os/core/notifications/notification_scheduler.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';

abstract interface class NotificationManager {
  Future<void> initialize();

  Future<String?> getFcmToken();

  Future<NotificationPermissionStatus> requestPermissions();

  NotificationScheduler get scheduler;

  NotificationRepository get repository;
}

final class DefaultNotificationManager implements NotificationManager {
  DefaultNotificationManager({
    required this.permissions,
    required this.localService,
    required this.pushService,
    required this.scheduler,
    required this.repository,
  });

  @override
  final NotificationScheduler scheduler;
  @override
  final NotificationRepository repository;
  final LocalNotificationService localService;
  final NotificationPermissions permissions;
  final PushNotificationService pushService;

  StreamSubscription? _pushMessageSub;

  @override
  Future<void> initialize() async {
    final status = await permissions.checkPermission();
    if (status == NotificationPermissionStatus.granted) {
      _pushMessageSub = pushService.onMessageReceived.listen((notification) async {
        await localService.showNotification(notification);
        await repository.saveNotification(notification);
      });
    }
  }

  @override
  Future<String?> getFcmToken() => pushService.getDeviceToken();

  @override
  Future<NotificationPermissionStatus> requestPermissions() =>
      permissions.requestPermission();

  void dispose() {
    unawaited(_pushMessageSub?.cancel());
  }
}
