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

    final actions = [
      _QuickActionData(
        label: l10n.addCustomer,
        icon: Icons.person_add_alt_1_outlined,
        color: Colors.blue,
        onTap: () => context.push(AppRoutes.customerAdd),
      ),
      _QuickActionData(
        label: l10n.recordCollection,
        icon: Icons.point_of_sale_outlined,
        color: Colors.green,
        onTap: () => context.go(AppRoutes.collections),
      ),
      _QuickActionData(
        label: l10n.viewCustomers,
        icon: Icons.people_outline,
        color: Colors.purple,
        onTap: () => context.go(AppRoutes.customers),
      ),
      _QuickActionData(
        label: l10n.viewReports,
        icon: Icons.assessment_outlined,
        color: Colors.orange,
        onTap: () => context.go(AppRoutes.reports),
      ),
      _QuickActionData(
        label: l10n.pendingCollections,
        icon: Icons.pending_actions_outlined,
        color: Colors.red,
        onTap: () => context.push(AppRoutes.pendingCollections),
      ),
      _QuickActionData(
        label: l10n.searchCustomers,
        icon: Icons.search_outlined,
        color: Colors.teal,
        onTap: () => context.push(AppRoutes.customerSearch),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.quickActions,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: AppSpacing.xs,
            crossAxisSpacing: AppSpacing.xs,
            childAspectRatio: 1.2,
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return Material(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
              child: InkWell(
                onTap: action.onTap,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: action.color.withValues(alpha: 0.15),
                      child: Icon(action.icon, size: 20, color: action.color),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      action.label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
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
