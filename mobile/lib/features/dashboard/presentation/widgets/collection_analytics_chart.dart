import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// A lightweight, offline-capable collection analytics section.
/// Uses Flutter's CustomPaint canvas — no external chart libraries needed.
class CollectionAnalyticsChart extends StatefulWidget {
  const CollectionAnalyticsChart({
    required this.trendPoints,
    required this.statusBreakdown,
    super.key,
  });

  final List<TrendPoint> trendPoints;
  final List<AmountBreakdown> statusBreakdown;

  @override
  State<CollectionAnalyticsChart> createState() =>
      _CollectionAnalyticsChartState();
}

class _CollectionAnalyticsChartState extends State<CollectionAnalyticsChart> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.collectionAnalytics,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            _TabChip(
              label: l10n.daily,
              selected: _selectedTab == 0,
              onTap: () => setState(() => _selectedTab = 0),
            ),
            const SizedBox(width: AppSpacing.xs),
            _TabChip(
              label: l10n.pending,
              selected: _selectedTab == 1,
              onTap: () => setState(() => _selectedTab = 1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _selectedTab == 0
              ? _TrendBarChart(
                  key: const ValueKey('trend'),
                  points: widget.trendPoints,
                )
              : _StatusPieChart(
                  key: const ValueKey('status'),
                  breakdown: widget.statusBreakdown,
                ),
        ),
      ],
    );
  }
}

// ─── Trend Bar Chart ─────────────────────────────────────────────────────────

class _TrendBarChart extends StatelessWidget {
  const _TrendBarChart({required this.points, super.key});
  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return _EmptyChart(message: AppLocalizations.of(context).noReportData);
    }

    final colorScheme = Theme.of(context).colorScheme;
    final maxValue = points
        .map((p) => math.max(p.dueAmountMinor, p.collectedAmountMinor))
        .reduce(math.max)
        .toDouble();

    return SizedBox(
      height: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((point) {
          final dueH = maxValue > 0
              ? (point.dueAmountMinor / maxValue) * 140
              : 0.0;
          final colH = maxValue > 0
              ? (point.collectedAmountMinor / maxValue) * 140
              : 0.0;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        height: dueH,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                      ),
                      Container(
                        height: colH,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _label(point.bucketStart),
                    style: const TextStyle(fontSize: 9),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _label(DateTime date) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return days[date.weekday - 1];
  }
}

// ─── Status Breakdown ────────────────────────────────────────────────────────

class _StatusPieChart extends StatelessWidget {
  const _StatusPieChart({required this.breakdown, super.key});
  final List<AmountBreakdown> breakdown;

  static const _colors = [
    AppColors.collected,
    AppColors.pending,
    AppColors.overdue,
    AppColors.info,
    AppColors.accentPurple,
  ];

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty) {
      return _EmptyChart(message: AppLocalizations.of(context).noReportData);
    }

    final total = breakdown.fold<int>(0, (sum, b) => sum + b.amountMinor);

    return Row(
      children: [
        Expanded(
          child: CustomPaint(
            size: const Size(120, 120),
            painter: _PiePainter(
              segments: breakdown
                  .asMap()
                  .entries
                  .map((e) => _PieSegment(
                        fraction: total > 0 ? e.value.amountMinor / total : 0,
                        color: _colors[e.key % _colors.length],
                      ))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: breakdown.asMap().entries.map((e) {
            final pct = total > 0 ? (e.value.amountMinor / total * 100) : 0;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _colors[e.key % _colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${e.value.label} ${pct.toStringAsFixed(0)}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _PieSegment {
  const _PieSegment({required this.fraction, required this.color});
  final Color color;
  final double fraction;
}

class _PiePainter extends CustomPainter {
  const _PiePainter({required this.segments});
  final List<_PieSegment> segments;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    double startAngle = -math.pi / 2;
    final paint = Paint()..style = PaintingStyle.fill;

    for (final seg in segments) {
      final sweepAngle = 2 * math.pi * seg.fraction;
      paint.color = seg.color;
      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.segments != segments;
}

// ─── Helpers ─────────────────────────────────────────────────────────────────

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? colorScheme.onPrimary : null,
          ),
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 120,
        child: Center(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
}
