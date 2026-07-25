import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class GetCollectionReportEntries {
  const GetCollectionReportEntries(this._repository);

  final ReportRepository _repository;

  Future<CollectionPage> call(ReportType type, ReportQuery query) =>
      _repository.getCollectionEntries(type, query);
}
