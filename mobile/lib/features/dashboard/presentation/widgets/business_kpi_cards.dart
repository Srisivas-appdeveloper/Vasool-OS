import 'package:flutter/material.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class BusinessKpiCards extends StatelessWidget {
  const BusinessKpiCards({required this.kpis, super.key});

  final BusinessKpi kpis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final entries = [
      (
        l10n.recoveryRate,
        '${kpis.recoveryPercentage.toStringAsFixed(1)}%',
        Icons.trending_up,
        AppColors.collected,
      ),
      (
        l10n.collectionEfficiency,
        '${kpis.collectionEfficiencyPercentage.toStringAsFixed(1)}%',
        Icons.speed,
        AppColors.info,
      ),
      (
        l10n.averageCollection,
        '₹${kpis.averageCollection.toStringAsFixed(0)}',
        Icons.payments_outlined,
        AppColors.accentPurple,
      ),
      (
        l10n.averageEmi,
        '₹${kpis.averageEmi.toStringAsFixed(0)}',
        Icons.account_balance_outlined,
        AppColors.pending,
      ),
      (
        l10n.loanCompletionRate,
        '${kpis.loanCompletionPercentage.toStringAsFixed(1)}%',
        Icons.task_alt,
        AppColors.accentTeal,
      ),
      (
        l10n.monthlyGrowth,
        '${kpis.monthlyGrowthPercentage.toStringAsFixed(1)}%',
        Icons.bar_chart,
        AppColors.accentIndigo,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.businessKpis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.xs,
          crossAxisSpacing: AppSpacing.xs,
          childAspectRatio: 2.4,
          children: entries.map((e) {
            final (label, value, icon, color) = e;
            return _KpiTile(
              label: label,
              value: value,
              icon: icon,
              color: color,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final Color color;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          overflow: TextOverflow.ellipsis,
                        ),
                    maxLines: 1,
                  ),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
