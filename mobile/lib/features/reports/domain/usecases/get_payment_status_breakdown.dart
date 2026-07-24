import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetPaymentStatusBreakdown {
  const GetPaymentStatusBreakdown(this._repository);

  final ReportRepository _repository;

  Future<List<AmountBreakdown>> call(ReportDateRange range) =>
      _repository.getPaymentStatusBreakdown(range);
}
