import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/presentation/widgets/date_range_picker.dart';
import 'package:vasool_os/features/reports/presentation/widgets/outstanding_card.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_card.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_distribution_chart.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_trend_chart.dart';
import 'package:vasool_os/features/reports/presentation/widgets/summary_tile.dart';

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('ReportCard shows title, description, and fires onTap', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 200,
          height: 160,
          child: ReportCard(
            icon: Icons.today_outlined,
            title: 'Daily collection report',
            description: "Today's collections against target",
            onTap: () => taps++,
          ),
        ),
      ),
    );

    expect(find.text('Daily collection report'), findsOneWidget);
    await tester.tap(find.byType(ReportCard));
    expect(taps, 1);
  });

  testWidgets('SummaryTile fits a tight phone grid tile without overflowing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 180,
          height: 126,
          child: SummaryTile(
            label: 'Total collections',
            value: '128',
            icon: Icons.receipt_long_outlined,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('128'), findsOneWidget);
  });

  testWidgets('OutstandingReportCard shows overdue badge only when overdue', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const OutstandingReportCard(
          customerName: 'Anbu Selvan',
          customerCode: 'CUS-0001',
          outstandingLabel: '₹5,000',
          isOverdue: true,
        ),
      ),
    );

    expect(find.text('Overdue'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        const OutstandingReportCard(
          customerName: 'Anbu Selvan',
          customerCode: 'CUS-0001',
          outstandingLabel: '₹5,000',
          isOverdue: false,
        ),
      ),
    );

    expect(find.text('Overdue'), findsNothing);
  });

  testWidgets('ReportTrendChart renders bars and edge labels', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 320,
          height: 200,
          child: ReportTrendChart(
            points: <TrendPoint>[
              for (int day = 18; day <= 24; day++)
                TrendPoint(
                  bucketStart: DateTime.utc(2026, 7, day),
                  dueAmountMinor: 7000,
                  collectedAmountMinor: day.isEven ? 5000 : 0,
                ),
            ],
            bucketLabel: (DateTime bucket) => 'Jul ${bucket.day}',
          ),
        ),
      ),
    );

    expect(find.text('Jul 18'), findsOneWidget);
    expect(find.text('Jul 24'), findsOneWidget);
  });

  testWidgets('ReportDistributionChart shows labels and values', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 320,
          height: 300,
          child: ReportDistributionChart(
            slices: const <AmountBreakdown>[
              AmountBreakdown(label: 'Cash', count: 3, amountMinor: 900000),
              AmountBreakdown(label: 'UPI', count: 1, amountMinor: 120000),
            ],
            valueLabel: (AmountBreakdown slice) => '${slice.count}',
          ),
        ),
      ),
    );

    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
  });

  testWidgets(
    'ReportDateRangePicker opens the picker for future-ending ranges '
    'without crashing',
    (WidgetTester tester) async {
      // Regression covered in the dashboard module: "this week" ends on a
      // future Sunday, which trips showDateRangePicker's
      // initialDateRange-after-lastDate assertion unless clamped.
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: ReportDateRangePicker(
              range: ReportDateRange.thisWeek(DateTime.now()),
              onPeriodSelected: (_) {},
              onCustomRangeSelected: (_) {},
            ),
          ),
        ),
      );

      await tester.ensureVisible(find.text('Custom'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Select report period'), findsOneWidget);
    },
  );
}
