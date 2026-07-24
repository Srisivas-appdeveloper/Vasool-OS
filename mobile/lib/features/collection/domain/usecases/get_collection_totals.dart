import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';

final class GetCollectionTotals {
  const GetCollectionTotals(this._repository);

  final CollectionRepository _repository;

  Future<CollectionTotals> call({
    required DateTime startDate,
    required DateTime endDate,
  }) => _repository.getTotals(startDate: startDate, endDate: endDate);
}
