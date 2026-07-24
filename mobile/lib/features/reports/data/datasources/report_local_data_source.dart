import 'package:vasool_os/features/reports/data/models/report_summary_model.dart';

/// Cache boundary for the last computed report summary per range key.
///
/// Keeping only the latest snapshot per key lets an aggregation error still
/// show recent numbers instead of a blank screen. When the backend arrives,
/// a synced implementation can persist server snapshots behind the same
/// contract.
abstract interface class ReportLocalDataSource {
  Future<ReportSummaryModel?> readSummary(String key);

  Future<void> writeSummary(String key, ReportSummaryModel model);
}

final class InMemoryReportLocalDataSource implements ReportLocalDataSource {
  final Map<String, ReportSummaryModel> _summaryByKey =
      <String, ReportSummaryModel>{};

  @override
  Future<ReportSummaryModel?> readSummary(String key) async =>
      _summaryByKey[key];

  @override
  Future<void> writeSummary(String key, ReportSummaryModel model) async {
    _summaryByKey[key] = model;
  }
}
