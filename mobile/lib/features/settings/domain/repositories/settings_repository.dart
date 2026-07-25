import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

abstract interface class SettingsRepository {
  Future<UserProfile> getUserProfile();

  Future<void> updateUserProfile(UserProfile profile);

  Future<BusinessProfile> getBusinessProfile();

  Future<void> updateBusinessProfile(BusinessProfile profile);

  Future<NotificationSettings> getNotificationSettings();

  Future<void> updateNotificationSettings(NotificationSettings settings);

  Future<SecuritySettings> getSecuritySettings();

  Future<void> updateSecuritySettings(SecuritySettings settings);

  Future<BackupInfo> getBackupInfo();

  Future<String> exportLocalBackup();

  Future<void> restoreLocalBackup(String jsonPayload);

  Future<AboutInfo> getAboutInfo();

  Future<List<FaqItem>> getFaqItems();
}
