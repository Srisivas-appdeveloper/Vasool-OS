import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/api/business_user_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/features/users/data/datasources/business_user_local_data_source.dart';
import 'package:vasool_os/features/users/data/models/business_user_model.dart';
import 'package:vasool_os/features/users/data/repositories/business_user_repository_impl.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';

void main() {
  group('BusinessUserRepositoryImpl', () {
    late _MemoryBusinessUserSource local;
    late _FakeBusinessUserApiService api;
    late BusinessUserRepositoryImpl repository;

    setUp(() {
      local = _MemoryBusinessUserSource();
      api = _FakeBusinessUserApiService();
      repository = BusinessUserRepositoryImpl(
        local: local,
        api: api,
        logger: const _SilentLogger(),
      );
    });

    test('createUser calls the backend first, then caches the result locally', () async {
      final BusinessUser created = await repository.createUser(
        fullName: 'Kumar',
        username: 'kumar123',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );

      expect(api.usersById[created.id]?['username'], 'kumar123');
      expect((await local.getById(created.id))?.toDomain(), created);
    });

    test('createUser maps a backend username conflict to usernameTaken', () async {
      api.createError = const ConflictException();

      expect(
        () => repository.createUser(
          fullName: 'Kumar',
          username: 'kumar123',
          phone: '9876543210',
          password: 'Sup3r!Secret',
          role: UserRole.collector,
        ),
        throwsA(
          isA<BusinessUserFailure>().having(
            (BusinessUserFailure error) => error.type,
            'type',
            BusinessUserFailureType.usernameTaken,
          ),
        ),
      );
    });

    test('createUser maps a network failure to the network failure type', () async {
      api.createError = const NoInternetException();

      expect(
        () => repository.createUser(
          fullName: 'Kumar',
          username: 'kumar123',
          phone: '9876543210',
          password: 'Sup3r!Secret',
          role: UserRole.collector,
        ),
        throwsA(
          isA<BusinessUserFailure>().having(
            (BusinessUserFailure error) => error.type,
            'type',
            BusinessUserFailureType.network,
          ),
        ),
      );
    });

    test('updateUser calls the backend first, then caches the confirmed result', () async {
      final BusinessUser created = await repository.createUser(
        fullName: 'Kumar',
        username: 'kumar123',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );

      final BusinessUser updated = await repository.updateUser(
        created.copyWith(fullName: 'Renamed'),
      );

      expect(updated.fullName, 'Renamed');
      expect(api.usersById[created.id]?['fullName'], 'Renamed');
      expect((await local.getById(created.id))?.toDomain().fullName, 'Renamed');
    });

    test('updateUser maps a backend 404 to notFound', () async {
      api.updateError = const NotFoundException();

      expect(
        () => repository.updateUser(_user()),
        throwsA(
          isA<BusinessUserFailure>().having(
            (BusinessUserFailure error) => error.type,
            'type',
            BusinessUserFailureType.notFound,
          ),
        ),
      );
    });

    test('resetPassword calls the backend reset-password endpoint', () async {
      final BusinessUser created = await repository.createUser(
        fullName: 'Kumar',
        username: 'kumar123',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );

      await repository.resetPassword(
        userId: created.id,
        newPassword: 'New!Pass1',
      );

      expect(api.resetPasswordCalls[created.id], 'New!Pass1');
    });

    test('refreshFromBackend caches every user returned by the backend', () async {
      api.seed(id: 'remote-1', username: 'kumar123', fullName: 'Kumar');
      api.seed(id: 'remote-2', username: 'bala456', fullName: 'Bala');

      await repository.refreshFromBackend();

      final BusinessUserPage page = await repository.getUsers(
        const BusinessUserQuery(),
      );
      expect(page.total, 2);
    });

    test('findByUsername is case-insensitive', () async {
      final BusinessUser created = await repository.createUser(
        fullName: 'Kumar',
        username: 'Kumar123',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );

      final BusinessUser? found = await repository.findByUsername('kumar123');
      expect(found?.id, created.id);
    });

    test('isUsernameTaken excludes the given user id', () async {
      final BusinessUser created = await repository.createUser(
        fullName: 'Kumar',
        username: 'kumar123',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );

      expect(await repository.isUsernameTaken('kumar123'), isTrue);
      expect(
        await repository.isUsernameTaken(
          'kumar123',
          excludingUserId: created.id,
        ),
        isFalse,
      );
    });

    test('search is case-insensitive and pagination-ready', () async {
      await repository.createUser(
        fullName: 'Kumar',
        username: 'kumar123',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );
      await repository.createUser(
        fullName: 'Bala Kumar',
        username: 'bala456',
        phone: '9876543211',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );

      final BusinessUserPage page = await repository.getUsers(
        const BusinessUserQuery(searchTerm: 'bala', pageSize: 1),
      );

      expect(page.total, 1);
      expect(page.items.single.fullName, 'Bala Kumar');
      expect(page.hasMore, isFalse);
    });

    test('filters by role and status', () async {
      await repository.createUser(
        fullName: 'Admin',
        username: 'admin1',
        phone: '9876543210',
        password: 'Sup3r!Secret',
        role: UserRole.superAdmin,
      );
      await repository.createUser(
        fullName: 'Collector',
        username: 'collector1',
        phone: '9876543211',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );
      final BusinessUser inactive = await repository.createUser(
        fullName: 'Inactive',
        username: 'inactive1',
        phone: '9876543212',
        password: 'Sup3r!Secret',
        role: UserRole.collector,
      );
      await repository.updateUser(
        inactive.copyWith(status: UserAccountStatus.inactive),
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

/// Stands in for the backend: `usersById` holds the camelCase JSON shape the
/// real `UserResponse` schema returns, matching `BusinessUser.fromJson`.
final class _FakeBusinessUserApiService implements BusinessUserApiService {
  final Map<String, Map<String, Object?>> usersById = <String, Map<String, Object?>>{};
  final Map<String, String> resetPasswordCalls = <String, String>{};
  Object? createError;
  Object? updateError;
  int _nextId = 0;

  void seed({required String id, required String username, required String fullName}) {
    usersById[id] = _json(
      id: id,
      fullName: fullName,
      username: username,
      phone: '9876543210',
      role: 'collector',
      status: 'active',
    );
  }

  @override
  Future<Map<String, Object?>> createUser(Map<String, Object?> payload) async {
    if (createError case final Object error) {
      throw error;
    }
    final String id = 'backend-${_nextId++}';
    final Map<String, Object?> json = _json(
      id: id,
      fullName: payload['full_name'] as String,
      username: payload['username'] as String,
      phone: payload['phone'] as String,
      role: payload['role'] as String,
      status: 'active',
      email: payload['email'] as String?,
    );
    usersById[id] = json;
    return json;
  }

  @override
  Future<List<Map<String, Object?>>> getUsers() async => usersById.values.toList();

  @override
  Future<Map<String, Object?>> resetPassword(
    String id,
    Map<String, Object?> payload,
  ) async {
    final Map<String, Object?>? existing = usersById[id];
    if (existing == null) {
      throw const NotFoundException();
    }
    resetPasswordCalls[id] = payload['new_password'] as String;
    return existing;
  }

  @override
  Future<Map<String, Object?>> updateUser(
    String id,
    Map<String, Object?> payload,
  ) async {
    if (updateError case final Object error) {
      throw error;
    }
    final Map<String, Object?>? existing = usersById[id];
    if (existing == null) {
      throw const NotFoundException();
    }
    final Map<String, Object?> updated = <String, Object?>{
      ...existing,
      'fullName': payload['full_name'] ?? existing['fullName'],
      'phone': payload['phone'] ?? existing['phone'],
      'email': payload['email'],
      'role': payload['role'] ?? existing['role'],
      'status': payload['status'] ?? existing['status'],
    };
    usersById[id] = updated;
    return updated;
  }

  Map<String, Object?> _json({
    required String id,
    required String fullName,
    required String username,
    required String phone,
    required String role,
    required String status,
    String? email,
  }) {
    final String now = DateTime.utc(2026, 7, 24).toIso8601String();
    return <String, Object?>{
      'id': id,
      'businessId': 'business-1',
      'fullName': fullName,
      'username': username,
      'phone': phone,
      'email': email,
      'role': role,
      'status': status,
      'createdAt': now,
      'updatedAt': now,
    };
  }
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
