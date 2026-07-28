import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';

abstract interface class CollectionRepository {
  Future<void> ensureScheduledForDate(DateTime date);

  Future<Collection?> getCollection(String collectionId);

  Future<CollectionPage> getCollections(CollectionQuery query);

  Future<CollectionTotals> getTotals({
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<Collection> saveCollection(Collection collection);

  Future<Collection> retrySync(String collectionId);

  Future<bool> hasCollectionsForCustomer(String customerId);

  Future<void> deleteLocalCollectionsForCustomer(String customerId);
}
