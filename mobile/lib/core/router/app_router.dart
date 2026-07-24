import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/widgets/responsive_navigation_shell.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/authentication/presentation/pages/authentication_splash_page.dart';
import 'package:vasool_os/features/authentication/presentation/pages/login_page.dart';
import 'package:vasool_os/features/authentication/presentation/widgets/logout_button.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_calendar_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_details_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_history_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/offline_queue_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/payment_entry_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/pending_collections_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/today_collections_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/add_customer_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_details_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_list_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_search_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/edit_customer_page.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/pages/cash_summary_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/collection_report_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/collector_performance_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/customer_ledger_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/outstanding_report_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/reports_home_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/presentation/module_boundary_page.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final AsyncValue<AuthSession?> authentication = ref.watch(
    authenticationControllerProvider,
  );

  return GoRouter(
    initialLocation: AppRoutes.dashboard,
    redirect: (BuildContext context, GoRouterState state) {
      final bool isLoading = authentication is AsyncLoading<AuthSession?>;
      final bool hasSession = switch (authentication) {
        AsyncData<AuthSession?>(value: final AuthSession? value) =>
          value != null,
        _ => false,
      };
      final bool isSplash = state.matchedLocation == AppRoutes.splash;
      final bool isAuthentication =
          state.matchedLocation == AppRoutes.authentication;

      if (isLoading) {
        return isSplash || isAuthentication ? null : AppRoutes.splash;
      }
      if (!hasSession) {
        return isAuthentication ? null : AppRoutes.authentication;
      }
      if (isSplash || isAuthentication) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        name: AppRouteNames.splash,
        builder: (BuildContext context, GoRouterState state) =>
            const AuthenticationSplashPage(),
      ),
      GoRoute(
        path: AppRoutes.authentication,
        name: AppRouteNames.authentication,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => ResponsiveNavigationShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          _branch(
            path: AppRoutes.dashboard,
            name: AppRouteNames.dashboard,
            icon: Icons.dashboard_outlined,
            title: (AppLocalizations value) => value.dashboard,
          ),
          _customerBranch(),
          _collectionBranch(),
          _reportsBranch(),
          _branch(
            path: AppRoutes.settings,
            name: AppRouteNames.settings,
            icon: Icons.settings_outlined,
            title: (AppLocalizations value) => value.settings,
          ),
        ],
      ),
    ],
  );
});

StatefulShellBranch _customerBranch() => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.customers,
      name: AppRouteNames.customers,
      builder: (BuildContext context, GoRouterState state) =>
          const CustomerListPage(),
      routes: <RouteBase>[
        GoRoute(
          path: 'search',
          name: AppRouteNames.customerSearch,
          builder: (BuildContext context, GoRouterState state) =>
              const CustomerSearchPage(),
        ),
        GoRoute(
          path: 'new',
          name: AppRouteNames.customerAdd,
          builder: (BuildContext context, GoRouterState state) =>
              const AddCustomerPage(),
        ),
        GoRoute(
          path: ':customerId',
          name: AppRouteNames.customerDetails,
          builder: (BuildContext context, GoRouterState state) =>
              CustomerDetailsPage(
                customerId: state.pathParameters['customerId']!,
              ),
          routes: <RouteBase>[
            GoRoute(
              path: 'edit',
              name: AppRouteNames.customerEdit,
              builder: (BuildContext context, GoRouterState state) =>
                  EditCustomerPage(
                    customerId: state.pathParameters['customerId']!,
                  ),
            ),
          ],
        ),
      ],
    ),
  ],
);

StatefulShellBranch _collectionBranch() => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.collections,
      name: AppRouteNames.collections,
      builder: (BuildContext context, GoRouterState state) =>
          const TodayCollectionsPage(),
      routes: <RouteBase>[
        GoRoute(
          path: 'pending',
          name: AppRouteNames.pendingCollections,
          builder: (BuildContext context, GoRouterState state) =>
              const PendingCollectionsPage(),
        ),
        GoRoute(
          path: 'history',
          name: AppRouteNames.collectionHistory,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionHistoryPage(),
        ),
        GoRoute(
          path: 'calendar',
          name: AppRouteNames.collectionCalendar,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionCalendarPage(),
        ),
        GoRoute(
          path: 'offline',
          name: AppRouteNames.collectionOfflineQueue,
          builder: (BuildContext context, GoRouterState state) =>
              const OfflineQueuePage(),
        ),
        GoRoute(
          path: ':collectionId',
          name: AppRouteNames.collectionDetails,
          builder: (BuildContext context, GoRouterState state) =>
              CollectionDetailsPage(
                collectionId: state.pathParameters['collectionId']!,
              ),
          routes: <RouteBase>[
            GoRoute(
              path: 'payment',
              name: AppRouteNames.collectionPayment,
              builder: (BuildContext context, GoRouterState state) =>
                  PaymentEntryPage(
                    collectionId: state.pathParameters['collectionId']!,
                  ),
            ),
          ],
        ),
      ],
    ),
  ],
);

StatefulShellBranch _reportsBranch() => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.reports,
      name: AppRouteNames.reports,
      builder: (BuildContext context, GoRouterState state) =>
          const ReportsHomePage(),
      routes: <RouteBase>[
        GoRoute(
          path: 'daily',
          name: AppRouteNames.reportsDaily,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionReportPage(type: ReportType.dailyCollection),
        ),
        GoRoute(
          path: 'weekly',
          name: AppRouteNames.reportsWeekly,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionReportPage(type: ReportType.weeklyCollection),
        ),
        GoRoute(
          path: 'monthly',
          name: AppRouteNames.reportsMonthly,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionReportPage(type: ReportType.monthlyCollection),
        ),
        GoRoute(
          path: 'missed',
          name: AppRouteNames.reportsMissed,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionReportPage(type: ReportType.missedCollections),
        ),
        GoRoute(
          path: 'payment-history',
          name: AppRouteNames.reportsPaymentHistory,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectionReportPage(type: ReportType.paymentHistory),
        ),
        GoRoute(
          path: 'outstanding',
          name: AppRouteNames.reportsOutstanding,
          builder: (BuildContext context, GoRouterState state) =>
              const OutstandingReportPage(),
        ),
        GoRoute(
          path: 'cash-summary',
          name: AppRouteNames.reportsCashSummary,
          builder: (BuildContext context, GoRouterState state) =>
              const CashSummaryPage(),
        ),
        GoRoute(
          path: 'collector-performance',
          name: AppRouteNames.reportsCollectorPerformance,
          builder: (BuildContext context, GoRouterState state) =>
              const CollectorPerformancePage(),
        ),
        GoRoute(
          path: 'customer-ledger',
          name: AppRouteNames.reportsCustomerLedger,
          builder: (BuildContext context, GoRouterState state) =>
              const CustomerLedgerPage(),
          routes: <RouteBase>[
            GoRoute(
              path: ':customerId',
              name: AppRouteNames.reportsCustomerLedgerDetails,
              builder: (BuildContext context, GoRouterState state) =>
                  CustomerLedgerPage(
                    customerId: state.pathParameters['customerId'],
                  ),
            ),
          ],
        ),
      ],
    ),
  ],
);

StatefulShellBranch _branch({
  required String path,
  required String name,
  required IconData icon,
  required String Function(AppLocalizations) title,
}) => StatefulShellBranch(
  routes: <RouteBase>[
    GoRoute(
      path: path,
      name: name,
      builder: (BuildContext context, GoRouterState state) =>
          ModuleBoundaryPage(
            title: title(AppLocalizations.of(context)),
            icon: icon,
            actions: const <Widget>[LogoutButton()],
          ),
    ),
  ],
);
