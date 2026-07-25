import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

final class FirebasePushNotificationService implements PushNotificationService {
  FirebasePushNotificationService({
    FirebaseMessaging? messaging,
  }) : _messaging = messaging;

  FirebaseMessaging? _messaging;
  bool _isInitialized = false;

  final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();
  final StreamController<AppNotification> _messageReceivedController =
      StreamController<AppNotification>.broadcast();
  final StreamController<AppNotification> _notificationOpenedController =
      StreamController<AppNotification>.broadcast();

  @override
  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  @override
  Stream<AppNotification> get onMessageReceived =>
      _messageReceivedController.stream;

  @override
  Stream<AppNotification> get onNotificationOpened =>
      _notificationOpenedController.stream;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      if (Firebase.apps.isEmpty) {
        debugPrint('Firebase not initialized yet. Skipping PushNotificationService init.');
        _isInitialized = true;
        return;
      }

      _messaging ??= FirebaseMessaging.instance;

      // Listen for token refresh
      _messaging?.onTokenRefresh.listen((String token) {
        _tokenRefreshController.add(token);
      });

      // Foreground message listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = _mapRemoteMessageToDomain(message);
        _messageReceivedController.add(notification);
      });

      // Background message tap listener
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final notification = _mapRemoteMessageToDomain(message);
        _notificationOpenedController.add(notification);
      });

      // Check initial message if app opened from terminated state
      final RemoteMessage? initial = await _messaging?.getInitialMessage();
      if (initial != null) {
        final notification = _mapRemoteMessageToDomain(initial);
        _notificationOpenedController.add(notification);
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('FirebasePushNotificationService init error (graceful fallback): $e');
      _isInitialized = true;
    }
  }

  @override
  Future<String?> getDeviceToken() async {
    await initialize();
    try {
      if (Firebase.apps.isNotEmpty && _messaging != null) {
        return await _messaging!.getToken();
      }
    } catch (e) {
      debugPrint('Error getting FCM device token: $e');
    }
    return 'fallback_device_token_${DateTime.now().millisecondsSinceEpoch}';
  }

  AppNotification _mapRemoteMessageToDomain(RemoteMessage message) {
    final String id = message.messageId ??
        'push_${DateTime.now().millisecondsSinceEpoch}';
    final String title = message.notification?.title ??
        message.data['title']?.toString() ??
        'Vasool OS Notification';
    final String body = message.notification?.body ??
        message.data['body']?.toString() ??
        '';

    final String? categoryStr = message.data['category']?.toString();
    final NotificationCategory category = switch (categoryStr) {
      'system' => NotificationCategory.system,
      'security' => NotificationCategory.security,
      _ => NotificationCategory.business,
    };

    final String? route = message.data['deepLinkRoute']?.toString() ??
        message.data['route']?.toString();

    return AppNotification(
      id: id,
      title: title,
      body: body,
      category: category,
      timestamp: message.sentTime ?? DateTime.now().toUtc(),
      isRead: false,
      deepLinkRoute: route,
      payload: Map<String, Object?>.from(message.data),
    );
  }

  void dispose() {
    unawaited(_tokenRefreshController.close());
    unawaited(_messageReceivedController.close());
    unawaited(_notificationOpenedController.close());
  }
}
