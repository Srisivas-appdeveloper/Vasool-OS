import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Horizontal proportion bars shared by the Outstanding Breakdown, Payment
/// Status Breakdown, and Cash Summary charts.
class ReportDistributionChart extends StatelessWidget {
  const ReportDistributionChart({
    required this.slices,
    required this.valueLabel,
    super.key,
  });

  final List<AmountBreakdown> slices;
  final String Function(AmountBreakdown slice) valueLabel;

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).nothingToShowYet));
    }
    final ThemeData theme = Theme.of(context);
    final int maxAmount = slices.fold(
      1,
      (int max, AmountBreakdown slice) => math.max(max, slice.amountMinor),
    );
    return ListView.separated(
      itemCount: slices.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final AmountBreakdown slice = slices[index];
        return Semantics(
          label: '${slice.label}: ${valueLabel(slice)}',
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(slice.label, style: theme.textTheme.bodyMedium),
                    Text(valueLabel(slice), style: theme.textTheme.labelLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                ClipRRect(
                  borderRadius: AppRadii.small,
                  child: LinearProgressIndicator(
                    value: slice.amountMinor / maxAmount,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
