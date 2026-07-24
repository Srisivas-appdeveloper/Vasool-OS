import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetCollectionTrend {
  const GetCollectionTrend(this._repository);

  final ReportRepository _repository;

  Future<List<TrendPoint>> call(TrendQuery query) =>
      _repository.getCollectionTrend(query);
}
