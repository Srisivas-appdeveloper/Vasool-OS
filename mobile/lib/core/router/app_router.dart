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
          _branch(
            path: AppRoutes.customers,
            name: AppRouteNames.customers,
            icon: Icons.people_outline,
            title: (AppLocalizations value) => value.customers,
          ),
          _branch(
            path: AppRoutes.collections,
            name: AppRouteNames.collections,
            icon: Icons.payments_outlined,
            title: (AppLocalizations value) => value.collections,
          ),
          _branch(
            path: AppRoutes.reports,
            name: AppRouteNames.reports,
            icon: Icons.analytics_outlined,
            title: (AppLocalizations value) => value.reports,
          ),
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
