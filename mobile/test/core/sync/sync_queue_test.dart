import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';

class InMemorySyncQueue implements SyncQueue {
  final Map<String, SyncJob> _storage = <String, SyncJob>{};

  @override
  Future<void> enqueue(SyncJob job) async => _storage[job.jobId] = job;

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async {
    final List<SyncJob> jobs = _storage.values
        .where((j) => j.status == SyncJobStatus.pending || j.status == SyncJobStatus.syncing)
        .where((j) => priority == null || j.priority == priority)
        .toList()
      ..sort((a, b) {
        final int pComp = a.priority.index.compareTo(b.priority.index);
        if (pComp != 0) return pComp;
        return a.createdAt.compareTo(b.createdAt);
      });
    return jobs.take(limit).toList();
  }

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async {
    final List<SyncJob> jobs = _storage.values
        .where((j) => j.status == SyncJobStatus.failed || j.status == SyncJobStatus.conflict)
        .toList();
    return jobs.take(limit).toList();
  }

  @override
  Future<void> updateJob(SyncJob job) async => _storage[job.jobId] = job;

  @override
  Future<void> removeJob(String jobId) async => _storage.remove(jobId);

  @override
  Future<void> clearAll() async => _storage.clear();

  @override
  Stream<int> watchPendingCount() async* {
    yield _storage.values
        .where((j) => j.status == SyncJobStatus.pending || j.status == SyncJobStatus.syncing)
        .length;
  }

  @override
  Stream<int> watchFailedCount() async* {
    yield _storage.values
        .where((j) => j.status == SyncJobStatus.failed || j.status == SyncJobStatus.conflict)
        .length;
  }
}

void main() {
  group('SyncQueue Priority and Batch Fetching', () {
    late InMemorySyncQueue queue;

    setUp(() {
      queue = InMemorySyncQueue();
    });

    test('orders jobs by Priority (high > medium > low) and then createdAt timestamp', () async {
      final now = DateTime.now().toUtc();
      final lowJob = SyncJob(
        jobId: 'job_low',
        entityType: 'reports',
        entityId: 'rep_1',
        operation: SyncOperation.create,
        payload: const <String, Object?>{},
        priority: SyncPriority.low,
        createdAt: now.subtract(const Duration(minutes: 10)),
      );
      final highJob = SyncJob(
        jobId: 'job_high',
        entityType: 'payment',
        entityId: 'pay_1',
        operation: SyncOperation.create,
        payload: const <String, Object?>{},
        priority: SyncPriority.high,
        createdAt: now,
      );
      final medJob = SyncJob(
        jobId: 'job_med',
        entityType: 'customer',
        entityId: 'cust_1',
        operation: SyncOperation.create,
        payload: const <String, Object?>{},
        priority: SyncPriority.medium,
        createdAt: now.subtract(const Duration(minutes: 5)),
      );

      await queue.enqueue(lowJob);
      await queue.enqueue(highJob);
      await queue.enqueue(medJob);

      final pending = await queue.pending();
      expect(pending.length, equals(3));
      expect(pending[0].jobId, equals('job_high'));
      expect(pending[1].jobId, equals('job_med'));
      expect(pending[2].jobId, equals('job_low'));
    });

    test('removes and updates job status idempotently', () async {
      final job = SyncJob(
        jobId: 'job_1',
        entityType: 'customer',
        entityId: 'c1',
        operation: SyncOperation.create,
        payload: const <String, Object?>{'name': 'Rajesh'},
        priority: SyncPriority.medium,
        createdAt: DateTime.now().toUtc(),
      );

      await queue.enqueue(job);
      var pending = await queue.pending();
      expect(pending.length, equals(1));

      final updated = job.copyWith(status: SyncJobStatus.synced);
      await queue.updateJob(updated);
      pending = await queue.pending();
      expect(pending.length, equals(0));

      await queue.removeJob('job_1');
      final failed = await queue.failed();
      expect(failed.length, equals(0));
    });
  });
}
