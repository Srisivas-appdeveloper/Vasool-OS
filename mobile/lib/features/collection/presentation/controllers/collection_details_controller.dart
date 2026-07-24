import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';

final collectionDetailsProvider = FutureProvider.family<Collection?, String>(
  (Ref ref, String collectionId) =>
      ref.watch(getCollectionProvider).call(collectionId),
);
