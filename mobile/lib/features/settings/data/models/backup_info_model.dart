import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';

class BackupInfoModel extends BackupInfo {
  const BackupInfoModel({
    required super.lastLocalBackupDate,
    required super.lastCloudBackupDate,
    required super.backupSizeKb,
    required super.autoBackupEnabled,
  });

  factory BackupInfoModel.fromEntity(BackupInfo entity) {
    return BackupInfoModel(
      lastLocalBackupDate: entity.lastLocalBackupDate,
      lastCloudBackupDate: entity.lastCloudBackupDate,
      backupSizeKb: entity.backupSizeKb,
      autoBackupEnabled: entity.autoBackupEnabled,
    );
  }

  factory BackupInfoModel.fromJson(Map<String, dynamic> json) {
    return BackupInfoModel(
      lastLocalBackupDate: json['lastLocalBackupDate'] != null
          ? DateTime.parse(json['lastLocalBackupDate'] as String)
          : null,
      lastCloudBackupDate: json['lastCloudBackupDate'] != null
          ? DateTime.parse(json['lastCloudBackupDate'] as String)
          : null,
      backupSizeKb: json['backupSizeKb'] as int? ?? 1024,
      autoBackupEnabled: json['autoBackupEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'lastLocalBackupDate': lastLocalBackupDate?.toIso8601String(),
      'lastCloudBackupDate': lastCloudBackupDate?.toIso8601String(),
      'backupSizeKb': backupSizeKb,
      'autoBackupEnabled': autoBackupEnabled,
    };
  }
}
