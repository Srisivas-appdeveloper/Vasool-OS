import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/services/api/settings_api_service.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:vasool_os/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

void main() {
  final AppConfig syncDisabled = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: Uri.parse('https://api.vasool.example.com'),
    enableCertificatePinning: false,
  );
  final AppConfig syncEnabled = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: Uri.parse('https://api.vasool.example.com'),
    enableCertificatePinning: false,
    enableBackendSync: true,
  );

  late _MemorySettingsLocalDataSource local;
  late _CountingSettingsApiService api;

  setUp(() {
    local = _MemorySettingsLocalDataSource();
    api = _CountingSettingsApiService();
  });

  SettingsRepositoryImpl buildWith(AppConfig config) => SettingsRepositoryImpl(
    local,
    apiService: api,
    connectivityService: const _AlwaysOnlineConnectivityService(),
    appConfig: config,
  );

  group('offline-first at this product stage (enableBackendSync defaults false)', () {
    test('updateBusinessProfile saves locally and never touches the API', () async {
      final SettingsRepositoryImpl repo = buildWith(syncDisabled);

      await repo.updateBusinessProfile(
        BusinessProfile.defaultProfile.copyWith(businessName: 'Offline Traders'),
      );

      expect(api.updateBusinessProfileCalls, 0);
      expect((await local.getBusinessProfile()).businessName, 'Offline Traders');
    });

    test('updateUserProfile saves locally and never touches the API', () async {
      final SettingsRepositoryImpl repo = buildWith(syncDisabled);

      await repo.updateUserProfile(
        UserProfile.defaultProfile.copyWith(displayName: 'Offline Admin'),
      );

      expect(api.updateProfileCalls, 0);
      expect((await local.getUserProfile()).displayName, 'Offline Admin');
    });

    test('getBusinessProfile/getUserProfile read straight from local storage', () async {
      final SettingsRepositoryImpl repo = buildWith(syncDisabled);
      await local.saveBusinessProfile(
        BusinessProfile.defaultProfile.copyWith(businessName: 'Local Only'),
      );

      final BusinessProfile profile = await repo.getBusinessProfile();

      expect(profile.businessName, 'Local Only');
      expect(api.getSettingsCalls, 0);
    });
  });

  group('resumes syncing once enableBackendSync is flipped on', () {
    test('updateBusinessProfile calls the API when sync is enabled and online', () async {
      final SettingsRepositoryImpl repo = buildWith(syncEnabled);

      await repo.updateBusinessProfile(BusinessProfile.defaultProfile);

      expect(api.updateBusinessProfileCalls, 1);
    });
  });
}

final class _AlwaysOnlineConnectivityService implements ConnectivityService {
  const _AlwaysOnlineConnectivityService();

  @override
  Stream<NetworkStatus> get changes =>
      Stream<NetworkStatus>.value(NetworkStatus.online);

  @override
  Future<NetworkStatus> currentStatus() async => NetworkStatus.online;
}

final class _CountingSettingsApiService implements SettingsApiService {
  int getSettingsCalls = 0;
  int updateBusinessProfileCalls = 0;
  int updatePreferencesCalls = 0;
  int updateProfileCalls = 0;

  @override
  Future<Map<String, Object?>> getSettings() async {
    getSettingsCalls += 1;
    return <String, Object?>{};
  }

  @override
  Future<Map<String, Object?>> updateBusinessProfile(
    Map<String, Object?> payload,
  ) async {
    updateBusinessProfileCalls += 1;
    return payload;
  }

  @override
  Future<Map<String, Object?>> updatePreferences(
    Map<String, Object?> payload,
  ) async {
    updatePreferencesCalls += 1;
    return payload;
  }

  @override
  Future<Map<String, Object?>> updateProfile(Map<String, Object?> payload) async {
    updateProfileCalls += 1;
    return payload;
  }
}

final class _MemorySettingsLocalDataSource implements SettingsLocalDataSource {
  BackupInfo _backupInfo = BackupInfo.defaultInfo;
  BusinessProfile _businessProfile = BusinessProfile.defaultProfile;
  NotificationSettings _notificationSettings = NotificationSettings.defaultSettings;
  SecuritySettings _securitySettings = SecuritySettings.defaultSettings;
  UserProfile _userProfile = UserProfile.defaultProfile;

  @override
  Future<String> exportBackupData() async => '{}';

  @override
  Future<AboutInfo> getAboutInfo() async => AboutInfo.defaultInfo;

  @override
  Future<BackupInfo> getBackupInfo() async => _backupInfo;

  @override
  Future<BusinessProfile> getBusinessProfile() async => _businessProfile;

  @override
  Future<List<FaqItem>> getFaqItems() async => const <FaqItem>[];

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      _notificationSettings;

  @override
  Future<SecuritySettings> getSecuritySettings() async => _securitySettings;

  @override
  Future<UserProfile> getUserProfile() async => _userProfile;

  @override
  Future<void> restoreBackupData(String jsonPayload) async {}

  @override
  Future<void> saveBackupInfo(BackupInfo info) async {
    _backupInfo = info;
  }

  @override
  Future<void> saveBusinessProfile(BusinessProfile profile) async {
    _businessProfile = profile;
  }

  @override
  Future<void> saveNotificationSettings(NotificationSettings settings) async {
    _notificationSettings = settings;
  }

  @override
  Future<void> saveSecuritySettings(SecuritySettings settings) async {
    _securitySettings = settings;
  }

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    _userProfile = profile;
  }
}
