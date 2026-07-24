import 'package:flutter/material.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Period selector for reports: Today, Yesterday, This Week, Last Week,
/// This Month, Last Month, and a custom range picked through the Material
/// date range dialog.
class ReportDateRangePicker extends StatelessWidget {
  const ReportDateRangePicker({
    required this.range,
    required this.onPeriodSelected,
    required this.onCustomRangeSelected,
    super.key,
  });

  final ValueChanged<DateTimeRange> onCustomRangeSelected;
  final ValueChanged<ReportPeriod> onPeriodSelected;
  final ReportDateRange range;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: <Widget>[
        for (final ReportPeriod period in ReportPeriod.values) ...<Widget>[
          ChoiceChip(
            label: Text(_label(period)),
            selected: range.period == period,
            onSelected: (_) => _select(context, period),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ],
    ),
  );

  String _label(ReportPeriod period) => switch (period) {
    ReportPeriod.today => 'Today',
    ReportPeriod.yesterday => 'Yesterday',
    ReportPeriod.thisWeek => 'This week',
    ReportPeriod.lastWeek => 'Last week',
    ReportPeriod.thisMonth => 'This month',
    ReportPeriod.lastMonth => 'Last month',
    ReportPeriod.custom => 'Custom',
  };

  Future<void> _select(BuildContext context, ReportPeriod period) async {
    if (period != ReportPeriod.custom) {
      onPeriodSelected(period);
      return;
    }
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 3);
    final DateTime lastDate = DateTime(now.year, now.month, now.day);
    // The active range can end in the future (this week / this month), so it
    // must be clamped into the picker's bounds before being used as initial.
    DateTime clamp(DateTime value) => value.isBefore(firstDate)
        ? firstDate
        : value.isAfter(lastDate)
        ? lastDate
        : value;
    final DateTime initialStart = clamp(range.startDate);
    final DateTime initialEnd = clamp(range.endDate);
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: DateTimeRange(
        start: initialStart,
        end: initialEnd.isBefore(initialStart) ? initialStart : initialEnd,
      ),
      helpText: 'Select report period',
    );
    if (picked != null) {
      onCustomRangeSelected(picked);
    }
  }
}
