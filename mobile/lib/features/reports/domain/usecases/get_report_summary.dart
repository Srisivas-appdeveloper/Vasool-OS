import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetReportSummary {
  const GetReportSummary(this._repository);

  final ReportRepository _repository;

  Future<ReportSummary> call(ReportDateRange range) =>
      _repository.getSummary(range);
}
