import 'package:vasool_os/core/notifications/notification_service.dart';
import 'package:vasool_os/features/notifications/domain/entities/app_notification.dart';

abstract interface class NotificationScheduler {
  Future<void> scheduleCollectionReminder({
    required String collectionId,
    required String customerName,
    required DateTime scheduledDate,
  });

  Future<void> scheduleMissedCollectionReminder({
    required String collectionId,
    required String customerName,
  });

  Future<void> schedulePaymentDueReminder({
    required String customerName,
    required int amountMinor,
    required DateTime dueDate,
  });

  Future<void> scheduleDailySummary({
    required DateTime date,
    required int dueCount,
    required int totalAmountMinor,
  });

  Future<void> scheduleWeeklySummary({
    required DateTime startDate,
    required int totalCollectedMinor,
  });

  Future<void> scheduleBackupReminder({required DateTime scheduledTime});

  Future<void> cancelReminder(String reminderId);
}

final class DefaultNotificationScheduler implements NotificationScheduler {
  DefaultNotificationScheduler({required this.localService});

  final LocalNotificationService localService;

  @override
  Future<void> scheduleCollectionReminder({
    required String collectionId,
    required String customerName,
    required DateTime scheduledDate,
  }) async {
    final notification = AppNotification(
      id: 'rem_col_$collectionId',
      title: 'Collection Reminder',
      body: 'Scheduled collection today for $customerName.',
      category: NotificationCategory.business,
      timestamp: scheduledDate,
      deepLinkRoute: '/collections/$collectionId',
      payload: <String, Object?>{'collectionId': collectionId},
    );
    await localService.scheduleNotification(
      notification: notification,
      scheduledDate: scheduledDate,
    );
  }

  @override
  Future<void> scheduleMissedCollectionReminder({
    required String collectionId,
    required String customerName,
  }) async {
    final notification = AppNotification(
      id: 'rem_missed_$collectionId',
      title: 'Missed Collection Alert',
      body: 'Collection for $customerName was marked missed.',
      category: NotificationCategory.business,
      timestamp: DateTime.now().toUtc(),
      deepLinkRoute: '/collections/missed',
      payload: <String, Object?>{'collectionId': collectionId},
    );
    await localService.showNotification(notification);
  }

  @override
  Future<void> schedulePaymentDueReminder({
    required String customerName,
    required int amountMinor,
    required DateTime dueDate,
  }) async {
    final notification = AppNotification(
      id: 'rem_due_${dueDate.millisecondsSinceEpoch}',
      title: 'Payment Due Alert',
      body: 'Payment for $customerName (₹${amountMinor ~/ 100}) is due on ${dueDate.day}/${dueDate.month}.',
      category: NotificationCategory.business,
      timestamp: dueDate,
      deepLinkRoute: '/collections/pending',
    );
    await localService.scheduleNotification(
      notification: notification,
      scheduledDate: dueDate,
    );
  }

  @override
  Future<void> scheduleDailySummary({
    required DateTime date,
    required int dueCount,
    required int totalAmountMinor,
  }) async {
    final notification = AppNotification(
      id: 'summary_daily_${date.year}${date.month}${date.day}',
      title: 'Daily Collection Summary',
      body: '$dueCount collections scheduled today totaling ₹${totalAmountMinor ~/ 100}.',
      category: NotificationCategory.business,
      timestamp: date,
      deepLinkRoute: '/reports',
    );
    await localService.scheduleNotification(
      notification: notification,
      scheduledDate: date,
    );
  }

  @override
  Future<void> scheduleWeeklySummary({
    required DateTime startDate,
    required int totalCollectedMinor,
  }) async {
    final notification = AppNotification(
      id: 'summary_weekly_${startDate.millisecondsSinceEpoch}',
      title: 'Weekly Performance Summary',
      body: 'Total collected this week: ₹${totalCollectedMinor ~/ 100}.',
      category: NotificationCategory.business,
      timestamp: startDate,
      deepLinkRoute: '/reports',
    );
    await localService.scheduleNotification(
      notification: notification,
      scheduledDate: startDate,
    );
  }

  @override
  Future<void> scheduleBackupReminder({required DateTime scheduledTime}) async {
    final notification = AppNotification(
      id: 'rem_backup_${scheduledTime.millisecondsSinceEpoch}',
      title: 'Data Backup Reminder',
      body: 'Protect your Vasool OS data. Run a local backup now.',
      category: NotificationCategory.system,
      timestamp: scheduledTime,
      deepLinkRoute: '/settings/backup',
    );
    await localService.scheduleNotification(
      notification: notification,
      scheduledDate: scheduledTime,
    );
  }

  @override
  Future<void> cancelReminder(String reminderId) =>
      localService.cancelNotification(reminderId);
}
