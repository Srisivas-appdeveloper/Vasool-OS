import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Today's collection progress, styled as the same gradient hero card used
/// on the dashboard (`AppGradients.primaryHeader`), with count-up numbers.
class CollectionProgressBar extends StatelessWidget {
  const CollectionProgressBar({
    required this.completed,
    required this.total,
    this.collectedAmountMinor,
    this.pendingAmountMinor,
    this.money,
    super.key,
  });

  final int completed;
  final int total;
  final int? collectedAmountMinor;
  final int? pendingAmountMinor;
  final String Function(double majorUnits)? money;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Text/icons here sit on a fixed brand gradient (AppGradients.primaryHeader),
    // not a theme surface, so `onPrimary` is the correct ColorScheme role —
    // guaranteed to contrast against a primary-seeded gradient in both themes.
    final Color onHeader = theme.colorScheme.onPrimary;
    final double fraction = total == 0 ? 0 : (completed / total).clamp(0, 1);

    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  strings.todaysProgress,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onHeader.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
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
                  child: AppAnimatedAmount(
                    value: fraction * 100,
                    format: (double v) => '${v.toStringAsFixed(0)}% Done',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: onHeader,
                      fontWeight: FontWeight.w700,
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
                AppAnimatedAmount(
                  value: completed.toDouble(),
                  format: (double v) => '${v.round()}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: onHeader,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '/ $total',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onHeader.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: fraction),
              duration: AppDurations.slow,
              curve: AppCurves.decelerate,
              builder: (BuildContext context, double value, Widget? child) =>
                  ClipRRect(
                    borderRadius: AppRadii.pill,
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: onHeader.withValues(alpha: 0.25),
                      valueColor: AlwaysStoppedAnimation<Color>(onHeader),
                    ),
                  ),
            ),
            if (money != null &&
                collectedAmountMinor != null &&
                pendingAmountMinor != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  AppAnimatedAmount(
                    value: collectedAmountMinor! / 100,
                    format: (double v) => money!(v),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: onHeader.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  AppAnimatedAmount(
                    value: pendingAmountMinor! / 100,
                    format: (double v) => money!(v),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: onHeader.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
