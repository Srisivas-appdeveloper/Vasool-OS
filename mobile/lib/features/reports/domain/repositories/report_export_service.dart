import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';

enum ReportExportFormat { pdf, excel, csv }

/// Describes what to export without depending on how it gets rendered.
final class ReportExportRequest extends Equatable {
  const ReportExportRequest({
    required this.reportType,
    required this.range,
    required this.filter,
    required this.generatedAt,
  });

  final ReportFilter filter;
  final DateTime generatedAt;
  final ReportDateRange range;
  final ReportType reportType;

  @override
  List<Object?> get props => <Object?>[reportType, range, filter, generatedAt];
}

final class ReportExportResult extends Equatable {
  const ReportExportResult({
    required this.success,
    required this.message,
    this.filePath,
  });

  final String? filePath;
  final String message;
  final bool success;

  @override
  List<Object?> get props => <Object?>[success, message, filePath];
}

/// Export abstraction the presentation layer programs against. No
/// implementation in this sprint produces a real file; [ExportButton] stays
/// disabled so the UI never depends on a specific export engine. Swapping in
/// a real PDF/Excel/CSV generator later only means overriding
/// [reportExportServiceProvider].
abstract interface class ReportExportService {
  Future<ReportExportResult> emailReport(
    ReportExportRequest request, {
    required String recipientEmail,
  });

  Future<ReportExportResult> export(
    ReportExportRequest request,
    ReportExportFormat format,
  );

  Future<ReportExportResult> share(ReportExportRequest request);
}
