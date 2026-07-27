import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/audit/audit_event.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
import 'package:vasool_os/core/security/user_password_service.dart';
import 'package:vasool_os/core/services/app_metadata_service.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/features/customer/domain/utils/uuid_generator.dart';
import 'package:vasool_os/features/onboarding/domain/usecases/register_business.dart';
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
import 'package:vasool_os/features/users/domain/usecases/create_user.dart';

void main() {
  late _FakeSettingsRepository settings;
  late _FakeBusinessUserRepository users;
  late DefaultUserPasswordService passwordService;
  late DefaultMpinService mpinService;
  late RegisterBusiness registerBusiness;

  setUp(() {
    settings = _FakeSettingsRepository();
    users = _FakeBusinessUserRepository();
    passwordService = DefaultUserPasswordService(_InMemorySecureStorageService());
    mpinService = DefaultMpinService(_InMemorySecureStorageService());
    final _Uuid sharedUuid = _Uuid();
    registerBusiness = RegisterBusiness(
      settings: settings,
      createUser: CreateUser(
        repository: users,
        passwordService: passwordService,
        mpinService: mpinService,
        uuidGenerator: sharedUuid,
        auditLogger: _FakeAuditLogger(),
      ),
      appMetadata: _FakeAppMetadataService(),
      uuid: sharedUuid,
    );
  });

  RegisterBusinessInput input({String username = 'owner'}) =>
      RegisterBusinessInput(
        businessName: 'Test Traders',
        businessType: BusinessType.financeCompany,
        businessMobile: '9876543210',
        businessEmail: 'business@example.com',
        address: '1 Market Street',
        city: 'Chennai',
        state: 'Tamil Nadu',
        country: 'India',
        pinCode: '600001',
        fullName: 'Kumar',
        adminMobile: '9876543211',
        adminEmail: 'owner@example.com',
        username: username,
        password: 'Sup3r!Secret',
        mpin: '1234',
      );

  test('persists the business profile with the submitted fields', () async {
    await registerBusiness(input());

    expect(settings.business.businessName, 'Test Traders');
    expect(settings.business.city, 'Chennai');
    expect(settings.business.businessType, BusinessType.financeCompany);
    expect(settings.business.id, isNotEmpty);
    expect(settings.business.registeredAppVersion, '9.9.9');
  });

  test(
    'creates the Primary Administrator as a superAdmin BusinessUser',
    () async {
      final RegisterBusinessResult result = await registerBusiness(input());

      expect(result.administrator.fullName, 'Kumar');
      expect(result.administrator.phone, '9876543211');
      expect(result.administrator.email, 'owner@example.com');
      expect(result.administrator.role, UserRole.superAdmin);
      expect(result.administrator.isActive, isTrue);
      expect(result.administrator.businessId, result.business.id);
      expect(users.usersById[result.administrator.id], isNotNull);
    },
  );

  test('registers administrator password and MPIN that can then be verified', () async {
    final RegisterBusinessResult result = await registerBusiness(
      input(username: 'kumar123'),
    );

    expect(
      await passwordService.verifyPassword(
        userId: result.administrator.id,
        password: 'Sup3r!Secret',
      ),
      isTrue,
    );
    expect(
      await mpinService.validateMpin(result.administrator.id, '1234'),
      isTrue,
    );
  });

  test('business and administrator get distinct generated ids', () async {
    final RegisterBusinessResult result = await registerBusiness(input());

    expect(result.business.id, isNot(result.administrator.id));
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

final class _FakeAppMetadataService implements AppMetadataService {
  @override
  Future<AppMetadata> load() async => const AppMetadata(
    version: '9.9.9',
    buildNumber: '1',
    packageName: 'com.example.test',
  );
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
  String generate() => 'uuid-${(_value++).toString().padLeft(6, '0')}';
}
