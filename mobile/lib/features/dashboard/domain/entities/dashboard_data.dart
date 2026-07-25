import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';

enum ActivityType {
  customerAdded,
  collectionRecorded,
  paymentUpdated,
  customerUpdated,
  syncCompleted,
  syncFailed,
}

class RecentActivityItem extends Equatable {
  const RecentActivityItem({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
    this.isSuccess = true,
  });

  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final ActivityType type;
  final bool isSuccess;

  @override
  List<Object?> get props => [id, title, description, timestamp, type, isSuccess];
}

class DashboardSummary extends Equatable {
  const DashboardSummary({
    required this.todayCollected,
    required this.todayPending,
    required this.totalActiveCustomers,
    required this.outstandingAmount,
    required this.collectionsThisMonth,
    required this.successRatePercentage,
    required this.activeLoansCount,
    required this.completedLoansCount,
  });

  final double todayCollected;
  final double todayPending;
  final int totalActiveCustomers;
  final double outstandingAmount;
  final double collectionsThisMonth;
  final double successRatePercentage;
  final int activeLoansCount;
  final int completedLoansCount;

  @override
  List<Object?> get props => [
        todayCollected,
        todayPending,
        totalActiveCustomers,
        outstandingAmount,
        collectionsThisMonth,
        successRatePercentage,
        activeLoansCount,
        completedLoansCount,
      ];
}

class BusinessKpi extends Equatable {
  const BusinessKpi({
    required this.averageCollection,
    required this.recoveryPercentage,
    required this.outstandingPercentage,
    required this.collectionEfficiencyPercentage,
    required this.averageEmi,
    required this.loanCompletionPercentage,
    required this.monthlyGrowthPercentage,
    required this.yearlyGrowthPercentage,
  });

  final double averageCollection;
  final double recoveryPercentage;
  final double outstandingPercentage;
  final double collectionEfficiencyPercentage;
  final double averageEmi;
  final double loanCompletionPercentage;
  final double monthlyGrowthPercentage;
  final double yearlyGrowthPercentage;

  @override
  List<Object?> get props => [
        averageCollection,
        recoveryPercentage,
        outstandingPercentage,
        collectionEfficiencyPercentage,
        averageEmi,
        loanCompletionPercentage,
        monthlyGrowthPercentage,
        yearlyGrowthPercentage,
      ];
}

class DashboardData extends Equatable {
  const DashboardData({
    required this.summary,
    required this.kpis,
    required this.todayCollections,
    required this.pendingCollections,
    required this.recentActivities,
    required this.dailyTrendPoints,
    required this.paymentStatusBreakdown,
  });

  final DashboardSummary summary;
  final BusinessKpi kpis;
  final List<Collection> todayCollections;
  final List<Collection> pendingCollections;
  final List<RecentActivityItem> recentActivities;
  final List<TrendPoint> dailyTrendPoints;
  final List<AmountBreakdown> paymentStatusBreakdown;

  @override
  List<Object?> get props => [
        summary,
        kpis,
        todayCollections,
        pendingCollections,
        recentActivities,
        dailyTrendPoints,
        paymentStatusBreakdown,
      ];
}
