import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/data/datasources/collection_local_data_source.dart';
import 'package:vasool_os/features/collection/data/repositories/collection_repository_impl.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/collection/domain/usecases/cancel_collection.dart';
import 'package:vasool_os/features/collection/domain/usecases/edit_collection.dart';
import 'package:vasool_os/features/collection/domain/usecases/ensure_scheduled_collections.dart';
import 'package:vasool_os/features/collection/domain/usecases/get_collection.dart';
import 'package:vasool_os/features/collection/domain/usecases/get_collection_totals.dart';
import 'package:vasool_os/features/collection/domain/usecases/get_collections.dart';
import 'package:vasool_os/features/collection/domain/usecases/mark_collection_missed.dart';
import 'package:vasool_os/features/collection/domain/usecases/record_payment.dart';
import 'package:vasool_os/features/collection/domain/usecases/retry_collection_sync.dart';
import 'package:vasool_os/features/collection/domain/usecases/skip_collection.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';

final Provider<CollectionLocalDataSource> collectionLocalDataSourceProvider =
    Provider<CollectionLocalDataSource>(
      (Ref ref) => HiveCollectionLocalDataSource(
        ref.watch(localDatabaseProvider).collections,
        businessId: ref.watch(customerBusinessIdProvider),
      ),
    );

final Provider<CollectionRepository> collectionRepositoryProvider =
    Provider<CollectionRepository>((Ref ref) {
      final session = ref.watch(authenticationControllerProvider).value;
      if (session == null) {
        throw StateError('An authenticated collector is required.');
      }
      return CollectionRepositoryImpl(
        local: ref.watch(collectionLocalDataSourceProvider),
        customers: ref.watch(customerRepositoryProvider),
        syncQueue: ref.watch(syncQueueProvider),
        syncEngine: ref.watch(gatedSyncEngineProvider),
        logger: ref.watch(appLoggerProvider),
        uuidGenerator: ref.watch(customerUuidGeneratorProvider),
        collectorId: session.user.id,
      );
    });

final Provider<GetCollections> getCollectionsProvider =
    Provider<GetCollections>(
      (Ref ref) => GetCollections(ref.watch(collectionRepositoryProvider)),
    );

final Provider<GetCollection> getCollectionProvider = Provider<GetCollection>(
  (Ref ref) => GetCollection(ref.watch(collectionRepositoryProvider)),
);

final Provider<EnsureScheduledCollections> ensureScheduledCollectionsProvider =
    Provider<EnsureScheduledCollections>(
      (Ref ref) =>
          EnsureScheduledCollections(ref.watch(collectionRepositoryProvider)),
    );

final Provider<GetCollectionTotals> getCollectionTotalsProvider =
    Provider<GetCollectionTotals>(
      (Ref ref) => GetCollectionTotals(ref.watch(collectionRepositoryProvider)),
    );

final Provider<RecordPayment> recordPaymentProvider = Provider<RecordPayment>(
  (Ref ref) => RecordPayment(ref.watch(collectionRepositoryProvider)),
);

final Provider<MarkCollectionMissed> markCollectionMissedProvider =
    Provider<MarkCollectionMissed>(
      (Ref ref) =>
          MarkCollectionMissed(ref.watch(collectionRepositoryProvider)),
    );

final Provider<CancelCollection> cancelCollectionProvider =
    Provider<CancelCollection>(
      (Ref ref) => CancelCollection(ref.watch(collectionRepositoryProvider)),
    );

final Provider<RetryCollectionSync> retryCollectionSyncProvider =
    Provider<RetryCollectionSync>(
      (Ref ref) => RetryCollectionSync(ref.watch(collectionRepositoryProvider)),
    );

final Provider<SkipCollection> skipCollectionProvider =
    Provider<SkipCollection>(
      (Ref ref) => SkipCollection(ref.watch(collectionRepositoryProvider)),
    );

final Provider<EditCollection> editCollectionProvider =
    Provider<EditCollection>(
      (Ref ref) => EditCollection(
        repository: ref.watch(collectionRepositoryProvider),
        uuidGenerator: ref.watch(customerUuidGeneratorProvider),
        auditLogger: ref.watch(auditLoggerProvider),
      ),
    );

