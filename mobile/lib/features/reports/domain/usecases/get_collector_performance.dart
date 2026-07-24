import 'package:vasool_os/features/reports/domain/entities/collector_performance_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetCollectorPerformance {
  const GetCollectorPerformance(this._repository);

  final ReportRepository _repository;

  Future<List<CollectorPerformanceEntry>> call(ReportDateRange range) =>
      _repository.getCollectorPerformance(range);
}
