import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final actions = [
      _QuickActionData(
        label: l10n.recordCollection,
        icon: Icons.play_arrow_rounded,
        color: AppColors.collected,
        onTap: () => context.go(AppRoutes.collections),
      ),
      _QuickActionData(
        label: l10n.addCustomer,
        icon: Icons.person_add_alt_1_rounded,
        color: AppColors.info,
        onTap: () => context.push(AppRoutes.customerAdd),
      ),
      _QuickActionData(
        label: l10n.pendingCollections,
        icon: Icons.pending_actions_rounded,
        color: AppColors.pending,
        onTap: () => context.push(AppRoutes.pendingCollections),
      ),
      _QuickActionData(
        label: l10n.viewReports,
        icon: Icons.assessment_rounded,
        color: AppColors.primary,
        onTap: () => context.go(AppRoutes.reports),
      ),
      _QuickActionData(
        label: l10n.viewCustomers,
        icon: Icons.people_rounded,
        color: AppColors.accentIndigo,
        onTap: () => context.go(AppRoutes.customers),
      ),
      _QuickActionData(
        label: l10n.searchCustomers,
        icon: Icons.search_rounded,
        color: AppColors.accentTeal,
        onTap: () => context.push(AppRoutes.customerSearch),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(title: l10n.quickActions),
        const SizedBox(height: AppSpacing.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 0.95,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return AppCard(
              onTap: action.onTap,
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: action.color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(action.icon, size: 20, color: action.color),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    action.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
