import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/onboarding/onboarding_controller.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/router/splash_gate_controller.dart';
import 'package:vasool_os/core/security/app_lock_page.dart';
import 'package:vasool_os/core/security/app_lock_service.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/widgets/responsive_navigation_shell.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/authentication/presentation/pages/authentication_splash_page.dart';
import 'package:vasool_os/features/authentication/presentation/pages/login_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_calendar_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_details_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/collection_history_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/offline_queue_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/payment_entry_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/pending_collections_page.dart';
import 'package:vasool_os/features/collection/presentation/pages/today_collections_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/add_customer_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/archived_customers_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_details_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_list_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_search_page.dart';
import 'package:vasool_os/features/customer/presentation/pages/edit_customer_page.dart';
import 'package:vasool_os/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:vasool_os/features/dashboard/presentation/pages/failed_sync_detail_page.dart';
import 'package:vasool_os/features/dashboard/presentation/pages/failed_sync_items_page.dart';
import 'package:vasool_os/features/notifications/presentation/pages/notification_center_page.dart';
import 'package:vasool_os/features/onboarding/presentation/pages/business_registration_page.dart';
import 'package:vasool_os/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vasool_os/features/onboarding/presentation/pages/registration_success_page.dart';
import 'package:vasool_os/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/pages/cash_summary_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/collection_report_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/collector_performance_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/customer_ledger_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/outstanding_report_page.dart';
import 'package:vasool_os/features/reports/presentation/pages/reports_home_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/about_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/app_preferences_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/backup_restore_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/business_profile_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/edit_business_profile_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/edit_profile_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/help_support_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/language_settings_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/licenses_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/notification_settings_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/privacy_policy_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/profile_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/security_settings_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/settings_home_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/terms_conditions_page.dart';
import 'package:vasool_os/features/settings/presentation/pages/theme_settings_page.dart';
import 'package:vasool_os/features/users/presentation/pages/add_edit_user_page.dart';
import 'package:vasool_os/features/users/presentation/pages/user_management_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'rootNavigatorKey');
final GlobalKey<NavigatorState> _dashboardBranchKey =
    GlobalKey<NavigatorState>(debugLabel: 'dashboardBranchKey');
final GlobalKey<NavigatorState> _customerBranchKey =
    GlobalKey<NavigatorState>(debugLabel: 'customerBranchKey');
final GlobalKey<NavigatorState> _collectionBranchKey =
    GlobalKey<NavigatorState>(debugLabel: 'collectionBranchKey');
final GlobalKey<NavigatorState> _reportsBranchKey =
    GlobalKey<NavigatorState>(debugLabel: 'reportsBranchKey');
final GlobalKey<NavigatorState> _settingsBranchKey =
    GlobalKey<NavigatorState>(debugLabel: 'settingsBranchKey');
final GlobalKey<StatefulNavigationShellState> _shellKey =
    GlobalKey<StatefulNavigationShellState>(debugLabel: 'shellKey');

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen<AsyncValue<AuthSession?>>(
      authenticationControllerProvider,
      (_, __) => notifyListeners(),
    );
    _ref.listen<bool>(
      onboardingCompletedProvider,
      (_, __) => notifyListeners(),
    );
    _ref.listen<bool>(
      splashMinimumElapsedProvider,
      (_, __) => notifyListeners(),
    );
    final AppLockService appLock = _ref.read(appLockServiceProvider);
    appLock.lockedListenable.addListener(notifyListeners);
  }

  final Ref _ref;
}

