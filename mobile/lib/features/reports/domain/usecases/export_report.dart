import 'package:vasool_os/features/reports/domain/repositories/report_export_service.dart';

final class ExportReport {
  const ExportReport(this._service);

  final ReportExportService _service;

  Future<ReportExportResult> call(
    ReportExportRequest request,
    ReportExportFormat format,
  ) => _service.export(request, format);
}
