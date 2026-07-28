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
    final ColorScheme colorScheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final Color onHeader = colorScheme.onPrimary;
    final Color tileIconColor = isDark ? AppColors.paper : AppColors.ink;

    final double totalTargetToday = todayCollected + todayPending;
    final double progress = totalTargetToday > 0
        ? (todayCollected / totalTargetToday).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      children: <Widget>[
        // Hero Collection Target Header Card
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: AppGradients.primaryHeader,
            borderRadius: AppRadii.xlarge,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onTapCard?.call('today'),
              borderRadius: AppRadii.xlarge,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.xs),
                              decoration: BoxDecoration(
                                color: onHeader.withValues(alpha: 0.2),
                                borderRadius: AppRadii.small,
                              ),
                              child: Icon(
                                Icons.payments_rounded,
                                color: onHeader,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              l10n.todayCollections,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: onHeader.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: onHeader.withValues(alpha: 0.2),
                            borderRadius: AppRadii.pill,
                          ),
                          child: AppAnimatedCounter(
                            value: progress * 100,
                            builder: (context, animatedVal) => Text(
                              '${animatedVal.toStringAsFixed(0)}% Done',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: onHeader,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        AppAnimatedCounter(
                          value: todayCollected,
                          builder: (context, animatedVal) => Text(
                            '₹${animatedVal.toStringAsFixed(0)}',
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: onHeader,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        AppAnimatedCounter(
                          value: totalTargetToday,
                          builder: (context, animatedVal) => Text(
                            '/ ₹${animatedVal.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: onHeader.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: AppRadii.pill,
                      child: AppAnimatedCounter(
                        value: progress,
                        builder: (context, animatedVal) => LinearProgressIndicator(
                          value: animatedVal,
                          minHeight: 8,
                          backgroundColor: onHeader.withValues(alpha: 0.25),
                          valueColor: AlwaysStoppedAnimation<Color>(onHeader),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        AppAnimatedCounter(
                          value: todayPending,
                          builder: (context, animatedVal) => Text(
                            'Pending: ₹${animatedVal.toStringAsFixed(0)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: onHeader.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        AppAnimatedCounter(
                          value: successRate,
                          builder: (context, animatedVal) => Text(
                            'Rate: ${animatedVal.toStringAsFixed(1)}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: onHeader.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Grid of Secondary Metrics
        LayoutBuilder(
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
              childAspectRatio: 1.25,
              children: <Widget>[
                AppAnimatedCounter(
                  value: todayPending,
                  builder: (context, animatedVal) => AppStatCard(
                    label: l10n.todayPending,
                    value: '₹${animatedVal.toStringAsFixed(0)}',
                    icon: Icons.pending_actions_rounded,
                    iconColor: tileIconColor,
                    backgroundColor: isDark ? AppColors.accentYellowDark : AppColors.accentYellow,
                    onTap: () => onTapCard?.call('pending'),
                  ),
                ),
                AppAnimatedCounter(
                  value: totalCustomers.toDouble(),
                  builder: (context, animatedVal) => AppStatCard(
                    label: l10n.totalCustomers,
                    value: '${animatedVal.toInt()}',
                    icon: Icons.people_alt_rounded,
                    iconColor: tileIconColor,
                    backgroundColor: isDark ? AppColors.accentBlueDark : AppColors.accentBlue,
                    onTap: () => onTapCard?.call('customers'),
                  ),
                ),
                AppAnimatedCounter(
                  value: outstandingAmount,
                  builder: (context, animatedVal) => AppStatCard(
                    label: l10n.outstanding,
                    value: '₹${animatedVal.toStringAsFixed(0)}',
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: tileIconColor,
                    backgroundColor: isDark ? AppColors.accentPinkDark : AppColors.accentPink,
                    onTap: () => onTapCard?.call('outstanding'),
                  ),
                ),
                AppAnimatedCounter(
                  value: collectionsThisMonth,
                  builder: (context, animatedVal) => AppStatCard(
                    label: l10n.collectionsThisMonth,
                    value: '₹${animatedVal.toStringAsFixed(0)}',
                    icon: Icons.calendar_month_rounded,
                    iconColor: tileIconColor,
                    backgroundColor: isDark ? AppColors.accentMintDark : AppColors.accentMint,
                    onTap: () => onTapCard?.call('monthly'),
                  ),
                ),
                AppAnimatedCounter(
                  value: activeLoans.toDouble(),
                  builder: (context, animatedVal) => AppStatCard(
                    label: l10n.activeLoans,
                    value: '${animatedVal.toInt()}',
                    icon: Icons.article_rounded,
                    iconColor: tileIconColor,
                    backgroundColor: isDark ? AppColors.accentBlueDark : AppColors.accentBlue,
                    onTap: () => onTapCard?.call('active_loans'),
                  ),
                ),
                AppAnimatedCounter(
                  value: completedLoans.toDouble(),
                  builder: (context, animatedVal) => AppStatCard(
                    label: l10n.completedLoans,
                    value: '${animatedVal.toInt()}',
                    icon: Icons.task_alt_rounded,
                    iconColor: tileIconColor,
                    backgroundColor: isDark ? AppColors.accentYellowDark : AppColors.accentYellow,
                    onTap: () => onTapCard?.call('completed_loans'),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