final Provider<RouterNotifier> _routerNotifierProvider =
    Provider<RouterNotifier>((Ref ref) => RouterNotifier(ref));

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final RouterNotifier notifier = ref.watch(_routerNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    refreshListenable: notifier,
    redirect: (BuildContext context, GoRouterState state) {
      final AsyncValue<AuthSession?> authentication = ref.read(
        authenticationControllerProvider,
      );
      final AppLockService appLock = ref.read(appLockServiceProvider);
      final bool onboardingCompleted = ref.read(onboardingCompletedProvider);
      final bool splashMinimumElapsed = ref.read(splashMinimumElapsedProvider);

      final bool isLoading = authentication is AsyncLoading<AuthSession?>;
      final bool hasSession = switch (authentication) {
        AsyncData<AuthSession?>(value: final AuthSession? value) =>
          value != null,
        _ => false,
      };
      final bool isSplash = state.matchedLocation == AppRoutes.splash;
      final bool isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      final bool isWelcome = state.matchedLocation == AppRoutes.welcome;
      final bool isBusinessRegistration =
          state.matchedLocation == AppRoutes.businessRegistration;
      final bool isBusinessRegistrationSuccess =
          state.matchedLocation == AppRoutes.businessRegistrationSuccess;
      final bool isAuthentication =
          state.matchedLocation == AppRoutes.authentication;
      final bool isAppLock = state.matchedLocation == AppRoutes.appLock;

      // Keep the splash visible for its minimum duration (so the fade/scale
      // animation always finishes) even once the session-restore check
      // itself has already resolved.
      if (isLoading || !splashMinimumElapsed) {
        return isSplash ||
                isAuthentication ||
                isOnboarding ||
                isWelcome ||
                isBusinessRegistration ||
                isBusinessRegistrationSuccess
            ? null
            : AppRoutes.splash;
      }
      // The first-run slide carousel is shown once, purely as an
      // introduction — it is fully decoupled from whether a business
      // account exists anywhere. It never gates login or registration.
      if (!onboardingCompleted) {
        return isOnboarding ? null : AppRoutes.onboarding;
      }
      // No local flag ever decides whether to show registration. Session
      // existence — proven by a live backend-issued token — is the only
      // gate: no session means the Welcome screen, never an automatic
      // registration wizard.
      if (!hasSession) {
        if (isWelcome ||
            isAuthentication ||
            isBusinessRegistration ||
            isBusinessRegistrationSuccess) {
          return null;
        }
        return AppRoutes.welcome;
      }
      if (appLock.isLockedSync) {
        return isAppLock ? null : AppRoutes.appLock;
      }
      if (isSplash ||
          isAuthentication ||
          isAppLock ||
          isOnboarding ||
          isWelcome ||
          isBusinessRegistration) {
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
        path: AppRoutes.onboarding,
        name: AppRouteNames.onboarding,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRouteNames.welcome,
        builder: (BuildContext context, GoRouterState state) =>
            const WelcomePage(),
      ),
      GoRoute(
        path: AppRoutes.businessRegistration,
        name: AppRouteNames.businessRegistration,
        builder: (BuildContext context, GoRouterState state) =>
            const BusinessRegistrationPage(),
      ),
      GoRoute(
        path: AppRoutes.businessRegistrationSuccess,
        name: AppRouteNames.businessRegistrationSuccess,
        builder: (BuildContext context, GoRouterState state) =>
            const RegistrationSuccessPage(),
      ),
      GoRoute(
        path: AppRoutes.authentication,
        name: AppRouteNames.authentication,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.appLock,
        name: AppRouteNames.appLock,
        builder: (BuildContext context, GoRouterState state) =>
            const AppLockPage(),
      ),
      GoRoute(
        path: AppRoutes.notificationsCenter,
        name: AppRouteNames.notificationsCenter,
        builder: (BuildContext context, GoRouterState state) =>
            const NotificationCenterPage(),
      ),
      StatefulShellRoute.indexedStack(
        key: _shellKey,
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) => ResponsiveNavigationShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            navigatorKey: _dashboardBranchKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRouteNames.dashboard,
                builder: (BuildContext context, GoRouterState state) =>
                    const DashboardPage(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'failed-sync',
                    name: AppRouteNames.failedSync,
                    builder: (BuildContext context, GoRouterState state) =>
                        const FailedSyncItemsPage(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'details',
                        name: AppRouteNames.failedSyncDetail,
                        builder: (BuildContext context, GoRouterState state) {
                          final String jobId = state.uri.queryParameters['jobId'] ?? '';
                          return FailedSyncDetailPage(jobId: jobId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          _customerBranch(),
          _collectionBranch(),
          _reportsBranch(),
          _settingsBranch(),
        ],
      ),
    ],
  );
});

