import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// A dependency-free bar chart shared by the Daily, Weekly, and Monthly
/// Collection Trend charts. Each bucket draws the due amount as a muted
/// track and the collected amount as a filled bar.
class ReportTrendChart extends StatelessWidget {
  const ReportTrendChart({
    required this.points,
    required this.bucketLabel,
    this.semanticSummary,
    super.key,
  });

  final String Function(DateTime bucketStart) bucketLabel;
  final List<TrendPoint> points;
  final String? semanticSummary;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).noCollectionsInWindow));
    }
    final ThemeData theme = Theme.of(context);
    final int maxValue = points.fold(
      1,
      (int max, TrendPoint point) => math.max(
        max,
        math.max(point.dueAmountMinor, point.collectedAmountMinor),
      ),
    );
    final bool dense = points.length > 12;
    return Semantics(
      label:
          semanticSummary ??
          'Collection trend chart with ${points.length} periods',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final TrendPoint point in points)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: dense ? 1 : AppSpacing.xxs,
                        ),
                        child: _Bar(
                          dueFraction: point.dueAmountMinor / maxValue,
                          collectedFraction:
                              point.collectedAmountMinor / maxValue,
                          trackColor: theme.colorScheme.surfaceContainerHighest,
                          fillColor: theme.colorScheme.primary,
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

class _Bar extends StatelessWidget {
  const _Bar({
    required this.dueFraction,
    required this.collectedFraction,
    required this.trackColor,
    required this.fillColor,
  });

  final double collectedFraction;
  final double dueFraction;
  final Color fillColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomCenter,
    children: <Widget>[
      FractionallySizedBox(
        heightFactor: dueFraction.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: AppRadii.small,
          ),
          child: const SizedBox.expand(),
        ),
      ),
      FractionallySizedBox(
        heightFactor: collectedFraction.clamp(0.0, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: AppRadii.small,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    ],
  );
}
