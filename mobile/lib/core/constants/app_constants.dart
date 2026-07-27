import 'package:flutter/material.dart';

abstract final class AppConstants {
  static const String appName = 'Vasool OS';
  static const String preferencesBox = 'app_preferences';
  static const String syncQueueBox = 'sync_queue';
  static const String customersBox = 'customers';
  static const String collectionsBox = 'collections';
  static const String routeOrderBox = 'route_order';
  static const String usersBox = 'users';
  static const String auditLogsBox = 'audit_logs';
  static const String encryptionKeyName = 'hive_encryption_key';
  static const String sessionKeyName = 'secure_session';
  static const String authenticatedUserKeyName = 'authenticated_user';
  static const String installationIdKeyName = 'installation_id';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 840;
  static const double maxContentWidth = 1280;

  static const EdgeInsets pagePadding = EdgeInsets.all(16);
}
