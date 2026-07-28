import 'package:hive/hive.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';

abstract interface class CollectionLocalDataSource {
  Future<List<CollectionModel>> getAll();

  Future<CollectionModel?> getById(String collectionId);

  Future<void> put(CollectionModel collection);

  Future<void> delete(String collectionId);
}

final class HiveCollectionLocalDataSource implements CollectionLocalDataSource {
  const HiveCollectionLocalDataSource(this._box, {required String businessId})
    : _keyPrefix = '$businessId:';

  final Box<Object?> _box;
  final String _keyPrefix;

  @override
  Future<List<CollectionModel>> getAll() async {
    final List<CollectionModel> collections = <CollectionModel>[];
    for (final Object? key in _box.keys) {
      if (key is String && key.startsWith(_keyPrefix)) {
        collections.add(CollectionModel.fromStorage(_box.get(key)));
      }
    }
    return collections;
  }

  @override
  Future<CollectionModel?> getById(String collectionId) async {
    final Object? value = _box.get(_key(collectionId));
    return value == null ? null : CollectionModel.fromStorage(value);
  }

  @override
  Future<void> put(CollectionModel collection) =>
      _box.put(_key(collection.collection.id), collection.toStorage());

  @override
  Future<void> delete(String collectionId) => _box.delete(_key(collectionId));

  String _key(String collectionId) => '$_keyPrefix$collectionId';
}
