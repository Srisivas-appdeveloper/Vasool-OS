import 'package:flutter/material.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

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
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final ReportPeriod period in ReportPeriod.values) ...<Widget>[
            ChoiceChip(
              label: Text(_label(period, strings)),
              selected: range.period == period,
              onSelected: (_) => _select(context, period),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }

  String _label(ReportPeriod period, AppLocalizations strings) => switch (period) {
    ReportPeriod.today => strings.today,
    ReportPeriod.yesterday => strings.yesterday,
    ReportPeriod.thisWeek => strings.thisWeek,
    ReportPeriod.lastWeek => strings.thisWeek,
    ReportPeriod.thisMonth => strings.thisMonth,
    ReportPeriod.lastMonth => strings.thisMonth,
    ReportPeriod.custom => strings.custom,
  };

  Future<void> _select(BuildContext context, ReportPeriod period) async {
    final strings = AppLocalizations.of(context);
    if (period != ReportPeriod.custom) {
      onPeriodSelected(period);
      return;
    }
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 3);
    final DateTime lastDate = DateTime(now.year, now.month, now.day);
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
      helpText: strings.dateRange,
    );
    if (picked != null) {
      onCustomRangeSelected(picked);
    }
  }
}
