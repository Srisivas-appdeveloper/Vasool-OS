import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/presentation/controllers/profile_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/logout_button.dart';
import 'package:vasool_os/features/settings/presentation/widgets/profile_header.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_section.dart';
import 'package:vasool_os/features/settings/presentation/widgets/settings_tile.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class SettingsHomePage extends ConsumerWidget {
  const SettingsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final profileAsync = ref.watch(profileControllerProvider);
    final List<String> currentRoles =
        ref.watch(authenticationControllerProvider).value?.user.roles ??
        const <String>[];
    final bool canManageUsers = currentRoles.any(
      (String roleName) => UserRole.values
          .firstWhere(
            (UserRole role) => role.name == roleName,
            orElse: () => UserRole.collector,
          )
          .hasPermission(Permission.addUsers),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.settings),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            profileAsync.when(
              data: (profile) => ProfileHeader(
                profile: profile,
                onTapEdit: () => context.push(AppRoutes.settingsProfile),
              ),
              loading: () => const ProfileHeader(
                profile: UserProfile.defaultProfile,
              ),
              error: (err, stack) => ProfileHeader(
                profile: UserProfile.defaultProfile,
                onTapEdit: () => context.push(AppRoutes.settingsProfile),
              ),
            ),
            const SizedBox(height: 12),
            SettingsSection(
              title: 'Account & Business',
              children: [
                SettingsTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: strings.userProfile,
                  subtitle: 'Manage personal details, avatar & ID',
                  onTap: () => context.push(AppRoutes.settingsProfile),
                ),
                SettingsTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: strings.businessProfile,
                  subtitle: 'Business GST, address, currency & branches',
                  onTap: () => context.push(AppRoutes.settingsBusiness),
                ),
                if (canManageUsers)
                  SettingsTile(
                    leading: const Icon(Icons.group_outlined),
                    title: strings.userManagement,
                    subtitle: strings.userManagementSubtitle,
                    onTap: () => context.push(AppRoutes.settingsUsers),
                  ),
              ],
            ),
            SettingsSection(
              title: 'App Experience',
              children: [
                SettingsTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: strings.appPreferences,
                  subtitle: 'Theme, language & layout controls',
                  onTap: () => context.push(AppRoutes.settingsPreferences),
                ),
                SettingsTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: strings.themeSettings,
                  subtitle: 'Light, Dark, or System mode',
                  onTap: () => context.push(AppRoutes.settingsTheme),
                ),
                SettingsTile(
                  leading: const Icon(Icons.language_rounded),
                  title: strings.languageSettings,
                  subtitle: 'English / தமிழ் (Tamil)',
                  onTap: () => context.push(AppRoutes.settingsLanguage),
                ),
                SettingsTile(
                  leading: const Icon(Icons.notifications_none_rounded),
                  title: strings.notificationSettings,
                  subtitle: 'Push, collection reminders & payment alerts',
                  onTap: () => context.push(AppRoutes.settingsNotifications),
                ),
              ],
            ),
            SettingsSection(
              title: 'Security & Data',
              children: [
                SettingsTile(
                  leading: const Icon(Icons.security_rounded),
                  title: strings.securitySettings,
                  subtitle: 'Auto-logout, password, PIN & trusted devices',
                  onTap: () => context.push(AppRoutes.settingsSecurity),
                ),
                SettingsTile(
                  leading: const Icon(Icons.cloud_sync_outlined),
                  title: strings.backupAndRestore,
                  subtitle: 'Local backup export, JSON import & history',
                  onTap: () => context.push(AppRoutes.settingsBackup),
                ),
              ],
            ),
            SettingsSection(
              title: 'Legal & Support',
              children: [
                SettingsTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: strings.helpAndSupport,
                  subtitle: 'FAQ, contact options, report bug & feedback',
                  onTap: () => context.push(AppRoutes.settingsHelp),
                ),
                SettingsTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: strings.about,
                  subtitle: 'App version, build info & company details',
                  onTap: () => context.push(AppRoutes.settingsAbout),
                ),
                SettingsTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: strings.privacyPolicy,
                  onTap: () => context.push(AppRoutes.settingsPrivacy),
                ),
                SettingsTile(
                  leading: const Icon(Icons.description_outlined),
                  title: strings.termsAndConditions,
                  onTap: () => context.push(AppRoutes.settingsTerms),
                ),
                SettingsTile(
                  leading: const Icon(Icons.copyright_rounded),
                  title: strings.licenses,
                  onTap: () => context.push(AppRoutes.settingsLicenses),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SettingsLogoutButton(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
