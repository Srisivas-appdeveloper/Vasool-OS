import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';

class StubAuthenticationController extends AuthenticationController {
  @override
  Future<AuthSession?> build() async {
    return AuthSession(
      user: const AuthUser(
        id: 'u1',
        displayName: 'Test User',
        businessId: 'b1',
      ),
      tokens: SessionTokens(
        accessToken: 'token',
        refreshToken: 'refresh',
        accessTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
      ),
    );
  }

  @override
  Future<void> logout() async {
    state = const AsyncValue.data(null);
  }
}

class StubSettingsRepository implements SettingsRepository {
  @override
  Future<AboutInfo> getAboutInfo() async => AboutInfo.defaultInfo;

  @override
  Future<BackupInfo> getBackupInfo() async => BackupInfo.defaultInfo;

  @override
  Future<BusinessProfile> getBusinessProfile() async => BusinessProfile.defaultProfile;

  @override
  Future<List<FaqItem>> getFaqItems() async => const [];

  @override
  Future<NotificationSettings> getNotificationSettings() async =>
      NotificationSettings.defaultSettings;

  @override
  Future<SecuritySettings> getSecuritySettings() async =>
      SecuritySettings.defaultSettings;

  @override
  Future<UserProfile> getUserProfile() async => UserProfile.defaultProfile;

  @override
  Future<String> exportLocalBackup() async => '{}';

  @override
  Future<void> restoreLocalBackup(String jsonPayload) async {}

  @override
  Future<void> updateBusinessProfile(BusinessProfile profile) async {}

  @override
  Future<void> updateNotificationSettings(NotificationSettings settings) async {}

  @override
  Future<void> updateSecuritySettings(SecuritySettings settings) async {}

  @override
  Future<void> updateUserProfile(UserProfile profile) async {}

  @override
  Future<void> refreshFromBackend() async {}
}

class StubSecureStorageService implements SecureStorageService {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> deleteAll() async => _data.clear();

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;
}

class InMemoryBox implements Box<Object?> {
  final Map<dynamic, dynamic> _data = <dynamic, dynamic>{};

  @override
  Object? get(dynamic key, {Object? defaultValue}) =>
      _data[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, Object? value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _data.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
