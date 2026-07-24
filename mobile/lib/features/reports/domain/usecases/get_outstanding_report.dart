import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetOutstandingReport {
  const GetOutstandingReport(this._repository);

  final ReportRepository _repository;

  Future<OutstandingPage> call(OutstandingQuery query) =>
      _repository.getOutstandingReport(query);
}
