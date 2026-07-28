import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/api/collection_api_service.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/api/settings_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

void main() {
  group('DefaultSyncWorker customer operations', () {
    late _RecordingCustomerApiService customerApi;
    late DefaultSyncWorker worker;

    setUp(() {
      customerApi = _RecordingCustomerApiService();
      worker = DefaultSyncWorker(
        customerApiService: customerApi,
        collectionApiService: _NoopCollectionApiService(),
        settingsApiService: _NoopSettingsApiService(),
        conflictResolver: const DefaultConflictResolver(),
        logger: const _SilentLogger(),
      );
    });

    SyncJob jobFor(SyncOperation operation) => SyncJob(
      jobId: 'job-1',
      entityType: 'customer',
      entityId: 'customer-1',
      operation: operation,
      payload: const <String, Object?>{},
      priority: SyncPriority.medium,
      createdAt: DateTime.utc(2026, 7, 28),
    );

    test('archive calls archiveCustomer and reports success', () async {
      final SyncJobResult result = await worker.processJob(
        jobFor(SyncOperation.archive),
      );

      expect(result.success, isTrue);
      expect(result.status, SyncJobStatus.synced);
      expect(customerApi.archivedIds, <String>['customer-1']);
    });

    test('restore calls restoreCustomer and reports success', () async {
      final SyncJobResult result = await worker.processJob(
        jobFor(SyncOperation.restore),
      );

      expect(result.success, isTrue);
      expect(customerApi.restoredIds, <String>['customer-1']);
    });

    test('cascadeDelete calls cascadeDeleteCustomer and reports success', () async {
      final SyncJobResult result = await worker.processJob(
        jobFor(SyncOperation.cascadeDelete),
      );

      expect(result.success, isTrue);
      expect(customerApi.cascadeDeletedIds, <String>['customer-1']);
    });
  });

  group('DefaultSyncWorker collection operations', () {
    test(
      'a customer-only operation on a collection job is unsupported, not crashing',
      () async {
        final worker = DefaultSyncWorker(
          customerApiService: _RecordingCustomerApiService(),
          collectionApiService: _NoopCollectionApiService(),
          settingsApiService: _NoopSettingsApiService(),
          conflictResolver: const DefaultConflictResolver(),
          logger: const _SilentLogger(),
        );

        final SyncJobResult result = await worker.processJob(
          SyncJob(
            jobId: 'job-2',
            entityType: 'collection',
            entityId: 'collection-1',
            operation: SyncOperation.archive,
            payload: const <String, Object?>{},
            priority: SyncPriority.medium,
            createdAt: DateTime.utc(2026, 7, 28),
          ),
        );

        expect(result.success, isTrue);
        expect(result.status, SyncJobStatus.synced);
      },
    );
  });
}

final class _RecordingCustomerApiService implements CustomerApiService {
  final List<String> archivedIds = <String>[];
  final List<String> cascadeDeletedIds = <String>[];
  final List<String> restoredIds = <String>[];

  @override
  Future<void> archiveCustomer(String id) async {
    archivedIds.add(id);
  }

  @override
  Future<void> cascadeDeleteCustomer(String id) async {
    cascadeDeletedIds.add(id);
  }

  @override
  Future<Map<String, Object?>> createCustomer(
    Map<String, Object?> payload,
  ) async => <String, Object?>{};

  @override
  Future<void> deleteCustomer(String id) async {}

  @override
  Future<Map<String, Object?>?> getCustomerById(String id) async => null;

  @override
  Future<List<Map<String, Object?>>> getCustomers({
    int page = 1,
    int pageSize = 100,
    String? search,
  }) async => <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> restoreCustomer(String id) async {
    restoredIds.add(id);
    return <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> updateCustomer(
    String id,
    Map<String, Object?> payload,
  ) async => <String, Object?>{};
}

final class _NoopCollectionApiService implements CollectionApiService {
  @override
  Future<Map<String, Object?>> createCollection(
    Map<String, Object?> payload,
  ) async => <String, Object?>{};

  @override
  Future<void> deleteCollection(String id) async {}

  @override
  Future<Map<String, Object?>?> getCollectionById(String id) async => null;

  @override
  Future<List<Map<String, Object?>>> getCollections({
    int page = 1,
    int pageSize = 100,
    String? customerId,
    String? date,
  }) async => <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> recordPayment(
    String id,
    Map<String, Object?> payload,
  ) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateCollection(
    String id,
    Map<String, Object?> payload,
  ) async => <String, Object?>{};
}

final class _NoopSettingsApiService implements SettingsApiService {
  @override
  Future<Map<String, Object?>> getSettings() async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateBusinessProfile(
    Map<String, Object?> payload,
  ) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updatePreferences(
    Map<String, Object?> payload,
  ) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateProfile(
    Map<String, Object?> payload,
  ) async => <String, Object?>{};
}

final class _SilentLogger implements AppLogger {
  const _SilentLogger();

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}
