import 'package:vasool_os/core/services/api/collection_api_service.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/collection/data/datasources/collection_local_data_source.dart';
import 'package:vasool_os/features/collection/data/models/collection_model.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

/// Runs right after a successful login/registration to populate the local
/// cache from the backend: the Business Profile, the Users list, and **all
/// Customers (with their embedded Loans) and Collections**.
///
/// This is what makes a reinstall safe: the backend is the durable copy, so
/// a fresh device downloads every record the business ever synced and writes
/// it straight into the local Hive boxes. Downloads are merges — records are
/// upserted by id, never wiped — so any pre-existing local cache stays
/// intact. Hydrated collections are stamped `synced`: they already live on
/// the server, so they must not re-enter the upload queue.
///
/// Never throws: a network hiccup right after login must never strand the
/// user or block navigation to the Dashboard. Any pre-existing local cache
/// (from a prior session on this device) remains usable, and hydration can
/// simply be retried later.
final class SyncAfterLogin {
  const SyncAfterLogin({
    required this.settingsRepository,
    required this.businessUserRepository,
    required this.customerApiService,
    required this.collectionApiService,
    required this.customerLocalDataSource,
    required this.collectionLocalDataSource,
    required this.invalidateApp,
    required this.logger,
  });

  static const int _pageSize = 200;

  final BusinessUserRepository businessUserRepository;
  final CollectionApiService collectionApiService;
  final CollectionLocalDataSource collectionLocalDataSource;
  final CustomerApiService customerApiService;
  final CustomerLocalDataSource customerLocalDataSource;

  /// Refreshes every Riverpod provider once hydration completes, so the
  /// Dashboard, Customer list, and Collection list recompute from the local
  /// database without any user interaction.
  final void Function() invalidateApp;
  final AppLogger logger;
  final SettingsRepository settingsRepository;

  Future<void> call() async {
    // Local counts *before* hydration touches anything — logged alongside
    // the post-hydration counts below so a failure to actually persist
    // downloaded records (as opposed to a failure to download them at all)
    // is visible directly in the logs instead of only showing up as "the
    // customer list is empty" with no clue why.
    final int customersBefore = (await customerLocalDataSource.getAll()).length;
    final int collectionsBefore = (await collectionLocalDataSource.getAll()).length;
    logger.info('Initial sync after login started', <String, Object?>{
      'localCustomersBeforeHydration': customersBefore,
      'localCollectionsBeforeHydration': collectionsBefore,
    });

    await _guard('business_profile', settingsRepository.refreshFromBackend);
    await _guard('business_users', businessUserRepository.refreshFromBackend);
    await _guard('customers', _hydrateCustomers);
    await _guard('collections', _hydrateCollections);

    final int customersAfter = (await customerLocalDataSource.getAll()).length;
    final int collectionsAfter = (await collectionLocalDataSource.getAll()).length;

    // Every provider recomputes from the local database, which now holds the
    // backend's data — this populates the Dashboard, Customer list, and
    // Collection list without any user interaction.
    invalidateApp();
    logger.info('Initial sync after login finished', <String, Object?>{
      'localCustomersAfterHydration': customersAfter,
      'localCollectionsAfterHydration': collectionsAfter,
    });
  }

  Future<void> _hydrateCustomers() async {
    var page = 1;
    var fetched = 0;
    var succeeded = 0;
    var failed = 0;
    while (true) {
      final List<Map<String, Object?>> documents = await customerApiService
          .getCustomers(page: page, pageSize: _pageSize);
      if (documents.isEmpty) {
        break;
      }
      for (final Map<String, Object?> document in documents) {
        final bool ok = await _putGuarded('customers', document['id'], () async {
          await customerLocalDataSource.put(CustomerModel.fromJson(document));
        });
        if (ok) {
          succeeded += 1;
        } else {
          failed += 1;
        }
      }
      fetched += documents.length;
      if (documents.length < _pageSize) {
        break;
      }
      page += 1;
    }
    // `succeeded`/`failed` are broken out separately from `fetched` on
    // purpose: a systemic write failure (e.g. every document failing to
    // parse) would otherwise still log a healthy-looking "downloaded N"
    // count with zero indication that none of them actually made it into
    // Hive.
    logger.info('Customers downloaded from backend', <String, Object?>{
      'fetched': fetched,
      'savedLocally': succeeded,
      'failedToSaveLocally': failed,
    });
  }

  Future<void> _hydrateCollections() async {
    var page = 1;
    var fetched = 0;
    var succeeded = 0;
    var failed = 0;
    while (true) {
      final List<Map<String, Object?>> documents = await collectionApiService
          .getCollections(page: page, pageSize: _pageSize);
      if (documents.isEmpty) {
        break;
      }
      for (final Map<String, Object?> document in documents) {
        final bool ok = await _putGuarded('collections', document['id'], () async {
          final Collection downloaded = Collection.fromJson(document).copyWith(
            syncStatus: CollectionSyncStatus.synced,
            lastSyncError: null,
            syncAttemptCount: 0,
          );
          await collectionLocalDataSource.put(
            CollectionModel.fromDomain(downloaded),
          );
        });
        if (ok) {
          succeeded += 1;
        } else {
          failed += 1;
        }
      }
      fetched += documents.length;
      if (documents.length < _pageSize) {
        break;
      }
      page += 1;
    }
    logger.info('Collections downloaded from backend', <String, Object?>{
      'fetched': fetched,
      'savedLocally': succeeded,
      'failedToSaveLocally': failed,
    });
  }

  /// One corrupt document must not abort the whole download — log exactly
  /// which record failed to save locally and keep going. Returns whether
  /// the write actually succeeded, so callers can tell "downloaded" apart
  /// from "persisted".
  Future<bool> _putGuarded(
    String target,
    Object? id,
    Future<void> Function() put,
  ) async {
    try {
      await put();
      return true;
    } on Object catch (error, stackTrace) {
      logger.warning('Database insert failed during initial sync', <String, Object?>{
        'target': target,
        'id': id?.toString(),
        'error': error.toString(),
      });
      logger.debug(stackTrace.toString());
      return false;
    }
  }

  Future<void> _guard(String target, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stackTrace) {
      logger.warning('Post-login hydration failed', <String, Object?>{
        'target': target,
        'error': error.toString(),
      });
      logger.debug(stackTrace.toString());
    }
  }
}
