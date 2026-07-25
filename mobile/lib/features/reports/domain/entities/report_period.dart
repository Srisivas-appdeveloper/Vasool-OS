import 'package:equatable/equatable.dart';

enum ReportPeriod {
  today,
  yesterday,
  thisWeek,
  lastWeek,
  thisMonth,
  lastMonth,
  custom,
}

/// An inclusive, UTC-normalized date range driving every report query.
final class ReportDateRange extends Equatable {
  const ReportDateRange({
    required this.period,
    required this.startDate,
    required this.endDate,
  });

  factory ReportDateRange.today(DateTime now) {
    final DateTime day = _date(now);
    return ReportDateRange(
      period: ReportPeriod.today,
      startDate: day,
      endDate: day,
    );
  }

  factory ReportDateRange.yesterday(DateTime now) {
    final DateTime day = _date(now).subtract(const Duration(days: 1));
    return ReportDateRange(
      period: ReportPeriod.yesterday,
      startDate: day,
      endDate: day,
    );
  }

  factory ReportDateRange.thisWeek(DateTime now) {
    final DateTime monday = _mondayOf(now);
    return ReportDateRange(
      period: ReportPeriod.thisWeek,
      startDate: monday,
      endDate: monday.add(const Duration(days: 6)),
    );
  }

  factory ReportDateRange.lastWeek(DateTime now) {
    final DateTime monday = _mondayOf(now).subtract(const Duration(days: 7));
    return ReportDateRange(
      period: ReportPeriod.lastWeek,
      startDate: monday,
      endDate: monday.add(const Duration(days: 6)),
    );
  }

  factory ReportDateRange.thisMonth(DateTime now) => ReportDateRange(
    period: ReportPeriod.thisMonth,
    startDate: DateTime.utc(now.year, now.month),
    endDate: DateTime.utc(now.year, now.month + 1, 0),
  );

  factory ReportDateRange.lastMonth(DateTime now) => ReportDateRange(
    period: ReportPeriod.lastMonth,
    startDate: DateTime.utc(now.year, now.month - 1),
    endDate: DateTime.utc(now.year, now.month, 0),
  );

  factory ReportDateRange.custom({
    required DateTime startDate,
    required DateTime endDate,
  }) => ReportDateRange(
    period: ReportPeriod.custom,
    startDate: _date(startDate),
    endDate: _date(endDate),
  );

  factory ReportDateRange.fromPeriod(ReportPeriod period, DateTime now) =>
      switch (period) {
        ReportPeriod.today => ReportDateRange.today(now),
        ReportPeriod.yesterday => ReportDateRange.yesterday(now),
        ReportPeriod.thisWeek => ReportDateRange.thisWeek(now),
        ReportPeriod.lastWeek => ReportDateRange.lastWeek(now),
        ReportPeriod.thisMonth => ReportDateRange.thisMonth(now),
        ReportPeriod.lastMonth => ReportDateRange.lastMonth(now),
        ReportPeriod.custom => ReportDateRange.today(now),
      };

  final DateTime endDate;
  final ReportPeriod period;
  final DateTime startDate;

  int get dayCount => endDate.difference(startDate).inDays + 1;

  static DateTime _date(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);

  static DateTime _mondayOf(DateTime now) {
    final DateTime day = _date(now);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  @override
  List<Object?> get props => <Object?>[period, startDate, endDate];
}
