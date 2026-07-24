import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';

final class GetCollections {
  const GetCollections(this._repository);

  final CollectionRepository _repository;

  Future<CollectionPage> call(CollectionQuery query) =>
      _repository.getCollections(query);
}
