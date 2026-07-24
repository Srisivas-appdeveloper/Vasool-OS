import 'package:vasool_os/features/reports/domain/repositories/report_export_service.dart';

/// Default [ReportExportService]: always reports export as unavailable
/// without throwing. [ExportButton] stays disabled this sprint, so nothing
/// calls this today, but it keeps the provider graph wireable end to end.
/// A future sprint swaps this for a real PDF/Excel/CSV implementation
/// through the same contract.
final class UnavailableReportExportService implements ReportExportService {
  const UnavailableReportExportService();

  static const ReportExportResult _unavailable = ReportExportResult(
    success: false,
    message: 'Report export is not available yet.',
  );

  @override
  Future<ReportExportResult> emailReport(
    ReportExportRequest request, {
    required String recipientEmail,
  }) async => _unavailable;

  @override
  Future<ReportExportResult> export(
    ReportExportRequest request,
    ReportExportFormat format,
  ) async => _unavailable;

  @override
  Future<ReportExportResult> share(ReportExportRequest request) async =>
      _unavailable;
}
