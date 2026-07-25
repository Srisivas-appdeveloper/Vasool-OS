// ignore_for_file: prefer_initializing_formals
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/api/settings_api_service.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:vasool_os/features/settings/domain/entities/about_info.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/faq_item.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(
    this._localDataSource, {
    SettingsApiService? apiService,
    ConnectivityService? connectivityService,
  })  : _apiService = apiService,
        _connectivityService = connectivityService;

  final SettingsApiService? _apiService;
  final ConnectivityService? _connectivityService;
  final SettingsLocalDataSource _localDataSource;

  @override
  Future<UserProfile> getUserProfile() async {
    final SettingsApiService? api = _apiService;
    if (await _isOnline() && api != null) {
      try {
        final Map<String, Object?> data = await api.getSettings();
        if (data['user_profile'] is Map<String, Object?>) {
          final UserProfile remote = UserProfile.fromJson(data['user_profile'] as Map<String, Object?>);
          await _localDataSource.saveUserProfile(remote);
          return remote;
        }
      } on NetworkException catch (_) {}
    }
    return _localDataSource.getUserProfile();
  }

  @override
  Future<void> updateUserProfile(UserProfile profile) async {
    await _localDataSource.saveUserProfile(profile);
    final SettingsApiService? api = _apiService;
    if (await _isOnline() && api != null) {
      try {
        await api.updateProfile(profile.toJson());
      } on NetworkException catch (_) {}
    }
  }

  @override
  Future<BusinessProfile> getBusinessProfile() async {
    final SettingsApiService? api = _apiService;
    if (await _isOnline() && api != null) {
      try {
        final Map<String, Object?> data = await api.getSettings();
        if (data['business_profile'] is Map<String, Object?>) {
          final BusinessProfile remote = BusinessProfile.fromJson(data['business_profile'] as Map<String, Object?>);
          await _localDataSource.saveBusinessProfile(remote);
          return remote;
        }
      } on NetworkException catch (_) {}
    }
    return _localDataSource.getBusinessProfile();
  }

  @override
  Future<void> updateBusinessProfile(BusinessProfile profile) async {
    await _localDataSource.saveBusinessProfile(profile);
    final SettingsApiService? api = _apiService;
    if (await _isOnline() && api != null) {
      try {
        await api.updateBusinessProfile(profile.toJson());
      } on NetworkException catch (_) {}
    }
  }

  @override
  Future<NotificationSettings> getNotificationSettings() =>
      _localDataSource.getNotificationSettings();

  @override
  Future<void> updateNotificationSettings(NotificationSettings settings) =>
      _localDataSource.saveNotificationSettings(settings);

  @override
  Future<SecuritySettings> getSecuritySettings() =>
      _localDataSource.getSecuritySettings();

  @override
  Future<void> updateSecuritySettings(SecuritySettings settings) =>
      _localDataSource.saveSecuritySettings(settings);

  @override
  Future<BackupInfo> getBackupInfo() => _localDataSource.getBackupInfo();

  @override
  Future<String> exportLocalBackup() => _localDataSource.exportBackupData();

  @override
  Future<void> restoreLocalBackup(String jsonPayload) =>
      _localDataSource.restoreBackupData(jsonPayload);

  @override
  Future<AboutInfo> getAboutInfo() => _localDataSource.getAboutInfo();

  @override
  Future<List<FaqItem>> getFaqItems() => _localDataSource.getFaqItems();

  Future<bool> _isOnline() async {
    final ConnectivityService? conn = _connectivityService;
    if (conn == null) {
      return false;
    }
    final NetworkStatus status = await conn.currentStatus();
    return status == NetworkStatus.online;
  }
}
