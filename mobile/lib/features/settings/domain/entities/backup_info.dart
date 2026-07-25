import 'package:equatable/equatable.dart';

class BackupInfo extends Equatable {
  const BackupInfo({
    required this.lastLocalBackupDate,
    required this.lastCloudBackupDate,
    required this.backupSizeKb,
    required this.autoBackupEnabled,
  });

  static const BackupInfo defaultInfo = BackupInfo(
    lastLocalBackupDate: null,
    lastCloudBackupDate: null,
    backupSizeKb: 1024,
    autoBackupEnabled: true,
  );

  final DateTime? lastLocalBackupDate;
  final DateTime? lastCloudBackupDate;
  final int backupSizeKb;
  final bool autoBackupEnabled;

  BackupInfo copyWith({
    DateTime? lastLocalBackupDate,
    DateTime? lastCloudBackupDate,
    int? backupSizeKb,
    bool? autoBackupEnabled,
  }) {
    return BackupInfo(
      lastLocalBackupDate: lastLocalBackupDate ?? this.lastLocalBackupDate,
      lastCloudBackupDate: lastCloudBackupDate ?? this.lastCloudBackupDate,
      backupSizeKb: backupSizeKb ?? this.backupSizeKb,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        lastLocalBackupDate,
        lastCloudBackupDate,
        backupSizeKb,
        autoBackupEnabled,
      ];
}
