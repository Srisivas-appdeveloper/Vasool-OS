import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';

void main() {
  group('DashboardSummary', () {
    test('creates with correct fields', () {
      const summary = DashboardSummary(
        todayCollected: 1000,
        todayPending: 500,
        totalActiveCustomers: 20,
        outstandingAmount: 50000,
        collectionsThisMonth: 30000,
        successRatePercentage: 85.5,
        activeLoansCount: 18,
        completedLoansCount: 2,
      );

      expect(summary.todayCollected, 1000);
      expect(summary.todayPending, 500);
      expect(summary.totalActiveCustomers, 20);
      expect(summary.outstandingAmount, 50000);
      expect(summary.collectionsThisMonth, 30000);
      expect(summary.successRatePercentage, 85.5);
      expect(summary.activeLoansCount, 18);
      expect(summary.completedLoansCount, 2);
    });

    test('equality holds for same values', () {
      const s1 = DashboardSummary(
        todayCollected: 100,
        todayPending: 50,
        totalActiveCustomers: 5,
        outstandingAmount: 1000,
        collectionsThisMonth: 600,
        successRatePercentage: 80,
        activeLoansCount: 4,
        completedLoansCount: 1,
      );
      const s2 = DashboardSummary(
        todayCollected: 100,
        todayPending: 50,
        totalActiveCustomers: 5,
        outstandingAmount: 1000,
        collectionsThisMonth: 600,
        successRatePercentage: 80,
        activeLoansCount: 4,
        completedLoansCount: 1,
      );
      expect(s1, s2);
    });
  });

  group('BusinessKpi', () {
    test('creates with correct fields', () {
      const kpi = BusinessKpi(
        averageCollection: 2500,
        recoveryPercentage: 75.0,
        outstandingPercentage: 25.0,
        collectionEfficiencyPercentage: 90.0,
        averageEmi: 1500,
        loanCompletionPercentage: 10.0,
        monthlyGrowthPercentage: 12.5,
        yearlyGrowthPercentage: 28.4,
      );

      expect(kpi.recoveryPercentage, 75.0);
      expect(kpi.collectionEfficiencyPercentage, 90.0);
    });
  });

  group('RecentActivityItem', () {
    test('creates correctly', () {
      final now = DateTime(2025, 1, 15, 10, 30);
      final item = RecentActivityItem(
        id: 'act-001',
        title: 'Collection Recorded',
        description: '₹500 collected',
        timestamp: now,
        type: ActivityType.collectionRecorded,
      );

      expect(item.id, 'act-001');
      expect(item.type, ActivityType.collectionRecorded);
      expect(item.isSuccess, isTrue);
    });

    test('ActivityType enum has all expected values', () {
      expect(ActivityType.values, containsAll([
        ActivityType.customerAdded,
        ActivityType.collectionRecorded,
        ActivityType.paymentUpdated,
        ActivityType.customerUpdated,
        ActivityType.syncCompleted,
        ActivityType.syncFailed,
      ]));
    });
  });
}
