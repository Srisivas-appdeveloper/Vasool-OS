class NotificationChannelInfo {
  const NotificationChannelInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.importance,
  });

  final String id;
  final String name;
  final String description;
  final int importance;
}

abstract final class NotificationChannels {
  static const NotificationChannelInfo businessChannel = NotificationChannelInfo(
    id: 'vasool_business_channel',
    name: 'Business Notifications',
    description: 'Alerts for payments, new customers, and collections.',
    importance: 4, // High
  );

  static const NotificationChannelInfo remindersChannel = NotificationChannelInfo(
    id: 'vasool_reminders_channel',
    name: 'Collection Reminders',
    description: 'Scheduled reminders for daily/weekly collections.',
    importance: 3, // Default
  );

  static const NotificationChannelInfo systemChannel = NotificationChannelInfo(
    id: 'vasool_system_channel',
    name: 'System Notifications',
    description: 'App updates, backup completion, and sync status.',
    importance: 2, // Low
  );

  static const NotificationChannelInfo securityChannel = NotificationChannelInfo(
    id: 'vasool_security_channel',
    name: 'Security Alerts',
    description: 'Device login, password changes, and security alerts.',
    importance: 5, // Max
  );

  static List<NotificationChannelInfo> get all => const <NotificationChannelInfo>[
        businessChannel,
        remindersChannel,
        systemChannel,
        securityChannel,
      ];
}
