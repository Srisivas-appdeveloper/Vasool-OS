import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/presentation/controllers/profile_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profileAsync = ref.watch(profileControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.userProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: strings.editProfile,
            onPressed: () => context.push(AppRoutes.settingsProfileEdit),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) => _buildProfileView(context, profile, strings, theme, colorScheme),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildProfileView(
          context,
          UserProfile.defaultProfile,
          strings,
          theme,
          colorScheme,
        ),
      ),
    );
  }

  Widget _buildProfileView(
    BuildContext context,
    UserProfile profile,
    AppLocalizations strings,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final initials = profile.displayName.isNotEmpty
        ? profile.displayName
            .trim()
            .split(' ')
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : 'U';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: colorScheme.primary,
                      child: Text(
                        initials,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: colorScheme.primaryContainer,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.camera_alt_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(strings.addPhotoComingSoon),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  profile.displayName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Chip(
                  label: Text(profile.role),
                  backgroundColor: colorScheme.primaryContainer,
                  labelStyle: TextStyle(color: colorScheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                _buildInfoTile(
                  context,
                  icon: Icons.email_outlined,
                  label: strings.email,
                  value: profile.email,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.phone_outlined,
                  label: strings.mobileNumber,
                  value: profile.phone,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.badge_outlined,
                  label: strings.employeeId,
                  value: profile.employeeId,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.business_outlined,
                  label: strings.companyName,
                  value: profile.companyName,
                ),
                const Divider(height: 1),
                _buildInfoTile(
                  context,
                  icon: Icons.location_city_outlined,
                  label: strings.branch,
                  value: profile.branch,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.settingsProfileEdit),
            icon: const Icon(Icons.edit_rounded),
            label: Text(strings.editProfile),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(
        value,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
