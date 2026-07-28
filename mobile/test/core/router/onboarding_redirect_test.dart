import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Mirrors the onboarding/welcome/splash slice of the real redirect logic
/// in lib/core/router/app_router.dart (see app_lock_redirect_test.dart for
/// the app-lock slice, covered separately). Isolated the same way: wiring
/// the real AuthenticationController/AppLockService singletons into a
/// widget test pulls in platform channels this test doesn't need.
///
/// No local flag ever forces registration — session existence (proven by a
/// live backend-issued token) is the only gate below the Welcome screen.
GoRouter _buildRouter({
  required bool isLoading,
  required bool hasSession,
  required bool onboardingCompleted,
  required bool splashMinimumElapsed,
  String initialLocation = '/dashboard',
}) => GoRouter(
  initialLocation: initialLocation,
  redirect: (BuildContext context, GoRouterState state) {
    final bool isSplash = state.matchedLocation == '/splash';
    final bool isOnboarding = state.matchedLocation == '/onboarding';
    final bool isWelcome = state.matchedLocation == '/welcome';
    final bool isBusinessRegistration =
        state.matchedLocation == '/business-registration';
    final bool isAuthentication = state.matchedLocation == '/authentication';

    if (isLoading || !splashMinimumElapsed) {
      return isSplash ||
              isAuthentication ||
              isOnboarding ||
              isWelcome ||
              isBusinessRegistration
          ? null
          : '/splash';
    }
    if (!onboardingCompleted) {
      return isOnboarding ? null : '/onboarding';
    }
    if (!hasSession) {
      if (isWelcome || isAuthentication || isBusinessRegistration) {
        return null;
      }
      return '/welcome';
    }
    if (isSplash ||
        isAuthentication ||
        isOnboarding ||
        isWelcome ||
        isBusinessRegistration) {
      return '/dashboard';
    }
    return null;
  },
  routes: <RouteBase>[
    GoRoute(
      path: '/splash',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('splash')),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('onboarding')),
    ),
    GoRoute(
      path: '/welcome',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('welcome')),
    ),
    GoRoute(
      path: '/business-registration',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('business-registration')),
    ),
    GoRoute(
      path: '/authentication',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('login')),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('dashboard')),
    ),
  ],
);

void main() {
  testWidgets('stays on splash while the session restore is still loading', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: _buildRouter(
          isLoading: true,
          hasSession: false,
          onboardingCompleted: false,
          splashMinimumElapsed: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('splash'), findsOneWidget);
  });

  testWidgets(
    'stays on splash until the minimum duration elapses, even once auth already resolved',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: true,
            splashMinimumElapsed: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('splash'), findsOneWidget);
    },
  );

  testWidgets(
    'first launch (nothing completed) is sent to the onboarding carousel',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: false,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('onboarding'), findsOneWidget);
    },
  );

  testWidgets(
    'onboarding done with no session goes to Welcome, never straight to '
    'registration',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: true,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('welcome'), findsOneWidget);
    },
  );

  testWidgets(
    'the login screen stays reachable from Welcome without being redirected back',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: true,
            splashMinimumElapsed: true,
            initialLocation: '/authentication',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('login'), findsOneWidget);
    },
  );

  testWidgets(
    'the registration wizard stays reachable from Welcome without being '
    'redirected back',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: true,
            splashMinimumElapsed: true,
            initialLocation: '/business-registration',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('business-registration'), findsOneWidget);
    },
  );

  testWidgets(
    'authenticated user skips onboarding, Welcome, and login entirely',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: true,
            onboardingCompleted: true,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('dashboard'), findsOneWidget);
    },
  );
}
