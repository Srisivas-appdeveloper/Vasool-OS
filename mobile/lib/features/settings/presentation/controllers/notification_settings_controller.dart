import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';

final AsyncNotifierProvider<NotificationSettingsController, NotificationSettings>
    notificationSettingsControllerProvider = AsyncNotifierProvider<
        NotificationSettingsController, NotificationSettings>(
    NotificationSettingsController.new);

class NotificationSettingsController
    extends AsyncNotifier<NotificationSettings> {
  @override
  Future<NotificationSettings> build() async {
    final useCase = ref.watch(getNotificationSettingsUseCaseProvider);
    return useCase();
  }

  Future<void> updateSettings(NotificationSettings updatedSettings) async {
    state = const AsyncValue<NotificationSettings>.loading();
    state = await AsyncValue.guard<NotificationSettings>(() async {
      await ref.read(updateNotificationSettingsUseCaseProvider)(updatedSettings);
      return updatedSettings;
    });
  }
}
