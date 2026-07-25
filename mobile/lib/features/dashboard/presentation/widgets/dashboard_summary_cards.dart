import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class DashboardSummaryCards extends StatelessWidget {
  const DashboardSummaryCards({
    required this.todayCollected,
    required this.todayPending,
    required this.totalCustomers,
    required this.outstandingAmount,
    required this.collectionsThisMonth,
    required this.successRate,
    required this.activeLoans,
    required this.completedLoans,
    this.onTapCard,
    super.key,
  });

  final double todayCollected;
  final double todayPending;
  final int totalCustomers;
  final double outstandingAmount;
  final double collectionsThisMonth;
  final double successRate;
  final int activeLoans;
  final int completedLoans;
  final ValueChanged<String>? onTapCard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final int crossAxisCount = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 600
                ? 3
                : 2;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 1.6,
          children: [
            _SummaryCard(
              title: l10n.todayCollections,
              value: '₹${todayCollected.toStringAsFixed(0)}',
              icon: Icons.payments_outlined,
              iconColor: colorScheme.primary,
              backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.4),
              onTap: () => onTapCard?.call('today'),
            ),
            _SummaryCard(
              title: l10n.todayPending,
              value: '₹${todayPending.toStringAsFixed(0)}',
              icon: Icons.pending_actions_outlined,
              iconColor: colorScheme.error,
              backgroundColor: colorScheme.errorContainer.withValues(alpha: 0.4),
              onTap: () => onTapCard?.call('pending'),
            ),
            _SummaryCard(
              title: l10n.totalCustomers,
              value: '$totalCustomers',
              icon: Icons.people_alt_outlined,
              iconColor: colorScheme.tertiary,
              backgroundColor: colorScheme.tertiaryContainer.withValues(alpha: 0.4),
              onTap: () => onTapCard?.call('customers'),
            ),
            _SummaryCard(
              title: l10n.outstanding,
              value: '₹${outstandingAmount.toStringAsFixed(0)}',
              icon: Icons.account_balance_wallet_outlined,
              iconColor: Colors.orange,
              backgroundColor: Colors.orange.withValues(alpha: 0.15),
              onTap: () => onTapCard?.call('outstanding'),
            ),
            _SummaryCard(
              title: l10n.collectionsThisMonth,
              value: '₹${collectionsThisMonth.toStringAsFixed(0)}',
              icon: Icons.calendar_month_outlined,
              iconColor: Colors.teal,
              backgroundColor: Colors.teal.withValues(alpha: 0.15),
              onTap: () => onTapCard?.call('monthly'),
            ),
            _SummaryCard(
              title: l10n.successRate,
              value: '${successRate.toStringAsFixed(1)}%',
              icon: Icons.trending_up_rounded,
              iconColor: Colors.green,
              backgroundColor: Colors.green.withValues(alpha: 0.15),
              onTap: () => onTapCard?.call('success_rate'),
            ),
            _SummaryCard(
              title: l10n.activeLoans,
              value: '$activeLoans',
              icon: Icons.article_outlined,
              iconColor: colorScheme.secondary,
              backgroundColor: colorScheme.secondaryContainer.withValues(alpha: 0.4),
              onTap: () => onTapCard?.call('active_loans'),
            ),
            _SummaryCard(
              title: l10n.completedLoans,
              value: '$completedLoans',
              icon: Icons.task_alt_outlined,
              iconColor: Colors.blueGrey,
              backgroundColor: Colors.blueGrey.withValues(alpha: 0.15),
              onTap: () => onTapCard?.call('completed_loans'),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(icon, size: 20, color: iconColor),
                ],
              ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 300),
                builder: (context, opacity, child) {
                  return Opacity(
                    opacity: opacity,
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: iconColor,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
