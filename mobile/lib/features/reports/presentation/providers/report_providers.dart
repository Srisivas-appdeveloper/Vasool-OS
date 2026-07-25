import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/reports/data/datasources/report_local_data_source.dart';
import 'package:vasool_os/features/reports/data/repositories/report_export_service_impl.dart';
import 'package:vasool_os/features/reports/data/repositories/report_repository_impl.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_export_service.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';
import 'package:vasool_os/features/reports/domain/usecases/export_report.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_cash_summary.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_collection_report_entries.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_collection_trend.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_collector_performance.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_customer_growth.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_customer_ledger.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_outstanding_breakdown.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_outstanding_report.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_payment_status_breakdown.dart';
import 'package:vasool_os/features/reports/domain/usecases/get_report_summary.dart';

final Provider<ReportLocalDataSource> reportLocalDataSourceProvider =
    Provider<ReportLocalDataSource>(
      (Ref ref) => InMemoryReportLocalDataSource(),
    );

final Provider<ReportRepository> reportRepositoryProvider =
    Provider<ReportRepository>(
      (Ref ref) => ReportRepositoryImpl(
        customers: ref.watch(customerRepositoryProvider),
        collections: ref.watch(collectionRepositoryProvider),
        local: ref.watch(reportLocalDataSourceProvider),
        logger: ref.watch(appLoggerProvider),
        apiService: ref.watch(reportApiServiceProvider),
        connectivityService: ref.watch(connectivityServiceProvider),
        appConfig: ref.watch(appConfigProvider),
      ),
    );

final Provider<ReportExportService> reportExportServiceProvider =
    Provider<ReportExportService>(
      (Ref ref) => const UnavailableReportExportService(),
    );

final Provider<GetReportSummary> getReportSummaryProvider =
    Provider<GetReportSummary>(
      (Ref ref) => GetReportSummary(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetCollectionReportEntries> getCollectionReportEntriesProvider =
    Provider<GetCollectionReportEntries>(
      (Ref ref) =>
          GetCollectionReportEntries(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetOutstandingReport> getOutstandingReportProvider =
    Provider<GetOutstandingReport>(
      (Ref ref) => GetOutstandingReport(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetCustomerLedger> getCustomerLedgerProvider =
    Provider<GetCustomerLedger>(
      (Ref ref) => GetCustomerLedger(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetCollectorPerformance> getCollectorPerformanceProvider =
    Provider<GetCollectorPerformance>(
      (Ref ref) => GetCollectorPerformance(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetCashSummary> getCashSummaryProvider = Provider<GetCashSummary>(
  (Ref ref) => GetCashSummary(ref.watch(reportRepositoryProvider)),
);

final Provider<GetCollectionTrend> getReportCollectionTrendProvider =
    Provider<GetCollectionTrend>(
      (Ref ref) => GetCollectionTrend(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetOutstandingBreakdown> getOutstandingBreakdownProvider =
    Provider<GetOutstandingBreakdown>(
      (Ref ref) => GetOutstandingBreakdown(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetPaymentStatusBreakdown> getPaymentStatusBreakdownProvider =
    Provider<GetPaymentStatusBreakdown>(
      (Ref ref) =>
          GetPaymentStatusBreakdown(ref.watch(reportRepositoryProvider)),
    );

final Provider<GetCustomerGrowth> getCustomerGrowthProvider =
    Provider<GetCustomerGrowth>(
      (Ref ref) => GetCustomerGrowth(ref.watch(reportRepositoryProvider)),
    );

final Provider<ExportReport> exportReportProvider = Provider<ExportReport>(
  (Ref ref) => ExportReport(ref.watch(reportExportServiceProvider)),
);
