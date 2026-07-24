import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';

final class GetCollection {
  const GetCollection(this._repository);

  final CollectionRepository _repository;

  Future<Collection?> call(String collectionId) =>
      _repository.getCollection(collectionId);
}
