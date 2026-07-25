import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:vasool_os/core/notifications/notification_channels.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

final class FlutterLocalNotificationService implements LocalNotificationService {
  FlutterLocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;

  final StreamController<String?> _onNotificationSelectController =
      StreamController<String?>.broadcast();

  Stream<String?> get onNotificationSelect =>
      _onNotificationSelectController.stream;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
    } catch (e) {
      debugPrint('Timezone initialization warning: $e');
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null && response.payload!.isNotEmpty) {
          _onNotificationSelectController.add(response.payload);
        }
      },
    );

    await _createAndroidChannels();
    _isInitialized = true;
  }

  Future<void> _createAndroidChannels() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) return;

    for (final channel in NotificationChannels.all) {
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          channel.id,
          channel.name,
          description: channel.description,
          importance: Importance.values.firstWhere(
            (i) => i.index == channel.importance,
            orElse: () => Importance.high,
          ),
        ),
      );
    }
  }

  @override
  Future<void> showNotification(AppNotification notification) async {
    await initialize();

    final channelInfo = _getChannelInfo(notification.category);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelInfo.id,
      channelInfo.name,
      channelDescription: channelInfo.description,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      ticker: notification.title,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final int id = notification.id.hashCode.abs() % 100000;

    await _plugin.show(
      id,
      notification.title,
      notification.body,
      details,
      payload: notification.deepLinkRoute ?? notification.id,
    );
  }

  @override
  Future<void> scheduleNotification({
    required AppNotification notification,
    required DateTime scheduledDate,
  }) async {
    await initialize();

    final channelInfo = _getChannelInfo(notification.category);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelInfo.id,
      channelInfo.name,
      channelDescription: channelInfo.description,
      importance: Importance.high,
      priority: Priority.high,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final int id = notification.id.hashCode.abs() % 100000;

    try {
      final tz.TZDateTime tzScheduled =
          tz.TZDateTime.from(scheduledDate, tz.local);

      if (tzScheduled.isBefore(tz.TZDateTime.now(tz.local))) {
        // Scheduled date is in the past; show immediately instead
        await showNotification(notification);
        return;
      }

      await _plugin.zonedSchedule(
        id,
        notification.title,
        notification.body,
        tzScheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: notification.deepLinkRoute ?? notification.id,
      );
    } catch (e) {
      debugPrint('Fallback scheduling notification: $e');
      await showNotification(notification);
    }
  }

  @override
  Future<void> cancelNotification(String notificationId) async {
    await initialize();
    final int id = notificationId.hashCode.abs() % 100000;
    await _plugin.cancel(id);
  }

  @override
  Future<void> cancelAllNotifications() async {
    await initialize();
    await _plugin.cancelAll();
  }

  NotificationChannelInfo _getChannelInfo(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.business:
        return NotificationChannels.businessChannel;
      case NotificationCategory.system:
        return NotificationChannels.systemChannel;
      case NotificationCategory.security:
        return NotificationChannels.securityChannel;
    }
  }

  void dispose() {
    unawaited(_onNotificationSelectController.close());
  }
}