StatefulShellBranch _customerBranch() => StatefulShellBranch(
  navigatorKey: _customerBranchKey,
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
          path: 'archived',
          name: AppRouteNames.archivedCustomers,
          builder: (BuildContext context, GoRouterState state) =>
              const ArchivedCustomersPage(),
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
  navigatorKey: _collectionBranchKey,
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
  navigatorKey: _reportsBranchKey,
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

StatefulShellBranch _settingsBranch() => StatefulShellBranch(
  navigatorKey: _settingsBranchKey,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.settings,
      name: AppRouteNames.settings,
      builder: (BuildContext context, GoRouterState state) =>
          const SettingsHomePage(),
      routes: <RouteBase>[
        GoRoute(
          path: 'profile',
          name: AppRouteNames.settingsProfile,
          builder: (BuildContext context, GoRouterState state) =>
              const ProfilePage(),
          routes: <RouteBase>[
            GoRoute(
              path: 'edit',
              name: AppRouteNames.settingsProfileEdit,
              builder: (BuildContext context, GoRouterState state) =>
                  const EditProfilePage(),
            ),
          ],
        ),
        GoRoute(
          path: 'business',
          name: AppRouteNames.settingsBusiness,
          builder: (BuildContext context, GoRouterState state) =>
              const BusinessProfilePage(),
          routes: <RouteBase>[
            GoRoute(
              path: 'edit',
              name: AppRouteNames.settingsBusinessEdit,
              builder: (BuildContext context, GoRouterState state) =>
                  const EditBusinessProfilePage(),
            ),
          ],
        ),
        GoRoute(
          path: 'preferences',
          name: AppRouteNames.settingsPreferences,
          builder: (BuildContext context, GoRouterState state) =>
              const AppPreferencesPage(),
        ),
        GoRoute(
          path: 'theme',
          name: AppRouteNames.settingsTheme,
          builder: (BuildContext context, GoRouterState state) =>
              const ThemeSettingsPage(),
        ),
        GoRoute(
          path: 'language',
          name: AppRouteNames.settingsLanguage,
          builder: (BuildContext context, GoRouterState state) =>
              const LanguageSettingsPage(),
        ),
        GoRoute(
          path: 'notifications',
          name: AppRouteNames.settingsNotifications,
          builder: (BuildContext context, GoRouterState state) =>
              const NotificationSettingsPage(),
        ),
        GoRoute(
          path: 'security',
          name: AppRouteNames.settingsSecurity,
          builder: (BuildContext context, GoRouterState state) =>
              const SecuritySettingsPage(),
        ),
        GoRoute(
          path: 'users',
          name: AppRouteNames.settingsUsers,
          builder: (BuildContext context, GoRouterState state) =>
              const UserManagementPage(),
          routes: <RouteBase>[
            GoRoute(
              path: 'new',
              name: AppRouteNames.settingsUserAdd,
              builder: (BuildContext context, GoRouterState state) =>
                  const AddEditUserPage(),
            ),
            GoRoute(
              path: ':userId/edit',
              name: AppRouteNames.settingsUserEdit,
              builder: (BuildContext context, GoRouterState state) =>
                  AddEditUserPage(userId: state.pathParameters['userId']!),
            ),
          ],
        ),
        GoRoute(
          path: 'backup',
          name: AppRouteNames.settingsBackup,
          builder: (BuildContext context, GoRouterState state) =>
              const BackupRestorePage(),
        ),
        GoRoute(
          path: 'about',
          name: AppRouteNames.settingsAbout,
          builder: (BuildContext context, GoRouterState state) =>
              const AboutPage(),
        ),
        GoRoute(
          path: 'privacy',
          name: AppRouteNames.settingsPrivacy,
          builder: (BuildContext context, GoRouterState state) =>
              const PrivacyPolicyPage(),
        ),
        GoRoute(
          path: 'terms',
          name: AppRouteNames.settingsTerms,
          builder: (BuildContext context, GoRouterState state) =>
              const TermsConditionsPage(),
        ),
        GoRoute(
          path: 'licenses',
          name: AppRouteNames.settingsLicenses,
          builder: (BuildContext context, GoRouterState state) =>
              const LicensesPage(),
        ),
        GoRoute(
          path: 'help',
          name: AppRouteNames.settingsHelp,
          builder: (BuildContext context, GoRouterState state) =>
              const HelpSupportPage(),
        ),
      ],
    ),
  ],
);
