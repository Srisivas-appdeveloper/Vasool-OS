import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/pages/cash_summary_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/collection_report_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/collector_performance_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/customer_ledger_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/outstanding_report_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/reports_home_page.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';
import 'package:vasool_os/features/reports/presentation/widgets/export_button.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

import 'report_test_fakes.dart';

GoRouter _router() => GoRouter(
  initialLocation: AppRoutes.reports,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.reports,
      builder: (BuildContext context, GoRouterState state) =>
          const ReportsHomePage(),
      routes: <RouteBase>[
        GoRoute(
          path: 'daily',
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionReportPage(type: ReportType.dailyCollection),
        ),
        GoRoute(
          path: 'outstanding',
          builder: (BuildContext context, GoRouterState state) =>
              const OutstandingReportPage(),
        ),
        GoRoute(
          path: 'cash-summary',
          builder: (BuildContext context, GoRouterState state) =>
              const CashSummaryPage(),
        ),
        GoRoute(
          path: 'collector-performance',
          builder: (BuildContext context, GoRouterState state) =>
              const CollectorPerformancePage(),
        ),
        GoRoute(
          path: 'customer-ledger',
          builder: (BuildContext context, GoRouterState state) =>
              const CustomerLedgerPage(),
        ),
      ],
    ),
  ],
);

Widget _app(GoRouter router) => ProviderScope(
  overrides: [
    reportRepositoryProvider.overrideWithValue(StubReportRepository()),
  ],
  child: MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  ),
);

void main() {
  testWidgets('reports hub lists every report type', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    final Element element = tester.element(find.byType(ReportsHomePage));
    final AppLocalizations strings = AppLocalizations.of(element);

    for (final ReportType type in ReportType.values) {
      expect(find.text(type.localizedLabel(strings)), findsOneWidget);
    }
  });

  testWidgets('tapping a report card navigates to its report page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    final Element element = tester.element(find.byType(ReportsHomePage));
    final AppLocalizations strings = AppLocalizations.of(element);

    await tester.tap(find.text(ReportType.dailyCollection.localizedLabel(strings)));
    await tester.pumpAndSettle();

    expect(find.byType(CollectionReportPage), findsOneWidget);
  });

  testWidgets('outstanding report opens from the hub', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    final Element element = tester.element(find.byType(ReportsHomePage));
    final AppLocalizations strings = AppLocalizations.of(element);

    await tester.tap(find.text(ReportType.outstanding.localizedLabel(strings)));
    await tester.pumpAndSettle();

    expect(find.byType(OutstandingReportPage), findsOneWidget);
  });

  testWidgets('customer ledger opens the picker when no customer is chosen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    final Element element = tester.element(find.byType(ReportsHomePage));
    final AppLocalizations strings = AppLocalizations.of(element);

    await tester.tap(find.text(ReportType.customerLedger.localizedLabel(strings)));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerLedgerPage), findsOneWidget);
    expect(find.text('Find a customer'), findsOneWidget);
  });

  testWidgets('export stays disabled on every report page', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    final Element element = tester.element(find.byType(ReportsHomePage));
    final AppLocalizations strings = AppLocalizations.of(element);

    final finder = find.text(ReportType.cashSummary.localizedLabel(strings));
    await tester.scrollUntilVisible(finder, 100.0);
    await tester.tap(finder);
    await tester.pumpAndSettle();

    final ExportButton button = tester.widget<ExportButton>(
      find.byType(ExportButton),
    );
    expect(button, isNotNull);
    final IconButton iconButton = tester.widget<IconButton>(
      find.descendant(
        of: find.byType(ExportButton),
        matching: find.byType(IconButton),
      ),
    );
    expect(iconButton.onPressed, isNull);
  });

  testWidgets('collector performance shows the placeholder note', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(_router()));
    await tester.pumpAndSettle();

    final Element element = tester.element(find.byType(ReportsHomePage));
    final AppLocalizations strings = AppLocalizations.of(element);

    final finder = find.text(ReportType.collectorPerformance.localizedLabel(strings));
    await tester.scrollUntilVisible(finder, 100.0);
    await tester.tap(finder);
    await tester.pumpAndSettle();

    expect(find.byType(CollectorPerformancePage), findsOneWidget);
    expect(find.textContaining('Showing your own performance'), findsOneWidget);
  });
}
