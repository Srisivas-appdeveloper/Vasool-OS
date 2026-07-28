import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';

final AsyncNotifierProvider<BackupController, BackupInfo>
    backupControllerProvider =
    AsyncNotifierProvider<BackupController, BackupInfo>(BackupController.new);

class BackupController extends AsyncNotifier<BackupInfo> {
  @override
  Future<BackupInfo> build() async {
    final useCase = ref.watch(getBackupInfoUseCaseProvider);
    return useCase();
  }

  Future<String> exportBackup() async {
    final String jsonPayload =
        await ref.read(performLocalBackupUseCaseProvider)();
    state = AsyncValue.data(await ref.read(getBackupInfoUseCaseProvider)());
    return jsonPayload;
  }

  Future<void> restoreBackup(String jsonPayload) async {
    state = const AsyncValue<BackupInfo>.loading();
    state = await AsyncValue.guard<BackupInfo>(() async {
      await ref.read(restoreLocalBackupUseCaseProvider)(jsonPayload);
      ref.read(appInvalidatorProvider).invalidateAll();
      return ref.read(getBackupInfoUseCaseProvider)();
    });
  }
}
