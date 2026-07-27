import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/user_password_service.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/features/authentication/data/data_sources/local_authentication_data_source.dart';
import 'package:vasool_os/features/authentication/data/models/authentication_models.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_query.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/repositories/business_user_repository.dart';

void main() {
  late _InMemorySecureStorageService storage;
  late DefaultUserPasswordService passwordService;
  late _FakeBusinessUserRepository users;
  late _FakeSettingsRepository settings;
  late _FakeAuditLogger auditLogger;
  late LocalAuthenticationDataSource dataSource;

  final BusinessUser activeUser = BusinessUser(
    id: 'owner-1',
    businessId: 'biz-1',
    fullName: 'Kumar',
    username: 'owner',
    phone: '9876543210',
    role: UserRole.superAdmin,
    status: UserAccountStatus.active,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  );

  setUp(() {
    storage = _InMemorySecureStorageService();
    passwordService = DefaultUserPasswordService(storage);
    users = _FakeBusinessUserRepository();
    settings = _FakeSettingsRepository();
    auditLogger = _FakeAuditLogger();
    dataSource = LocalAuthenticationDataSource(
      users,
      passwordService,
      settings,
      _Uuid(),
      auditLogger,
    );
    settings.business = BusinessProfile.defaultProfile.copyWith(
      id: 'biz-1',
      businessName: 'Test Traders',
    );
  });

  test('login succeeds with the registered username and password', () async {
    users.usersById[activeUser.id] = activeUser;
    await passwordService.register(userId: activeUser.id, password: 'Sup3r!Secret');

    final AuthenticationResponseModel response = await dataSource.login(
      const LoginRequestModel(
        identifier: 'owner',
        password: 'Sup3r!Secret',
        deviceId: 'device-1',
      ),
    );

    expect(response.user.id, 'owner-1');
    expect(response.user.displayName, 'Kumar');
    expect(response.user.businessId, 'biz-1');
    expect(response.user.roles, <String>['superAdmin']);
    expect(response.tokens.accessToken, isNotEmpty);
    expect(response.tokens.refreshToken, isNotEmpty);
    expect(
      response.tokens.accessTokenExpiresAt.isAfter(DateTime.now().toUtc()),
      isTrue,
    );
    expect(response.tokens.businessId, 'biz-1');
    expect(
      auditLogger.events.any(
        (AuditEvent event) => event.eventType == AuditEventType.loginSuccess,
      ),
      isTrue,
    );
  });

  test('login throws invalidCredentials for a wrong password', () async {
    users.usersById[activeUser.id] = activeUser;
    await passwordService.register(userId: activeUser.id, password: 'Sup3r!Secret');

    expect(
      () => dataSource.login(
        const LoginRequestModel(
          identifier: 'owner',
          password: 'wrong',
          deviceId: 'device-1',
        ),
      ),
      throwsA(
        isA<AuthFailure>().having(
          (AuthFailure error) => error.type,
          'type',
          AuthFailureType.invalidCredentials,
        ),
      ),
    );
  });

  test('login throws invalidCredentials before any registration', () async {
    expect(
      () => dataSource.login(
        const LoginRequestModel(
          identifier: 'owner',
          password: 'anything',
          deviceId: 'device-1',
        ),
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('login rejects a deactivated user even with the correct password', () async {
    final BusinessUser inactiveUser = activeUser.copyWith(
      status: UserAccountStatus.inactive,
    );
    users.usersById[inactiveUser.id] = inactiveUser;
    await passwordService.register(userId: inactiveUser.id, password: 'Sup3r!Secret');

    expect(
      () => dataSource.login(
        const LoginRequestModel(
          identifier: 'owner',
          password: 'Sup3r!Secret',
          deviceId: 'device-1',
        ),
      ),
      throwsA(isA<AuthFailure>()),
    );
  });

  test('logout does not throw (nothing server-side to revoke)', () async {
    await dataSource.logout(
      const RefreshTokenRequestModel(
        refreshToken: 'r',
        deviceId: 'device-1',
      ),
    );
  });

  test('refresh issues a fresh, non-empty token pair', () async {
    final SessionTokensModel tokens = await dataSource.refresh(
      const RefreshTokenRequestModel(refreshToken: 'r', deviceId: 'device-1'),
    );

    expect(tokens.accessToken, isNotEmpty);
    expect(tokens.refreshToken, isNotEmpty);
  });
}

final class _FakeBusinessUserRepository implements BusinessUserRepository {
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

final class _FakeAuditLogger implements AuditLogger {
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

final class _FakeSettingsRepository implements SettingsRepository {
  BusinessProfile business = BusinessProfile.defaultProfile;
  UserProfile owner = UserProfile.defaultProfile;

  @override
  Future<AboutInfo> getAboutInfo() async => AboutInfo.defaultInfo;

  @override
  Future<BackupInfo> getBackupInfo() async => BackupInfo.defaultInfo;

  @override
  Future<BusinessProfile> getBusinessProfile() async => business;

  @override
  Future<List<FaqItem>> getFaqItems() async => const <FaqItem>[];

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      NotificationSettings.defaultSettings;

  @override
  Future<SecuritySettings> getSecuritySettings() async =>
      SecuritySettings.defaultSettings;

  @override
  Future<UserProfile> getUserProfile() async => owner;

  @override
  Future<String> exportLocalBackup() async => '{}';

  @override
  Future<void> restoreLocalBackup(String jsonPayload) async {}

  @override
  Future<void> updateBusinessProfile(BusinessProfile profile) async {
    business = profile;
  }

  @override
  Future<void> updateNotificationSettings(NotificationSettings settings) async {}

  @override
  Future<void> updateSecuritySettings(SecuritySettings settings) async {}

  @override
  Future<void> updateUserProfile(UserProfile profile) async {
    owner = profile;
  }
}

final class _InMemorySecureStorageService implements SecureStorageService {
  final Map<String, String> _storage = <String, String>{};

  @override
  Future<void> delete(String key) async => _storage.remove(key);

  @override
  Future<void> deleteAll() async => _storage.clear();

  @override
  Future<String?> read(String key) async => _storage[key];

  @override
  Future<void> write(String key, String value) async => _storage[key] = value;
}

final class _Uuid implements UuidGenerator {
  int _value = 0;

  @override
  String generate() =>
      'uuid-${(_value++).toString().padLeft(6, '0')}';
}
