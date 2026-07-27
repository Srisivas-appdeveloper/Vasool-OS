import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
import 'package:vasool_os/core/security/user_password_service.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';
import 'package:vasool_os/features/users/domain/usecases/change_user_role.dart';
import 'package:vasool_os/features/users/domain/usecases/create_user.dart';
import 'package:vasool_os/features/users/domain/usecases/deactivate_user.dart';
import 'package:vasool_os/features/users/domain/usecases/reset_user_mpin.dart';
import 'package:vasool_os/features/users/domain/usecases/reset_user_password.dart';
import 'package:vasool_os/features/users/domain/usecases/update_user.dart';

void main() {
  late _MemoryBusinessUserRepository repository;
  late _FakeUserPasswordService passwordService;
  late _FakeMpinService mpinService;
  late _RecordingAuditLogger auditLogger;
  late _SequenceUuid uuid;

  setUp(() {
    repository = _MemoryBusinessUserRepository();
    passwordService = _FakeUserPasswordService();
    mpinService = _FakeMpinService();
    auditLogger = _RecordingAuditLogger();
    uuid = _SequenceUuid();
  });

  group('CreateUser', () {
    test('creates the profile plus password and MPIN credentials', () async {
      final CreateUser createUser = CreateUser(
        repository: repository,
        passwordService: passwordService,
        mpinService: mpinService,
        uuidGenerator: uuid,
        auditLogger: auditLogger,
      );

      final BusinessUser created = await createUser.call(
        const CreateUserInput(
          businessId: 'business-1',
          fullName: 'Bala',
          username: 'bala123',
          phone: '9876543210',
          password: 'Sup3r!Secret',
          mpin: '1234',
          role: UserRole.collector,
        ),
        actorId: 'admin-1',
      );

      expect(repository.usersById[created.id], isNotNull);
      expect(
        await passwordService.verifyPassword(
          userId: created.id,
          password: 'Sup3r!Secret',
        ),
        isTrue,
      );
      expect(await mpinService.validateMpin(created.id, '1234'), isTrue);
      expect(
        auditLogger.events.single.eventType,
        AuditEventType.adminAction,
      );
    });

    test('rejects a username that is already taken', () async {
      final CreateUser createUser = CreateUser(
        repository: repository,
        passwordService: passwordService,
        mpinService: mpinService,
        uuidGenerator: uuid,
        auditLogger: auditLogger,
      );
      await createUser.call(
        const CreateUserInput(
          businessId: 'business-1',
          fullName: 'Bala',
          username: 'bala123',
          phone: '9876543210',
          password: 'Sup3r!Secret',
          mpin: '1234',
          role: UserRole.collector,
        ),
        actorId: 'admin-1',
      );

      expect(
        () => createUser.call(
          const CreateUserInput(
            businessId: 'business-1',
            fullName: 'Duplicate',
            username: 'bala123',
            phone: '9876543211',
            password: 'AnotherPass1!',
            mpin: '4321',
            role: UserRole.manager,
          ),
          actorId: 'admin-1',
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
  });

  test('UpdateUser overwrites profile fields for an existing user', () async {
    final BusinessUser existing = await repository.saveUser(_user());
    final UpdateUser updateUser = UpdateUser(
      repository: repository,
      uuidGenerator: uuid,
      auditLogger: auditLogger,
    );

    final BusinessUser updated = await updateUser.call(
      UpdateUserInput(
        userId: existing.id,
        fullName: 'Renamed',
        phone: '9000000000',
      ),
      actorId: 'admin-1',
    );

    expect(updated.fullName, 'Renamed');
    expect(updated.phone, '9000000000');
  });

  test('DeactivateUser flips status and can be reversed', () async {
    final BusinessUser existing = await repository.saveUser(_user());
    final DeactivateUser deactivateUser = DeactivateUser(
      repository: repository,
      uuidGenerator: uuid,
      auditLogger: auditLogger,
    );

    final BusinessUser deactivated = await deactivateUser.call(
      existing.id,
      active: false,
      actorId: 'admin-1',
    );
    expect(deactivated.isActive, isFalse);

    final BusinessUser reactivated = await deactivateUser.call(
      existing.id,
      active: true,
      actorId: 'admin-1',
    );
    expect(reactivated.isActive, isTrue);
  });

  test('ChangeUserRole updates the role', () async {
    final BusinessUser existing = await repository.saveUser(_user());
    final ChangeUserRole changeUserRole = ChangeUserRole(
      repository: repository,
      uuidGenerator: uuid,
      auditLogger: auditLogger,
    );

    final BusinessUser updated = await changeUserRole.call(
      existing.id,
      newRole: UserRole.manager,
      actorId: 'admin-1',
    );

    expect(updated.role, UserRole.manager);
  });

  test('ResetUserPassword replaces the stored password', () async {
    final BusinessUser existing = await repository.saveUser(_user());
    await passwordService.register(userId: existing.id, password: 'Old!Pass1');

    final ResetUserPassword resetUserPassword = ResetUserPassword(
      repository: repository,
      passwordService: passwordService,
      uuidGenerator: uuid,
      auditLogger: auditLogger,
    );
    await resetUserPassword.call(
      existing.id,
      newPassword: 'New!Pass1',
      actorId: 'admin-1',
    );

    expect(
      await passwordService.verifyPassword(
        userId: existing.id,
        password: 'Old!Pass1',
      ),
      isFalse,
    );
    expect(
      await passwordService.verifyPassword(
        userId: existing.id,
        password: 'New!Pass1',
      ),
      isTrue,
    );
  });

  test('ResetUserMpin replaces the stored MPIN', () async {
    final BusinessUser existing = await repository.saveUser(_user());
    await mpinService.createMpin(existing.id, '1111');

    final ResetUserMpin resetUserMpin = ResetUserMpin(
      repository: repository,
      mpinService: mpinService,
      uuidGenerator: uuid,
      auditLogger: auditLogger,
    );
    await resetUserMpin.call(
      existing.id,
      newPin: '2222',
      actorId: 'admin-1',
    );

    expect(await mpinService.validateMpin(existing.id, '1111'), isFalse);
    expect(await mpinService.validateMpin(existing.id, '2222'), isTrue);
  });
}

BusinessUser _user({String id = 'user-1', String username = 'kumar123'}) =>
    BusinessUser(
      id: id,
      businessId: 'business-1',
      fullName: 'Kumar',
      username: username,
      phone: '9876543210',
      role: UserRole.collector,
      status: UserAccountStatus.active,
      createdAt: DateTime.utc(2026, 7, 24),
      updatedAt: DateTime.utc(2026, 7, 24),
    );

final class _MemoryBusinessUserRepository implements BusinessUserRepository {
  final Map<String, BusinessUser> usersById = <String, BusinessUser>{};

  @override
  Future<BusinessUser?> findByUsername(String username) async {
    for (final BusinessUser user in usersById.values) {
      if (user.username.toLowerCase() == username.trim().toLowerCase()) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<BusinessUser?> getUser(String userId) async => usersById[userId];

  @override
  Future<BusinessUserPage> getUsers(BusinessUserQuery query) async =>
      BusinessUserPage(
        items: usersById.values.toList(growable: false),
        total: usersById.length,
        page: query.page,
        pageSize: query.pageSize,
      );

  @override
  Future<bool> isUsernameTaken(String username, {String? excludingUserId}) async {
    final BusinessUser? existing = await findByUsername(username);
    return existing != null && existing.id != excludingUserId;
  }

  @override
  Future<BusinessUser> saveUser(BusinessUser user) async {
    usersById[user.id] = user;
    return user;
  }
}

final class _FakeUserPasswordService implements UserPasswordService {
  final Map<String, String> _passwords = <String, String>{};

  @override
  Future<bool> isRegistered(String userId) async =>
      _passwords.containsKey(userId);

  @override
  Future<void> register({
    required String userId,
    required String password,
  }) async {
    _passwords[userId] = password;
  }

  @override
  Future<void> removePassword(String userId) async {
    _passwords.remove(userId);
  }

  @override
  Future<bool> verifyPassword({
    required String userId,
    required String password,
  }) async => _passwords[userId] == password;
}

final class _FakeMpinService implements MpinService {
  final Map<String, String> _pins = <String, String>{};

  @override
  Future<bool> changeMpin({
    required String userId,
    required String oldPin,
    required String newPin,
  }) async {
    if (_pins[userId] != oldPin) return false;
    _pins[userId] = newPin;
    return true;
  }

  @override
  Future<bool> createMpin(String userId, String pin) async {
    _pins[userId] = pin;
    return true;
  }

  @override
  int failedAttempts(String userId) => 0;

  @override
  Future<bool> isLockedOut(String userId) async => false;

  @override
  Future<bool> isMpinSet(String userId) async => _pins.containsKey(userId);

  @override
  Future<bool> removeMpin(String userId, String pin) async {
    if (_pins[userId] != pin) return false;
    _pins.remove(userId);
    return true;
  }

  @override
  int remainingLockoutSeconds(String userId) => 0;

  @override
  Future<bool> validateMpin(String userId, String pin) async =>
      _pins[userId] == pin;
}

final class _RecordingAuditLogger implements AuditLogger {
  final List<AuditEvent> events = <AuditEvent>[];

  @override
  Future<void> clearLogs() async => events.clear();

  @override
  Future<List<AuditEvent>> getAuditLogs({
    AuditEventType? type,
    String? actorId,
  }) async => events;

  @override
  Future<void> logEvent(AuditEvent event) async => events.add(event);
}

final class _SequenceUuid implements UuidGenerator {
  int _next = 0;

  @override
  String generate() => 'id-${_next++}';
}
