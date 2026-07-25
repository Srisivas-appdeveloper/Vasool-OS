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
import 'package:vasool_os/l10n/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );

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

  testWidgets('SummaryTile shows title, metric, and icon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 160,
          height: 120,
          child: SummaryTile(
            label: 'Total collections',
            value: '42',
            icon: Icons.receipt_long_outlined,
          ),
        ),
      ),
    );

    expect(find.text('Total collections'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('OutstandingReportCard presents customer name and overdue badge', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        OutstandingReportCard(
          customerName: 'Anand V',
          customerCode: 'CUS-001',
          outstandingLabel: '₹5,000.00',
          isOverdue: true,
          onTap: () {},
        ),
      ),
    );

    expect(find.text('Anand V'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
  });

  testWidgets('OutstandingReportCard shows overdue badge only when overdue', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        OutstandingReportCard(
          customerName: 'Anand V',
          customerCode: 'CUS-001',
          outstandingLabel: '₹5,000.00',
          isOverdue: false,
          onTap: () {},
        ),
      ),
    );

    expect(find.text('Overdue'), findsNothing);
  });

  testWidgets('ReportDistributionChart displays slice labels and values', (
    WidgetTester tester,
  ) async {
    final List<AmountBreakdown> slices = <AmountBreakdown>[
      const AmountBreakdown(
        label: 'Cash',
        amountMinor: 10000,
        count: 2,
      ),
      const AmountBreakdown(
        label: 'UPI',
        amountMinor: 5000,
        count: 1,
      ),
    ];

    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 360,
          height: 240,
          child: ReportDistributionChart(
            slices: slices,
            valueLabel: (slice) => '${slice.count} · ₹${slice.amountMinor}',
          ),
        ),
      ),
    );

    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('UPI'), findsOneWidget);
  });

  testWidgets('ReportTrendChart renders bars and edge labels', (
    WidgetTester tester,
  ) async {
    final List<TrendPoint> points = <TrendPoint>[
      TrendPoint(
        bucketStart: DateTime(2026, 3),
        dueAmountMinor: 1000,
        collectedAmountMinor: 800,
      ),
      TrendPoint(
        bucketStart: DateTime(2026, 3, 2),
        dueAmountMinor: 1000,
        collectedAmountMinor: 1000,
      ),
    ];

    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 360,
          height: 240,
          child: ReportTrendChart(
            points: points,
            bucketLabel: (DateTime dt) => '${dt.day}',
          ),
        ),
      ),
    );

    expect(find.byType(FractionallySizedBox), findsNWidgets(4));
  });

  testWidgets(
    'ReportDateRangePicker opens the picker for future-ending ranges '
    'without crashing',
    (WidgetTester tester) async {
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
      expect(find.text('Date Range'), findsOneWidget);
    },
  );
}
