import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/settings/domain/entities/security_settings.dart';
import 'package:vasool_os/features/settings/presentation/controllers/security_settings_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_section.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_tile.dart';
import 'package:vasool_os/features/settings/presentation/widgets/toggle_setting.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class SecuritySettingsPage extends ConsumerWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final securityAsync = ref.watch(securitySettingsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.securitySettings),
      ),
      body: securityAsync.when(
        data: (security) => _buildBody(context, ref, security, strings, theme, colorScheme),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildBody(
          context,
          ref,
          SecuritySettings.defaultSettings,
          strings,
          theme,
          colorScheme,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    SecuritySettings security,
    AppLocalizations strings,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final timerLabel = security.autoLogoutMinutes > 0
        ? '${security.autoLogoutMinutes} Minutes'
        : 'Never';

    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final biometricService = ref.watch(biometricServiceProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SettingsSection(
            title: strings.security,
            children: [
              SettingsTile(
                leading: const Icon(Icons.lock_reset_rounded),
                title: strings.changePassword,
                subtitle: 'Update account password',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Password update action triggered.'),
                    ),
                  );
                },
              ),
              SettingsTile(
                leading: const Icon(Icons.pin_outlined),
                title: strings.changePin,
                subtitle: security.pinConfigured ? 'PIN set' : 'Set 4-digit quick access PIN',
                onTap: () {
                  unawaited(_showMpinDialog(context, ref));
                },
              ),
              ToggleSetting(
                leading: const Icon(Icons.fingerprint_rounded),
                title: strings.biometricLogin,
                subtitle: 'Use Fingerprint or Face ID to unlock',
                value: security.biometricEnabled,
                onChanged: (val) {
                  final String? userId = ref
                      .read(authenticationControllerProvider)
                      .value
                      ?.user
                      .id;
                  if (userId == null) return;
                  unawaited(
                    _setBiometricsEnabled(
                      context,
                      ref,
                      biometricService,
                      security,
                      userId,
                      val,
                    ),
                  );
                },
              ),
              SettingsTile(
                leading: const Icon(Icons.timer_outlined),
                title: strings.autoLogoutTimer,
                subtitle: 'Lock app after inactivity: $timerLabel',
                onTap: () async {
                  final selected = await SelectionDialog.show<int>(
                    context: context,
                    title: strings.autoLogoutTimer,
                    selectedValue: security.autoLogoutMinutes,
                    options: const [
                      SelectionOption(value: 5, label: '5 Minutes'),
                      SelectionOption(value: 15, label: '15 Minutes (Default)'),
                      SelectionOption(value: 30, label: '30 Minutes'),
                      SelectionOption(value: 60, label: '1 Hour'),
                      SelectionOption(value: 0, label: 'Never'),
                    ],
                  );

                  if (selected != null) {
                    await ref
                        .read(securitySettingsControllerProvider.notifier)
                        .updateSettings(
                          security.copyWith(autoLogoutMinutes: selected),
                        );
                  }
                },
              ),
            ],
          ),
          SettingsSection(
            title: strings.trustedDevices,
            children: security.trustedDevices.map((device) {
              return SettingsTile(
                leading: Icon(
                  device.isCurrentDevice
                      ? Icons.phone_android_rounded
                      : Icons.devices_other_rounded,
                ),
                title: device.deviceName,
                subtitle: device.isCurrentDevice
                    ? strings.currentDevice
                    : 'Last active: ${dateFormat.format(device.lastActive)}',
                trailing: device.isCurrentDevice
                    ? Chip(
                        label: const Text('Active'),
                        backgroundColor: colorScheme.primaryContainer,
                        labelStyle: TextStyle(
                          color: colorScheme.onPrimaryContainer,
                          fontSize: 11,
                        ),
                      )
                    : null,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Future<void> _setBiometricsEnabled(
    BuildContext context,
    WidgetRef ref,
    BiometricService biometricService,
    SecuritySettings security,
    String userId,
    bool enabled,
  ) async {
    if (enabled) {
      final bool available = await biometricService.isBiometricsAvailable();
      if (!available) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Biometrics are not available on this device.'),
            ),
          );
        }
        return;
      }
      // Turning this on must itself prove the user can pass a real
      // biometric challenge, not just flip a preference flag.
      await biometricService.setBiometricsEnabled(userId, true);
      final bool verified = await biometricService.authenticateWithBiometrics(
        userId: userId,
        reason: 'Verify your identity to enable biometric unlock',
      );
      if (!verified) {
        await biometricService.setBiometricsEnabled(userId, false);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Biometric verification failed.')),
          );
        }
        return;
      }
    } else {
      await biometricService.setBiometricsEnabled(userId, false);
    }
    await ref
        .read(securitySettingsControllerProvider.notifier)
        .updateSettings(security.copyWith(biometricEnabled: enabled));
  }

  Future<void> _showMpinDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set 4-Digit MPIN'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(
              hintText: 'Enter 4-digit PIN',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final pin = controller.text.trim();
                final String? userId = ref
                    .read(authenticationControllerProvider)
                    .value
                    ?.user
                    .id;
                if (pin.length == 4 && int.tryParse(pin) != null && userId != null) {
                  final mpinService = ref.read(mpinServiceProvider);
                  await mpinService.createMpin(userId, pin);
                  final currentSecurity = await ref.read(securitySettingsControllerProvider.future);
                  await ref
                      .read(securitySettingsControllerProvider.notifier)
                      .updateSettings(
                        currentSecurity.copyWith(pinConfigured: true),
                      );
                  if (context.mounted) {
                    Navigator.of(dialogContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('MPIN set successfully.')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
