import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/presentation/controllers/business_profile_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class BusinessProfilePage extends ConsumerWidget {
  const BusinessProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final businessAsync = ref.watch(businessProfileControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.businessProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: strings.editBusinessProfile,
            onPressed: () => context.push(AppRoutes.settingsBusinessEdit),
          ),
        ],
      ),
      body: businessAsync.when(
        data: (profile) => _buildBusinessView(context, profile, strings, theme, colorScheme),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _buildBusinessView(
          context,
          BusinessProfile.defaultProfile,
          strings,
          theme,
          colorScheme,
        ),
      ),
    );
  }

  Widget _buildBusinessView(
    BuildContext context,
    BusinessProfile profile,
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
            color: colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.store_rounded,
                          size: 32,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.businessName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'GSTIN: ${profile.gstNumber}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.location_on_outlined, color: colorScheme.primary),
                  title: Text(strings.address, style: theme.textTheme.labelMedium),
                  subtitle: Text(profile.address, style: theme.textTheme.bodyLarge),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.phone_outlined, color: colorScheme.primary),
                  title: Text(strings.mobileNumber, style: theme.textTheme.labelMedium),
                  subtitle: Text(profile.phone, style: theme.textTheme.bodyLarge),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.email_outlined, color: colorScheme.primary),
                  title: Text(strings.email, style: theme.textTheme.labelMedium),
                  subtitle: Text(profile.email, style: theme.textTheme.bodyLarge),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.currency_exchange_rounded, color: colorScheme.primary),
                  title: Text(strings.currency, style: theme.textTheme.labelMedium),
                  subtitle: Text(profile.currency, style: theme.textTheme.bodyLarge),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.schedule_rounded, color: colorScheme.primary),
                  title: Text(strings.timeZone, style: theme.textTheme.labelMedium),
                  subtitle: Text(profile.timeZone, style: theme.textTheme.bodyLarge),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.calendar_today_rounded, color: colorScheme.primary),
                  title: Text(strings.dateFormat, style: theme.textTheme.labelMedium),
                  subtitle: Text(profile.dateFormat, style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  strings.branches.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(strings.multiBranchSupport),
                  backgroundColor: colorScheme.secondaryContainer,
                  labelStyle: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: profile.branches.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final branchName = profile.branches[index];
                return ListTile(
                  leading: Icon(
                    Icons.account_tree_outlined,
                    color: colorScheme.primary,
                  ),
                  title: Text(branchName),
                  trailing: index == 0
                      ? Chip(
                          label: const Text('Main'),
                          backgroundColor: colorScheme.primaryContainer,
                          labelStyle: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                            fontSize: 11,
                          ),
                        )
                      : null,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.settingsBusinessEdit),
            icon: const Icon(Icons.edit_rounded),
            label: Text(strings.editBusinessProfile),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
