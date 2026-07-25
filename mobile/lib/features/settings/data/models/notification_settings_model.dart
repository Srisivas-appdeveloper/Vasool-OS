import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';

class NotificationSettingsModel extends NotificationSettings {
  const NotificationSettingsModel({
    required super.pushNotificationsEnabled,
    required super.collectionRemindersEnabled,
    required super.paymentAlertsEnabled,
    required super.appUpdatesEnabled,
    required super.marketingNotificationsEnabled,
    super.dailySummaryEnabled = true,
    super.weeklySummaryEnabled = true,
  });

  factory NotificationSettingsModel.fromEntity(NotificationSettings entity) {
    return NotificationSettingsModel(
      pushNotificationsEnabled: entity.pushNotificationsEnabled,
      collectionRemindersEnabled: entity.collectionRemindersEnabled,
      paymentAlertsEnabled: entity.paymentAlertsEnabled,
      appUpdatesEnabled: entity.appUpdatesEnabled,
      marketingNotificationsEnabled: entity.marketingNotificationsEnabled,
      dailySummaryEnabled: entity.dailySummaryEnabled,
      weeklySummaryEnabled: entity.weeklySummaryEnabled,
    );
  }

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsModel(
      pushNotificationsEnabled:
          json['pushNotificationsEnabled'] as bool? ?? true,
      collectionRemindersEnabled:
          json['collectionRemindersEnabled'] as bool? ?? true,
      paymentAlertsEnabled: json['paymentAlertsEnabled'] as bool? ?? true,
      appUpdatesEnabled: json['appUpdatesEnabled'] as bool? ?? true,
      marketingNotificationsEnabled:
          json['marketingNotificationsEnabled'] as bool? ?? false,
      dailySummaryEnabled: json['dailySummaryEnabled'] as bool? ?? true,
      weeklySummaryEnabled: json['weeklySummaryEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'pushNotificationsEnabled': pushNotificationsEnabled,
      'collectionRemindersEnabled': collectionRemindersEnabled,
      'paymentAlertsEnabled': paymentAlertsEnabled,
      'appUpdatesEnabled': appUpdatesEnabled,
      'marketingNotificationsEnabled': marketingNotificationsEnabled,
      'dailySummaryEnabled': dailySummaryEnabled,
      'weeklySummaryEnabled': weeklySummaryEnabled,
    };
  }
}
