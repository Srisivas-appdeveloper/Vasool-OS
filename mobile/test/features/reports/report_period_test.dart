import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';

void main() {
  final DateTime now = DateTime(2026, 7, 24, 15, 30);

  test('today resolves to a single UTC day', () {
    final ReportDateRange range = ReportDateRange.today(now);

    expect(range.startDate, DateTime.utc(2026, 7, 24));
    expect(range.endDate, DateTime.utc(2026, 7, 24));
    expect(range.dayCount, 1);
  });

  test('yesterday resolves to the day before today', () {
    final ReportDateRange range = ReportDateRange.yesterday(now);

    expect(range.startDate, DateTime.utc(2026, 7, 23));
    expect(range.endDate, DateTime.utc(2026, 7, 23));
  });

  test('this week runs Monday through Sunday', () {
    final ReportDateRange range = ReportDateRange.thisWeek(now);

    expect(range.startDate, DateTime.utc(2026, 7, 20));
    expect(range.endDate, DateTime.utc(2026, 7, 26));
    expect(range.dayCount, 7);
  });

  test('last week is the seven days before this week', () {
    final ReportDateRange range = ReportDateRange.lastWeek(now);

    expect(range.startDate, DateTime.utc(2026, 7, 13));
    expect(range.endDate, DateTime.utc(2026, 7, 19));
  });

  test('this month covers the calendar month', () {
    final ReportDateRange range = ReportDateRange.thisMonth(now);

    expect(range.startDate, DateTime.utc(2026, 7));
    expect(range.endDate, DateTime.utc(2026, 7, 31));
  });

  test('last month covers the previous calendar month', () {
    final ReportDateRange range = ReportDateRange.lastMonth(now);

    expect(range.startDate, DateTime.utc(2026, 6));
    expect(range.endDate, DateTime.utc(2026, 6, 30));
  });

  test('last month rolls back across a year boundary', () {
    final ReportDateRange range = ReportDateRange.lastMonth(
      DateTime(2026, 1, 15),
    );

    expect(range.startDate, DateTime.utc(2025, 12));
    expect(range.endDate, DateTime.utc(2025, 12, 31));
  });

  test('custom range normalizes to whole days', () {
    final ReportDateRange range = ReportDateRange.custom(
      startDate: DateTime(2026, 7, 1, 9),
      endDate: DateTime(2026, 7, 15, 22),
    );

    expect(range.period, ReportPeriod.custom);
    expect(range.startDate, DateTime.utc(2026, 7));
    expect(range.endDate, DateTime.utc(2026, 7, 15));
    expect(range.dayCount, 15);
  });

  test('fromPeriod falls back to today for custom', () {
    final ReportDateRange range = ReportDateRange.fromPeriod(
      ReportPeriod.custom,
      now,
    );

    expect(range.startDate, DateTime.utc(2026, 7, 24));
  });
}
