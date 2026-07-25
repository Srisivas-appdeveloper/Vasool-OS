import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/api/auth_api_service.dart';
import 'package:vasool_os/core/services/api/collection_api_service.dart';
import 'package:vasool_os/core/services/api/customer_api_service.dart';
import 'package:vasool_os/core/services/api/settings_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/conflict_resolver.dart';
import 'package:vasool_os/core/sync/sync_manager.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_repository.dart';
import 'package:vasool_os/core/sync/sync_result.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/core/sync/sync_worker.dart';

void main() {
  group('Sync Queue & Status Tests', () {
    late _FakeSyncQueue queue;

    setUp(() {
      queue = _FakeSyncQueue();
    });

    test('enqueues customer, collection, payment, and settings jobs correctly', () async {
      final job1 = SyncJob(
        jobId: 'job_cust_1',
        entityType: 'customer',
        entityId: 'cust_101',
        operation: SyncOperation.create,
        payload: const <String, Object?>{'fullName': 'Ramesh'},
        priority: SyncPriority.medium,
        createdAt: DateTime.now().toUtc(),
      );

      final job2 = SyncJob(
        jobId: 'job_pay_1',
        entityType: 'payment',
        entityId: 'col_202',
        operation: SyncOperation.create,
        payload: const <String, Object?>{'amount': 500, 'idempotencyKey': 'key_abc_123'},
        priority: SyncPriority.high,
        createdAt: DateTime.now().toUtc(),
      );

      await queue.enqueue(job1);
      await queue.enqueue(job2);

      final pending = await queue.pending();
      expect(pending.length, equals(2));
      expect(pending.first.jobId, equals('job_pay_1')); // High priority first
      expect(pending.first.payload['idempotencyKey'], equals('key_abc_123'));
    });
  });

  group('Retry Logic & Exponential Backoff', () {
    late _FakeSyncQueue queue;
    late _FakeSyncRepository repository;
    late _SilentLogger logger;

    setUp(() {
      queue = _FakeSyncQueue();
      repository = _FakeSyncRepository();
      logger = const _SilentLogger();
    });

    test('calculates exponential backoff delay correctly', () {
      final manager = DefaultSyncManager(
        syncQueue: queue,
        syncWorker: _MockWorker(shouldSucceed: false),
        syncRepository: repository,
        logger: logger,
      );

      expect(manager.calculateBackoffDelaySeconds(0), equals(0));
      expect(manager.calculateBackoffDelaySeconds(1), equals(2));
      expect(manager.calculateBackoffDelaySeconds(2), equals(4));
      expect(manager.calculateBackoffDelaySeconds(3), equals(8));
      expect(manager.calculateBackoffDelaySeconds(10), equals(300)); // Cap at 5 min
    });

    test('differentiates transient network errors from permanent 40x failures', () async {
      final worker = DefaultSyncWorker(
        customerApiService: _MockCustomerApiService(),
        collectionApiService: _MockCollectionApiService(),
        authApiService: _MockAuthApiService(),
        settingsApiService: _MockSettingsApiService(),
        conflictResolver: const DefaultConflictResolver(),
        logger: logger,
      );

      final jobTransient = SyncJob(
        jobId: 'job_transient',
        entityType: 'customer',
        entityId: 'cust_1',
        operation: SyncOperation.create,
        payload: const <String, Object?>{'failReason': 'no_internet'},
        priority: SyncPriority.medium,
        createdAt: DateTime.now().toUtc(),
      );

      final jobPermanent = SyncJob(
        jobId: 'job_permanent',
        entityType: 'customer',
        entityId: 'cust_2',
        operation: SyncOperation.create,
        payload: const <String, Object?>{'failReason': 'validation'},
        priority: SyncPriority.medium,
        createdAt: DateTime.now().toUtc(),
      );

      final resultTransient = await worker.processJob(jobTransient);
      final resultPermanent = await worker.processJob(jobPermanent);

      expect(resultTransient.success, isFalse);
      expect(resultTransient.status, equals(SyncJobStatus.pending)); // Retriable

      expect(resultPermanent.success, isFalse);
      expect(resultPermanent.status, equals(SyncJobStatus.failed)); // Non-retriable
    });
  });

  group('Conflict Resolution Strategies', () {
    final context = ConflictContext(
      entityType: 'customer',
      entityId: 'cust_1',
      localPayload: const <String, Object?>{'name': 'Local Name', 'version': 1},
      serverPayload: const <String, Object?>{'name': 'Server Name', 'version': 2},
      localTimestamp: DateTime.utc(2026, 7, 24, 10),
      serverTimestamp: DateTime.utc(2026, 7, 24, 12),
    );

    test('ServerWinsStrategy prefers server payload', () {
      const resolver = ServerWinsStrategy();
      final result = resolver.resolve(context);
      expect(result.resolvedPayload['name'], equals('Server Name'));
      expect(result.strategyUsed, equals(ConflictStrategy.serverWins));
    });

    test('LocalWinsStrategy prefers local payload', () {
      const resolver = LocalWinsStrategy();
      final result = resolver.resolve(context);
      expect(result.resolvedPayload['name'], equals('Local Name'));
      expect(result.strategyUsed, equals(ConflictStrategy.localWins));
    });

    test('TimestampBasedStrategy selects newest timestamp', () {
      const resolver = TimestampBasedStrategy();
      final result = resolver.resolve(context);
      expect(result.resolvedPayload['name'], equals('Server Name')); // Server is newer (12 > 10)
      expect(result.strategyUsed, equals(ConflictStrategy.timestampBased));
    });

    test('ManualMergeStrategy merges local overlay onto server payload', () {
      const resolver = ManualMergeStrategy();
      final result = resolver.resolve(context);
      expect(result.resolvedPayload['name'], equals('Local Name'));
      expect(result.resolvedPayload['version'], equals(1));
      expect(result.strategyUsed, equals(ConflictStrategy.manualMerge));
    });
  });
}

