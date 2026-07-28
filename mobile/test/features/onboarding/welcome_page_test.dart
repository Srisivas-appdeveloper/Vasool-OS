import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

GoRouter _router() => GoRouter(
  initialLocation: '/welcome',
  routes: <RouteBase>[
    GoRoute(
      path: '/welcome',
      builder: (BuildContext context, GoRouterState state) =>
          const WelcomePage(),
    ),
    GoRoute(
      path: '/authentication',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('login-page')),
    ),
    GoRoute(
      path: '/business-registration',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('registration-page')),
    ),
  ],
);

Widget _app(GoRouter router) => MaterialApp.router(
  routerConfig: router,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
);

void main() {
  group('WelcomePage', () {
    testWidgets('shows the title and both entry-point buttons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(_router()));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Vasool OS'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Register Business'), findsOneWidget);
    });

    testWidgets('tapping Login navigates to the login page', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(_router()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(find.text('login-page'), findsOneWidget);
    });

    testWidgets('tapping Register Business navigates to the wizard', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(_router()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Register Business'));
      await tester.pumpAndSettle();

      expect(find.text('registration-page'), findsOneWidget);
    });
  });
}
