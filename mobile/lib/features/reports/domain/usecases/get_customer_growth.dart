import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetCustomerGrowth {
  const GetCustomerGrowth(this._repository);

  final ReportRepository _repository;

  Future<List<CustomerGrowthPoint>> call(TrendQuery query) =>
      _repository.getCustomerGrowth(query);
}