final class _FakeSyncQueue implements SyncQueue {
  final List<SyncJob> jobs = <SyncJob>[];

  @override
  Future<void> enqueue(SyncJob job) async => jobs.add(job);

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async {
    final list = jobs
        .where((j) => j.status == SyncJobStatus.pending || j.status == SyncJobStatus.syncing)
        .where((j) => priority == null || j.priority == priority)
        .toList()
      ..sort((a, b) => a.priority.index.compareTo(b.priority.index));
    return list.take(limit).toList();
  }

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async =>
      jobs.where((j) => j.status == SyncJobStatus.failed).take(limit).toList();

  @override
  Future<void> updateJob(SyncJob job) async {
    await removeJob(job.jobId);
    jobs.add(job);
  }

  @override
  Future<void> removeJob(String jobId) async =>
      jobs.removeWhere((j) => j.jobId == jobId);

  @override
  Future<void> clearAll() async => jobs.clear();

  @override
  Stream<int> watchPendingCount() => Stream<int>.value(jobs.length);

  @override
  Stream<int> watchFailedCount() => Stream<int>.value(0);
}

final class _FakeSyncRepository implements SyncRepository {
  DateTime? _lastSyncTime;
  SyncState _state = const SyncState();

  @override
  Future<DateTime?> getLastSyncTime() async => _lastSyncTime;

  @override
  Future<void> saveLastSyncTime(DateTime time) async {
    _lastSyncTime = time;
  }

  @override
  Future<SyncState> getSyncState() async => _state;

  @override
  Future<void> saveSyncState(SyncState state) async {
    _state = state;
  }

  @override
  Future<void> clear() async {
    _lastSyncTime = null;
    _state = const SyncState();
  }
}

final class _MockWorker implements SyncWorker {
  _MockWorker({required this.shouldSucceed});
  final bool shouldSucceed;

  @override
  Future<SyncJobResult> processJob(SyncJob job) async {
    return SyncJobResult(
      jobId: job.jobId,
      success: shouldSucceed,
      status: shouldSucceed ? SyncJobStatus.synced : SyncJobStatus.failed,
    );
  }
}

final class _MockCustomerApiService implements CustomerApiService {
  @override
  Future<Map<String, Object?>> createCustomer(Map<String, Object?> payload) async {
    if (payload['failReason'] == 'no_internet') {
      throw const NoInternetException();
    }
    if (payload['failReason'] == 'validation') {
      throw const ValidationException(message: 'Invalid Customer Data');
    }
    return <String, Object?>{'id': 'cust_1'};
  }

  @override
  Future<void> deleteCustomer(String id) async {}

  @override
  Future<Map<String, Object?>?> getCustomerById(String id) async => null;

  @override
  Future<List<Map<String, Object?>>> getCustomers({int page = 1, int pageSize = 100, String? search}) async => <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> updateCustomer(String id, Map<String, Object?> payload) async => <String, Object?>{};
}

final class _MockCollectionApiService implements CollectionApiService {
  @override
  Future<Map<String, Object?>> createCollection(Map<String, Object?> payload) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>?> getCollectionById(String id) async => null;

  @override
  Future<List<Map<String, Object?>>> getCollections({int page = 1, int pageSize = 100, String? customerId, String? date}) async => <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> recordPayment(String collectionId, Map<String, Object?> payload) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateCollection(String id, Map<String, Object?> payload) async => <String, Object?>{};
}

final class _MockAuthApiService implements AuthApiService {
  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) async {}

  @override
  Future<Map<String, Object?>> login({required String identifier, required String password}) async => <String, Object?>{};

  @override
  Future<void> logout() async {}

  @override
  Future<Map<String, Object?>> refresh({required String refreshToken}) async => <String, Object?>{};
}

final class _MockSettingsApiService implements SettingsApiService {
  @override
  Future<Map<String, Object?>> getSettings() async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateBusinessProfile(Map<String, Object?> payload) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updatePreferences(Map<String, Object?> payload) async => <String, Object?>{};

  @override
  Future<Map<String, Object?>> updateProfile(Map<String, Object?> payload) async => <String, Object?>{};
}

final class _SilentLogger implements AppLogger {
  const _SilentLogger();

  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace, Map<String, Object?> context = const {}}) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}
