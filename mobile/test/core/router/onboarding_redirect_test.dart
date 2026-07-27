import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Mirrors the onboarding/business-registration/splash slice of the real
/// redirect logic in lib/core/router/app_router.dart (see
/// app_lock_redirect_test.dart for the app-lock slice, covered separately).
/// Isolated the same way: wiring the real
/// AuthenticationController/AppLockService singletons into a widget test
/// pulls in platform channels this test doesn't need.
GoRouter _buildRouter({
  required bool isLoading,
  required bool hasSession,
  required bool onboardingCompleted,
  required bool businessRegistrationCompleted,
  required bool splashMinimumElapsed,
}) => GoRouter(
  initialLocation: '/dashboard',
  redirect: (BuildContext context, GoRouterState state) {
    final bool isSplash = state.matchedLocation == '/splash';
    final bool isOnboarding = state.matchedLocation == '/onboarding';
    final bool isBusinessRegistration =
        state.matchedLocation == '/business-registration';
    final bool isAuthentication = state.matchedLocation == '/authentication';

    if (isLoading || !splashMinimumElapsed) {
      return isSplash || isAuthentication || isOnboarding ? null : '/splash';
    }
    if (!businessRegistrationCompleted) {
      if (!onboardingCompleted) {
        return isOnboarding ? null : '/onboarding';
      }
      return isBusinessRegistration ? null : '/business-registration';
    }
    if (!hasSession) {
      return isAuthentication ? null : '/authentication';
    }
    if (isSplash || isAuthentication || isOnboarding || isBusinessRegistration) {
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
          businessRegistrationCompleted: false,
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
            businessRegistrationCompleted: true,
            splashMinimumElapsed: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('splash'), findsOneWidget);
    },
  );

  testWidgets(
    'first launch (nothing completed) is sent to onboarding',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: false,
            businessRegistrationCompleted: false,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('onboarding'), findsOneWidget);
    },
  );

  testWidgets(
    'onboarding done but business not yet registered goes to registration, '
    'not login',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: true,
            businessRegistrationCompleted: false,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('business-registration'), findsOneWidget);
    },
  );

  testWidgets(
    'returning user (registered, no session) goes straight to login',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: false,
            onboardingCompleted: true,
            businessRegistrationCompleted: true,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('login'), findsOneWidget);
    },
  );

  testWidgets(
    'authenticated + registered user skips onboarding, registration, and '
    'login entirely',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: _buildRouter(
            isLoading: false,
            hasSession: true,
            onboardingCompleted: true,
            businessRegistrationCompleted: true,
            splashMinimumElapsed: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('dashboard'), findsOneWidget);
    },
  );
}
