import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/collector_performance_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';

/// Read-only aggregation boundary for every report. Implementations must
/// answer from local repositories only; a future sync layer may hydrate the
/// same contract from a backend without touching presentation code.
abstract interface class ReportRepository {
  Future<ReportSummary> getSummary(ReportDateRange range);

  Future<CollectionPage> getCollectionEntries(
    ReportType type,
    ReportQuery query,
  );

  Future<OutstandingPage> getOutstandingReport(OutstandingQuery query);

  Future<CustomerLedger?> getCustomerLedger(String customerId);

  Future<List<CollectorPerformanceEntry>> getCollectorPerformance(
    ReportDateRange range,
  );

  Future<List<AmountBreakdown>> getCashSummary(ReportDateRange range);

  Future<List<TrendPoint>> getCollectionTrend(TrendQuery query);

  Future<List<AmountBreakdown>> getOutstandingBreakdown();

  Future<List<AmountBreakdown>> getPaymentStatusBreakdown(
    ReportDateRange range,
  );

  Future<List<CustomerGrowthPoint>> getCustomerGrowth(TrendQuery query);
}
