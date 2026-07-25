import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';

final AsyncNotifierProvider<SecuritySettingsController, SecuritySettings>
    securitySettingsControllerProvider =
    AsyncNotifierProvider<SecuritySettingsController, SecuritySettings>(
        SecuritySettingsController.new);

class SecuritySettingsController extends AsyncNotifier<SecuritySettings> {
  @override
  Future<SecuritySettings> build() async {
    final useCase = ref.watch(getSecuritySettingsUseCaseProvider);
    return useCase();
  }

  Future<void> updateSettings(SecuritySettings updatedSettings) async {
    state = const AsyncValue<SecuritySettings>.loading();
    state = await AsyncValue.guard<SecuritySettings>(() async {
      await ref.read(updateSecuritySettingsUseCaseProvider)(updatedSettings);
      return updatedSettings;
    });
  }
}
