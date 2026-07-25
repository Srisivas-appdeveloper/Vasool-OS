import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/settings/domain/entities/notification_settings.dart';
import 'package:vasool_os/features/settings/presentation/controllers/notification_settings_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/toggle_setting.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class NotificationSettingsPage extends ConsumerWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final notificationsAsync = ref.watch(notificationSettingsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.notificationSettings),
      ),
      body: notificationsAsync.when(
        data: (settings) => _buildBody(context, ref, settings, strings, theme, colorScheme),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildBody(
          context,
          ref,
          NotificationSettings.defaultSettings,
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
    NotificationSettings settings,
    AppLocalizations strings,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                ToggleSetting(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: strings.pushNotifications,
                  subtitle: 'Receive general app notifications',
                  value: settings.pushNotificationsEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(pushNotificationsEnabled: val),
                        );
                  },
                ),
                const Divider(height: 1),
                ToggleSetting(
                  leading: const Icon(Icons.alarm_rounded),
                  title: strings.collectionReminders,
                  subtitle: 'Remind daily about pending collections',
                  value: settings.collectionRemindersEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(collectionRemindersEnabled: val),
                        );
                  },
                ),
                const Divider(height: 1),
                ToggleSetting(
                  leading: const Icon(Icons.payments_outlined),
                  title: strings.paymentAlerts,
                  subtitle: 'Alerts when payments are logged or verified',
                  value: settings.paymentAlertsEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(paymentAlertsEnabled: val),
                        );
                  },
                ),
                const Divider(height: 1),
                ToggleSetting(
                  leading: const Icon(Icons.system_update_rounded),
                  title: strings.appUpdates,
                  subtitle: 'Notify when a new version of Vasool OS is available',
                  value: settings.appUpdatesEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(appUpdatesEnabled: val),
                        );
                  },
                ),
                const Divider(height: 1),
                ToggleSetting(
                  leading: const Icon(Icons.today_outlined),
                  title: 'Daily Summary',
                  subtitle: 'Receive daily collection performance summary',
                  value: settings.dailySummaryEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(dailySummaryEnabled: val),
                        );
                  },
                ),
                const Divider(height: 1),
                ToggleSetting(
                  leading: const Icon(Icons.date_range_outlined),
                  title: 'Weekly Summary',
                  subtitle: 'Receive weekly collection analytics summary',
                  value: settings.weeklySummaryEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(weeklySummaryEnabled: val),
                        );
                  },
                ),
                const Divider(height: 1),
                ToggleSetting(
                  leading: const Icon(Icons.campaign_outlined),
                  title: strings.marketingNotifications,
                  subtitle: 'Feature announcements and business tips',
                  value: settings.marketingNotificationsEnabled,
                  onChanged: (val) async {
                    await ref
                        .read(notificationSettingsControllerProvider.notifier)
                        .updateSettings(
                          settings.copyWith(marketingNotificationsEnabled: val),
                        );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
