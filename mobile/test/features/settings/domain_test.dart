import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';

void main() {
  group('Settings Domain Entities', () {
    test('UserProfile copyWith updates fields correctly', () {
      const profile = UserProfile.defaultProfile;
      final updated = profile.copyWith(
        displayName: 'Anand V',
        email: 'anand@vasoolos.com',
      );

      expect(updated.displayName, 'Anand V');
      expect(updated.email, 'anand@vasoolos.com');
      expect(updated.phone, profile.phone);
      expect(updated.role, profile.role);
    });

    test('BusinessProfile copyWith updates fields correctly', () {
      const profile = BusinessProfile.defaultProfile;
      final updated = profile.copyWith(
        businessName: 'Vasool Fintech Solutions',
        currency: 'USD (\$)',
      );

      expect(updated.businessName, 'Vasool Fintech Solutions');
      expect(updated.currency, 'USD (\$)');
      expect(updated.gstNumber, profile.gstNumber);
    });

    test('NotificationSettings default values and copyWith', () {
      const settings = NotificationSettings.defaultSettings;
      expect(settings.pushNotificationsEnabled, isTrue);
      expect(settings.marketingNotificationsEnabled, isFalse);

      final updated = settings.copyWith(marketingNotificationsEnabled: true);
      expect(updated.marketingNotificationsEnabled, isTrue);
    });

    test('SecuritySettings default values and copyWith', () {
      final settings = SecuritySettings.defaultSettings;
      expect(settings.autoLogoutMinutes, 15);
      expect(settings.biometricEnabled, isFalse);

      final updated = settings.copyWith(autoLogoutMinutes: 30);
      expect(updated.autoLogoutMinutes, 30);
    });

    test('BackupInfo copyWith updates backup metadata', () {
      const info = BackupInfo.defaultInfo;
      expect(info.lastLocalBackupDate, isNull);

      final now = DateTime.now();
      final updated = info.copyWith(lastLocalBackupDate: now, backupSizeKb: 2048);

      expect(updated.lastLocalBackupDate, now);
      expect(updated.backupSizeKb, 2048);
    });

    test('AboutInfo and FaqItem value equality', () {
      const info1 = AboutInfo.defaultInfo;
      const info2 = AboutInfo.defaultInfo;

      expect(info1, equals(info2));

      const faq1 = FaqItem(
        question: 'Q1',
        answer: 'A1',
        category: 'Cat1',
      );
      const faq2 = FaqItem(
        question: 'Q1',
        answer: 'A1',
        category: 'Cat1',
      );

      expect(faq1, equals(faq2));
    });
  });
}
