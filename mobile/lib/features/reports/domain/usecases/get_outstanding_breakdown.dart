import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetOutstandingBreakdown {
  const GetOutstandingBreakdown(this._repository);

  final ReportRepository _repository;

  Future<List<AmountBreakdown>> call() => _repository.getOutstandingBreakdown();
}
