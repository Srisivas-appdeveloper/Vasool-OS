import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/collector_performance_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

/// Every chart resolves lazily through its own `autoDispose` provider so a
/// report page's initial load stays limited to its summary and list, and a
/// chart only computes once its card is actually built.
final collectionTrendProvider = FutureProvider.autoDispose
    .family<List<TrendPoint>, TrendQuery>(
      (Ref ref, TrendQuery query) =>
          ref.watch(getReportCollectionTrendProvider).call(query),
    );

final outstandingBreakdownProvider =
    FutureProvider.autoDispose<List<AmountBreakdown>>(
      (Ref ref) => ref.watch(getOutstandingBreakdownProvider).call(),
    );

final paymentStatusBreakdownProvider = FutureProvider.autoDispose
    .family<List<AmountBreakdown>, ReportDateRange>(
      (Ref ref, ReportDateRange range) =>
          ref.watch(getPaymentStatusBreakdownProvider).call(range),
    );

final customerGrowthProvider = FutureProvider.autoDispose
    .family<List<CustomerGrowthPoint>, TrendQuery>(
      (Ref ref, TrendQuery query) =>
          ref.watch(getCustomerGrowthProvider).call(query),
    );

final cashSummaryProvider = FutureProvider.autoDispose
    .family<List<AmountBreakdown>, ReportDateRange>(
      (Ref ref, ReportDateRange range) =>
          ref.watch(getCashSummaryProvider).call(range),
    );

final collectorPerformanceProvider = FutureProvider.autoDispose
    .family<List<CollectorPerformanceEntry>, ReportDateRange>(
      (Ref ref, ReportDateRange range) =>
          ref.watch(getCollectorPerformanceProvider).call(range),
    );
