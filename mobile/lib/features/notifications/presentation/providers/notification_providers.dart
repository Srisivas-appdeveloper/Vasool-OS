import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/background/background_task_service.dart';
import 'package:vasool_os/core/notifications/firebase_push_notification_service.dart';
import 'package:vasool_os/core/notifications/flutter_local_notification_service.dart';
import 'package:vasool_os/core/notifications/notification_handler.dart';
import 'package:vasool_os/core/notifications/notification_manager.dart';
import 'package:vasool_os/core/notifications/notification_permissions.dart';
import 'package:vasool_os/core/notifications/notification_repository.dart';
import 'package:vasool_os/core/notifications/notification_scheduler.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';
import 'package:vasool_os/core/notifications/platform_notification_permissions.dart';
import 'package:vasool_os/core/providers/app_providers.dart';

final Provider<NotificationPermissions> notificationPermissionsProvider =
    Provider<NotificationPermissions>((Ref ref) {
  return const PlatformNotificationPermissions();
});

final Provider<LocalNotificationService> localNotificationServiceProvider =
    Provider<LocalNotificationService>((Ref ref) {
  return FlutterLocalNotificationService();
});

final Provider<PushNotificationService> pushNotificationServiceProvider =
    Provider<PushNotificationService>((Ref ref) {
  return FirebasePushNotificationService();
});

final Provider<NotificationRepository> notificationRepositoryProvider =
    Provider<NotificationRepository>((Ref ref) {
  final Box<Object?> box = Hive.box<Object?>('notifications');
  return HiveNotificationRepository(box);
});

final Provider<NotificationScheduler> notificationSchedulerProvider =
    Provider<NotificationScheduler>((Ref ref) {
  return DefaultNotificationScheduler(
    localService: ref.watch(localNotificationServiceProvider),
  );
});

final Provider<NotificationManager> notificationManagerProvider =
    Provider<NotificationManager>((Ref ref) {
  return DefaultNotificationManager(
    permissions: ref.watch(notificationPermissionsProvider),
    localService: ref.watch(localNotificationServiceProvider),
    pushService: ref.watch(pushNotificationServiceProvider),
    scheduler: ref.watch(notificationSchedulerProvider),
    repository: ref.watch(notificationRepositoryProvider),
  );
});

final Provider<NotificationHandler> notificationHandlerProvider =
    Provider<NotificationHandler>((Ref ref) {
  return const DefaultNotificationHandler();
});

final Provider<BackgroundTaskService> backgroundTaskServiceProvider =
    Provider<BackgroundTaskService>((Ref ref) {
  return DefaultBackgroundTaskService(logger: ref.watch(appLoggerProvider));
});

final StreamProvider<int> unreadNotificationCountProvider = StreamProvider<int>(
  (Ref ref) => ref.watch(notificationRepositoryProvider).watchUnreadCount(),
);
