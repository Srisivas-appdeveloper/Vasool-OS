import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/domain/repositories/settings_repository.dart';

class GetUserProfileUseCase {
  const GetUserProfileUseCase(this._repository);

  final SettingsRepository _repository;

  Future<UserProfile> call() => _repository.getUserProfile();
}

class UpdateUserProfileUseCase {
  const UpdateUserProfileUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(UserProfile profile) =>
      _repository.updateUserProfile(profile);
}

class GetBusinessProfileUseCase {
  const GetBusinessProfileUseCase(this._repository);

  final SettingsRepository _repository;

  Future<BusinessProfile> call() => _repository.getBusinessProfile();
}

class UpdateBusinessProfileUseCase {
  const UpdateBusinessProfileUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(BusinessProfile profile) =>
      _repository.updateBusinessProfile(profile);
}

class GetNotificationSettingsUseCase {
  const GetNotificationSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<NotificationSettings> call() =>
      _repository.getNotificationSettings();
}

class UpdateNotificationSettingsUseCase {
  const UpdateNotificationSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(NotificationSettings settings) =>
      _repository.updateNotificationSettings(settings);
}

class GetSecuritySettingsUseCase {
  const GetSecuritySettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<SecuritySettings> call() => _repository.getSecuritySettings();
}

class UpdateSecuritySettingsUseCase {
  const UpdateSecuritySettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(SecuritySettings settings) =>
      _repository.updateSecuritySettings(settings);
}

class GetBackupInfoUseCase {
  const GetBackupInfoUseCase(this._repository);

  final SettingsRepository _repository;

  Future<BackupInfo> call() => _repository.getBackupInfo();
}

class PerformLocalBackupUseCase {
  const PerformLocalBackupUseCase(this._repository);

  final SettingsRepository _repository;

  Future<String> call() => _repository.exportLocalBackup();
}

class RestoreLocalBackupUseCase {
  const RestoreLocalBackupUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(String jsonPayload) =>
      _repository.restoreLocalBackup(jsonPayload);
}
