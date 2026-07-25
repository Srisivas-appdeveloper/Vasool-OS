import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:vasool_os/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

class FakeSettingsLocalDataSource implements SettingsLocalDataSource {
  UserProfile _userProfile = UserProfile.defaultProfile;
  BusinessProfile _businessProfile = BusinessProfile.defaultProfile;
  NotificationSettings _notificationSettings = NotificationSettings.defaultSettings;
  SecuritySettings _securitySettings = SecuritySettings.defaultSettings;
  BackupInfo _backupInfo = BackupInfo.defaultInfo;

  @override
  Future<UserProfile> getUserProfile() async => _userProfile;

  @override
  Future<void> saveUserProfile(UserProfile profile) async {
    _userProfile = profile;
  }

  @override
  Future<BusinessProfile> getBusinessProfile() async => _businessProfile;

  @override
  Future<void> saveBusinessProfile(BusinessProfile profile) async {
    _businessProfile = profile;
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      _notificationSettings;

  @override
  Future<void> saveNotificationSettings(NotificationSettings settings) async {
    _notificationSettings = settings;
  }

  @override
  Future<SecuritySettings> getSecuritySettings() async => _securitySettings;

  @override
  Future<void> saveSecuritySettings(SecuritySettings settings) async {
    _securitySettings = settings;
  }

  @override
  Future<BackupInfo> getBackupInfo() async => _backupInfo;

  @override
  Future<void> saveBackupInfo(BackupInfo info) async {
    _backupInfo = info;
  }

  @override
  Future<String> exportBackupData() async {
    _backupInfo = _backupInfo.copyWith(lastLocalBackupDate: DateTime.now());
    return '{"version":"1.0","profile":{"displayName":"Exported User"}}';
  }

  @override
  Future<void> restoreBackupData(String jsonPayload) async {
    _userProfile = _userProfile.copyWith(displayName: 'Restored User');
  }

  @override
  Future<AboutInfo> getAboutInfo() async => AboutInfo.defaultInfo;

  @override
  Future<List<FaqItem>> getFaqItems() async => const [
        FaqItem(question: 'Q', answer: 'A', category: 'C'),
      ];
}

void main() {
  group('Settings Repository & Persistence Tests', () {
    late FakeSettingsLocalDataSource dataSource;
    late SettingsRepositoryImpl repository;

    setUp(() {
      dataSource = FakeSettingsLocalDataSource();
      repository = SettingsRepositoryImpl(dataSource);
    });

    test('getUserProfile returns default initially and updates correctly', () async {
      final initial = await repository.getUserProfile();
      expect(initial.displayName, 'Rajesh Kumar');

      final updated = initial.copyWith(displayName: 'Suresh Kumar');
      await repository.updateUserProfile(updated);

      final fetched = await repository.getUserProfile();
      expect(fetched.displayName, 'Suresh Kumar');
    });

    test('getBusinessProfile returns default and updates correctly', () async {
      final initial = await repository.getBusinessProfile();
      expect(initial.businessName, 'Vasool Financial Services Pvt Ltd');

      final updated = initial.copyWith(businessName: 'Vasool Express');
      await repository.updateBusinessProfile(updated);

      final fetched = await repository.getBusinessProfile();
      expect(fetched.businessName, 'Vasool Express');
    });

    test('updateNotificationSettings persists toggles', () async {
      final initial = await repository.getNotificationSettings();
      expect(initial.pushNotificationsEnabled, isTrue);

      final updated = initial.copyWith(pushNotificationsEnabled: false);
      await repository.updateNotificationSettings(updated);

      final fetched = await repository.getNotificationSettings();
      expect(fetched.pushNotificationsEnabled, isFalse);
    });

    test('exportLocalBackup and restoreLocalBackup perform correctly', () async {
      final backupJson = await repository.exportLocalBackup();
      expect(backupJson, contains('Exported User'));

      final info = await repository.getBackupInfo();
      expect(info.lastLocalBackupDate, isNotNull);

      await repository.restoreLocalBackup(backupJson);
      final profile = await repository.getUserProfile();
      expect(profile.displayName, 'Restored User');
    });

    test('getAboutInfo and getFaqItems return structured data', () async {
      final about = await repository.getAboutInfo();
      expect(about.appName, 'Vasool OS');

      final faqs = await repository.getFaqItems();
      expect(faqs.length, 1);
      expect(faqs.first.question, 'Q');
    });
  });
}
