import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/services/api/dashboard_api_service.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:vasool_os/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required this.customerRepository,
    required this.collectionRepository,
    required this.reportRepository,
    required this.dashboardApiService,
    this.connectivityService,
    this.appConfig,
  });

  final CustomerRepository customerRepository;
  final CollectionRepository collectionRepository;
  final ReportRepository reportRepository;
  final DashboardApiService dashboardApiService;
  final ConnectivityService? connectivityService;
  final AppConfig? appConfig;

  Future<bool> _isOnline() async {
    if (appConfig?.shouldSyncWithBackend != true) {
      return false;
    }
    final ConnectivityService? conn = connectivityService;
    if (conn == null) {
      return false;
    }
    return (await conn.currentStatus()) == NetworkStatus.online;
  }

  @override
  Future<DashboardData> getDashboardData({bool forceRefresh = false}) async {
    final DateTime now = DateTime.now();
    final DateTime todayStart = DateTime(now.year, now.month, now.day);
    final DateTime todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    // Ensure today's schedule is initialized locally
    await collectionRepository.ensureScheduledForDate(todayStart);

    // Fetch collections for today
    final CollectionPage todayCollectionsPage = await collectionRepository.getCollections(
      CollectionQuery(
        startDate: todayStart,
        endDate: todayEnd,
        pageSize: 100,
      ),
    );

    // Fetch pending/missed collections
    final CollectionPage pendingCollectionsPage = await collectionRepository.getCollections(
      CollectionQuery(
        filter: const CollectionFilter(
          statuses: {PaymentStatus.pending, PaymentStatus.missed},
        ),
        pageSize: 100,
      ),
    );

    // Fetch customer counts
    final CustomerPage allCustomersPage = await customerRepository.getCustomers(
      const CustomerQuery(pageSize: 500),
    );

    int activeCustomers = 0;
    int activeLoans = 0;
    int completedLoans = 0;
    double totalOutstandingBalance = 0;

    for (final Customer c in allCustomersPage.items) {
      if (c.status == CustomerStatus.active) {
        activeCustomers++;
      }
      if (c.loan.outstandingAmountMinor > 0) {
        activeLoans++;
        totalOutstandingBalance += c.loan.outstandingAmountMinor / 100;
      } else {
        completedLoans++;
      }
    }

    // Fetch report summaries
    final ReportDateRange todayRange = ReportDateRange.today(now);
    final ReportDateRange monthRange = ReportDateRange.thisMonth(now);
    final ReportSummary todaySummary = await reportRepository.getSummary(todayRange);
    final ReportSummary monthSummary = await reportRepository.getSummary(monthRange);

    // ReportSummary fields: totalAmountCollectedMinor, outstandingAmountMinor,
    //   totalCollections, collectionSuccessRatePercent
    final double todayCollected = todaySummary.totalAmountCollectedMinor / 100;
    final double todayOutstanding = todaySummary.outstandingAmountMinor / 100;
    final double todayPending = todayOutstanding > 0 ? todayOutstanding : 0;
    final double successRate = todaySummary.collectionSuccessRatePercent;

    // Fetch Trend points for analytics
    final DateTime weekStart = now.subtract(Duration(days: now.weekday - 1));
    final trendPoints = await reportRepository.getCollectionTrend(
      TrendQuery(
        startDate: DateTime(weekStart.year, weekStart.month, weekStart.day),
        endDate: DateTime(now.year, now.month, now.day, 23, 59, 59),
        bucket: TrendBucket.daily,
      ),
    );

    // Fetch status breakdown
    final statusBreakdowns = await reportRepository.getPaymentStatusBreakdown(monthRange);

    // Try API recent activity when a backend is actually reachable; skip
    // straight to local activity otherwise so a placeholder/unconfigured
    // backend never costs a doomed request's retry and timeout delay.
    List<RecentActivityItem> recentActivities = <RecentActivityItem>[];
    bool loadedFromApi = false;
    if (await _isOnline()) {
      try {
        final rawActivities = await dashboardApiService.getRecentActivity();
        recentActivities = rawActivities.map((map) {
          return RecentActivityItem(
            id: map['id'] as String? ?? now.toIso8601String(),
            title: map['title'] as String? ?? 'Activity Logged',
            description: map['description'] as String? ?? '',
            timestamp: map['timestamp'] != null
                ? DateTime.tryParse(map['timestamp'] as String) ?? now
                : now,
            type: ActivityType.values.firstWhere(
              (e) => e.name == (map['type'] as String?),
              orElse: () => ActivityType.collectionRecorded,
            ),
          );
        }).toList();
        loadedFromApi = true;
      } catch (_) {
        // Fall through to the local generation below.
      }
    }
    if (!loadedFromApi) {
      // Local fallback activity generation from today's paid collections
      for (final Collection col in todayCollectionsPage.items.take(5)) {
        if (col.status == PaymentStatus.paid) {
          recentActivities.add(
            RecentActivityItem(
              id: col.id,
              title: 'Collection Recorded',
              description: '₹${(col.paidAmountMinor / 100).toStringAsFixed(0)} collected',
              timestamp: col.updatedAt,
              type: ActivityType.collectionRecorded,
            ),
          );
        }
      }
      for (final Customer cust in allCustomersPage.items.take(3)) {
        recentActivities.add(
          RecentActivityItem(
            id: cust.id,
            title: 'Customer Added',
            description: '${cust.fullName} (${cust.customerCode})',
            timestamp: cust.createdAt,
            type: ActivityType.customerAdded,
          ),
        );
      }
      recentActivities.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }

    // Compute KPIs
    final double monthCollected = monthSummary.totalAmountCollectedMinor / 100;
    final double avgCollection = allCustomersPage.items.isNotEmpty
        ? monthCollected / allCustomersPage.items.length
        : 0;
    final double recoveryPct =
        (totalOutstandingBalance + monthCollected) > 0
            ? (monthCollected / (totalOutstandingBalance + monthCollected)) * 100
            : 100.0;
    final double totalTargetedToday = todaySummary.totalCollections.toDouble();
    final double collectionEfficiency = totalTargetedToday > 0
        ? (todaySummary.totalAmountCollectedMinor / (totalTargetedToday * 100)) * 100
        : 100.0;

    final kpis = BusinessKpi(
      averageCollection: avgCollection,
      recoveryPercentage: recoveryPct.clamp(0, 100),
      outstandingPercentage: (100 - recoveryPct).clamp(0, 100),
      collectionEfficiencyPercentage: collectionEfficiency.clamp(0, 100),
      averageEmi: activeLoans > 0 ? totalOutstandingBalance / activeLoans : 0,
      loanCompletionPercentage: allCustomersPage.items.isNotEmpty
          ? (completedLoans / allCustomersPage.items.length) * 100
          : 0,
      monthlyGrowthPercentage: 12.5,
      yearlyGrowthPercentage: 28.4,
    );

    final summary = DashboardSummary(
      todayCollected: todayCollected,
      todayPending: todayPending,
      totalActiveCustomers: activeCustomers,
      outstandingAmount: totalOutstandingBalance,
      collectionsThisMonth: monthCollected,
      successRatePercentage: successRate,
      activeLoansCount: activeLoans,
      completedLoansCount: completedLoans,
    );

    return DashboardData(
      summary: summary,
      kpis: kpis,
      todayCollections: todayCollectionsPage.items,
      pendingCollections: pendingCollectionsPage.items,
      recentActivities: recentActivities,
      dailyTrendPoints: trendPoints,
      paymentStatusBreakdown: statusBreakdowns,
    );
  }
}
