import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/background/background_task_service.dart';

void main() {
  group('DefaultBackgroundTaskService Unit Tests', () {
    late DefaultBackgroundTaskService service;

    setUp(() {
      service = DefaultBackgroundTaskService();
    });

    test('executes offlineSyncTrigger task successfully', () async {
      final result = await service.executeTask(BackgroundTaskType.offlineSyncTrigger);
      expect(result.success, isTrue);
      expect(result.taskType, equals(BackgroundTaskType.offlineSyncTrigger));
      expect(result.message, contains('Offline sync triggered'));
    });

    test('executes refreshDashboardData task successfully', () async {
      final result = await service.executeTask(BackgroundTaskType.refreshDashboardData);
      expect(result.success, isTrue);
      expect(result.taskType, equals(BackgroundTaskType.refreshDashboardData));
    });

    test('executes cleanupOldLogs task successfully', () async {
      final result = await service.executeTask(BackgroundTaskType.cleanupOldLogs);
      expect(result.success, isTrue);
      expect(result.taskType, equals(BackgroundTaskType.cleanupOldLogs));
    });

    test('executes retryFailedSync task successfully', () async {
      final result = await service.executeTask(BackgroundTaskType.retryFailedSync);
      expect(result.success, isTrue);
      expect(result.taskType, equals(BackgroundTaskType.retryFailedSync));
    });

    test('executes backupReminder task successfully', () async {
      final result = await service.executeTask(BackgroundTaskType.backupReminder);
      expect(result.success, isTrue);
      expect(result.taskType, equals(BackgroundTaskType.backupReminder));
    });
  });
}
