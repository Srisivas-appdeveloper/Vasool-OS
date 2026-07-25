import 'package:equatable/equatable.dart';

class NotificationSettings extends Equatable {
  const NotificationSettings({
    required this.pushNotificationsEnabled,
    required this.collectionRemindersEnabled,
    required this.paymentAlertsEnabled,
    required this.appUpdatesEnabled,
    required this.marketingNotificationsEnabled,
    this.dailySummaryEnabled = true,
    this.weeklySummaryEnabled = true,
  });

  static const NotificationSettings defaultSettings = NotificationSettings(
    pushNotificationsEnabled: true,
    collectionRemindersEnabled: true,
    paymentAlertsEnabled: true,
    appUpdatesEnabled: true,
    marketingNotificationsEnabled: false,
  );

  final bool pushNotificationsEnabled;
  final bool collectionRemindersEnabled;
  final bool paymentAlertsEnabled;
  final bool appUpdatesEnabled;
  final bool marketingNotificationsEnabled;
  final bool dailySummaryEnabled;
  final bool weeklySummaryEnabled;

  NotificationSettings copyWith({
    bool? pushNotificationsEnabled,
    bool? collectionRemindersEnabled,
    bool? paymentAlertsEnabled,
    bool? appUpdatesEnabled,
    bool? marketingNotificationsEnabled,
    bool? dailySummaryEnabled,
    bool? weeklySummaryEnabled,
  }) {
    return NotificationSettings(
      pushNotificationsEnabled:
          pushNotificationsEnabled ?? this.pushNotificationsEnabled,
      collectionRemindersEnabled:
          collectionRemindersEnabled ?? this.collectionRemindersEnabled,
      paymentAlertsEnabled: paymentAlertsEnabled ?? this.paymentAlertsEnabled,
      appUpdatesEnabled: appUpdatesEnabled ?? this.appUpdatesEnabled,
      marketingNotificationsEnabled:
          marketingNotificationsEnabled ?? this.marketingNotificationsEnabled,
      dailySummaryEnabled: dailySummaryEnabled ?? this.dailySummaryEnabled,
      weeklySummaryEnabled: weeklySummaryEnabled ?? this.weeklySummaryEnabled,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        pushNotificationsEnabled,
        collectionRemindersEnabled,
        paymentAlertsEnabled,
        appUpdatesEnabled,
        marketingNotificationsEnabled,
        dailySummaryEnabled,
        weeklySummaryEnabled,
      ];
}
