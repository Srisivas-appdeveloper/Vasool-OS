import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/notifications/notification_scheduler.dart';
import 'package:vasool_os/core/notifications/notification_service.dart';

void main() {
  group('DefaultNotificationScheduler Reminders', () {
    late MockLocalNotificationService localService;
    late DefaultNotificationScheduler scheduler;

    setUp(() {
      localService = MockLocalNotificationService();
      scheduler = DefaultNotificationScheduler(localService: localService);
    });

    test('schedules collection, backup, and summary reminders', () async {
      final now = DateTime.now().toUtc();

      await scheduler.scheduleCollectionReminder(
        collectionId: 'col_100',
        customerName: 'Sivasankaran',
        scheduledDate: now.add(const Duration(hours: 4)),
      );

      await scheduler.scheduleDailySummary(
        date: now,
        dueCount: 5,
        totalAmountMinor: 50000,
      );

      await scheduler.scheduleBackupReminder(
        scheduledTime: now.add(const Duration(days: 1)),
      );

      expect(localService.scheduledNotifications.length, equals(3));
      expect(localService.scheduledNotifications.containsKey('rem_col_col_100'), isTrue);
    });

    test('shows missed collection notification immediately', () async {
      await scheduler.scheduleMissedCollectionReminder(
        collectionId: 'col_200',
        customerName: 'Karthik',
      );

      expect(localService.displayedNotifications.length, equals(1));
      expect(localService.displayedNotifications.first.id, equals('rem_missed_col_200'));
    });
  });
}
