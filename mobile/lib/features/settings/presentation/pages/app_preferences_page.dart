import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/theme/theme_mode_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_section.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_tile.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class AppPreferencesPage extends ConsumerWidget {
  const AppPreferencesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    final themeName = switch (themeMode) {
      ThemeMode.light => strings.lightTheme,
      ThemeMode.dark => strings.darkTheme,
      ThemeMode.system => strings.systemTheme,
    };

    final langName = (locale?.languageCode ?? 'en') == 'ta'
        ? strings.tamil
        : strings.english;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appPreferences),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            SettingsSection(
              title: strings.theme,
              children: [
                SettingsTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: strings.themeSettings,
                  subtitle: themeName,
                  onTap: () => context.push(AppRoutes.settingsTheme),
                ),
              ],
            ),
            SettingsSection(
              title: strings.language,
              children: [
                SettingsTile(
                  leading: const Icon(Icons.language_rounded),
                  title: strings.languageSettings,
                  subtitle: langName,
                  onTap: () => context.push(AppRoutes.settingsLanguage),
                ),
              ],
            ),
            SettingsSection(
              title: strings.notifications,
              children: [
                SettingsTile(
                  leading: const Icon(Icons.notifications_none_rounded),
                  title: strings.notificationSettings,
                  subtitle: 'Push, reminders, payment alerts & updates',
                  onTap: () => context.push(AppRoutes.settingsNotifications),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
