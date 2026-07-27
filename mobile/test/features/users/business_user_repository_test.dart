import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/data/datasources/business_user_local_data_source.dart';
import 'package:vasool_os/features/users/data/models/business_user_model.dart';
import 'package:vasool_os/features/users/data/repositories/business_user_repository_impl.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

void main() {
  group('BusinessUserRepositoryImpl', () {
    late _MemoryBusinessUserSource local;
    late _MemorySyncQueue queue;
    late BusinessUserRepositoryImpl repository;

    setUp(() {
      local = _MemoryBusinessUserSource();
      queue = _MemorySyncQueue();
      repository = BusinessUserRepositoryImpl(
        local: local,
        syncQueue: queue,
        logger: const _SilentLogger(),
        uuidGenerator: _SequenceUuid(),
        clock: () => DateTime.utc(2026, 7, 24, 12),
      );
    });

    test('save persists locally and queues a create mutation', () async {
      final BusinessUser saved = await repository.saveUser(_user());

      expect((await local.getById(saved.id))?.toDomain(), saved);
      expect(queue.items.single.operation, SyncOperation.create);
      expect(queue.items.single.entityId, saved.id);
    });

    test('save queues an update mutation for an existing user', () async {
      final BusinessUser saved = await repository.saveUser(_user());
      await repository.saveUser(saved.copyWith(fullName: 'Renamed'));

      expect(queue.items.last.operation, SyncOperation.update);
    });

    test('findByUsername is case-insensitive', () async {
      await repository.saveUser(_user(username: 'Kumar123'));

      final BusinessUser? found = await repository.findByUsername('kumar123');
      expect(found, isNotNull);
      expect(found!.username, 'Kumar123');
    });

    test('isUsernameTaken excludes the given user id', () async {
      final BusinessUser saved = await repository.saveUser(_user());

      expect(await repository.isUsernameTaken('kumar123'), isTrue);
      expect(
        await repository.isUsernameTaken('kumar123', excludingUserId: saved.id),
        isFalse,
      );
    });

    test('search is case-insensitive and pagination-ready', () async {
      await repository.saveUser(_user());
      await repository.saveUser(
        _user(id: 'user-2', username: 'bala456', name: 'Bala Kumar'),
      );

      final BusinessUserPage page = await repository.getUsers(
        const BusinessUserQuery(searchTerm: 'bala', pageSize: 1),
      );

      expect(page.total, 1);
      expect(page.items.single.fullName, 'Bala Kumar');
      expect(page.hasMore, isFalse);
    });

    test('filters by role and status', () async {
      await repository.saveUser(_user(role: UserRole.superAdmin));
      await repository.saveUser(
        _user(id: 'user-2', username: 'collector1'),
      );
      await repository.saveUser(
        _user(
          id: 'user-3',
          username: 'inactive1',
          status: UserAccountStatus.inactive,
        ),
      );

      final BusinessUserPage page = await repository.getUsers(
        const BusinessUserQuery(
          filter: BusinessUserFilter(
            roles: <UserRole>{UserRole.collector},
            statuses: <UserAccountStatus>{UserAccountStatus.active},
          ),
        ),
      );

      expect(page.items, hasLength(1));
      expect(page.items.single.username, 'collector1');
    });
  });
}

BusinessUser _user({
  String id = 'user-1',
  String username = 'kumar123',
  String name = 'Kumar',
  UserRole role = UserRole.collector,
  UserAccountStatus status = UserAccountStatus.active,
}) => BusinessUser(
  id: id,
  businessId: 'business-1',
  fullName: name,
  username: username,
  phone: '9876543210',
  role: role,
  status: status,
  createdAt: DateTime.utc(2026, 7, 24),
  updatedAt: DateTime.utc(2026, 7, 24),
);

final class _MemoryBusinessUserSource implements BusinessUserLocalDataSource {
  final Map<String, BusinessUserModel> values = <String, BusinessUserModel>{};

  @override
  Future<List<BusinessUserModel>> getAll() async => values.values.toList();

  @override
  Future<BusinessUserModel?> getById(String userId) async => values[userId];

  @override
  Future<void> put(BusinessUserModel user) async {
    values[user.user.id] = user;
  }
}

final class _MemorySyncQueue implements SyncQueue {
  final List<SyncJob> items = <SyncJob>[];

  @override
  Future<void> enqueue(SyncJob job) async => items.add(job);

  @override
  Future<List<SyncJob>> pending({int limit = 50, SyncPriority? priority}) async =>
      items.take(limit).toList();

  @override
  Future<List<SyncJob>> failed({int limit = 50}) async => <SyncJob>[];

  @override
  Future<void> updateJob(SyncJob job) async {
    await removeJob(job.jobId);
    items.add(job);
  }

  @override
  Future<void> removeJob(String jobId) async =>
      items.removeWhere((SyncJob item) => item.jobId == jobId);

  @override
  Future<void> clearAll() async => items.clear();

  @override
  Stream<int> watchPendingCount() => Stream<int>.value(items.length);

  @override
  Stream<int> watchFailedCount() => Stream<int>.value(0);
}

final class _SequenceUuid implements UuidGenerator {
  int _next = 0;

  @override
  String generate() => 'job-${_next++}';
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
