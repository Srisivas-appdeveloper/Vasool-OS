import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Bar chart for the Customer Growth chart: bar height tracks the running
/// total of customers, with the new-customer count for that bucket shown as
/// a highlighted segment at the top.
class CustomerGrowthChart extends StatelessWidget {
  const CustomerGrowthChart({
    required this.points,
    required this.bucketLabel,
    super.key,
  });

  final String Function(DateTime bucketStart) bucketLabel;
  final List<CustomerGrowthPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noCustomerGrowthData));
    }
    final ThemeData theme = Theme.of(context);
    final int maxTotal = points.fold(
      1,
      (int max, CustomerGrowthPoint point) =>
          math.max(max, point.totalCustomerCount),
    );
    final bool dense = points.length > 12;
    return Semantics(
      label: 'Customer growth chart with ${points.length} periods',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final CustomerGrowthPoint point in points)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: dense ? 1 : AppSpacing.xxs,
                        ),
                        child: _GrowthBar(
                          totalFraction: point.totalCustomerCount / maxTotal,
                          newFraction: point.newCustomerCount / maxTotal,
                          baseColor: theme.colorScheme.surfaceContainerHighest,
                          highlightColor: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  bucketLabel(points.first.bucketStart),
                  style: theme.textTheme.labelSmall,
                ),
                if (points.length > 1)
                  Text(
                    bucketLabel(points.last.bucketStart),
                    style: theme.textTheme.labelSmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GrowthBar extends StatelessWidget {
  const _GrowthBar({
    required this.totalFraction,
    required this.newFraction,
    required this.baseColor,
    required this.highlightColor,
  });

  final Color baseColor;
  final Color highlightColor;
  final double newFraction;
  final double totalFraction;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: totalFraction.clamp(0.0, 1.0),
    child: Column(
      children: <Widget>[
        Expanded(
          flex: (100 - (newFraction / totalFraction.clamp(0.0001, 1.0) * 100))
              .clamp(1, 99)
              .round(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: AppRadii.small,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        Expanded(
          flex: (newFraction / totalFraction.clamp(0.0001, 1.0) * 100)
              .clamp(1, 99)
              .round(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: highlightColor,
              borderRadius: AppRadii.small,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ],
    ),
  );
}
