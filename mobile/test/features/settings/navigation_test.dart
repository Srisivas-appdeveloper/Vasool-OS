import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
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
import 'package:vasool_os/features/settings/presentation/providers/settings_providers.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

import 'settings_test_fakes.dart';

GoRouter _router() => GoRouter(
      initialLocation: AppRoutes.settings,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsHomePage(),
          routes: [
            GoRoute(
              path: 'profile',
              builder: (context, state) => const ProfilePage(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => const EditProfilePage(),
                ),
              ],
            ),
            GoRoute(
              path: 'business',
              builder: (context, state) => const BusinessProfilePage(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => const EditBusinessProfilePage(),
                ),
              ],
            ),
            GoRoute(
              path: 'preferences',
              builder: (context, state) => const AppPreferencesPage(),
            ),
            GoRoute(
              path: 'theme',
              builder: (context, state) => const ThemeSettingsPage(),
            ),
            GoRoute(
              path: 'language',
              builder: (context, state) => const LanguageSettingsPage(),
            ),
            GoRoute(
              path: 'notifications',
              builder: (context, state) => const NotificationSettingsPage(),
            ),
            GoRoute(
              path: 'security',
              builder: (context, state) => const SecuritySettingsPage(),
            ),
            GoRoute(
              path: 'backup',
              builder: (context, state) => const BackupRestorePage(),
            ),
            GoRoute(
              path: 'about',
              builder: (context, state) => const AboutPage(),
            ),
            GoRoute(
              path: 'privacy',
              builder: (context, state) => const PrivacyPolicyPage(),
            ),
            GoRoute(
              path: 'terms',
              builder: (context, state) => const TermsConditionsPage(),
            ),
            GoRoute(
              path: 'licenses',
              builder: (context, state) => const LicensesPage(),
            ),
            GoRoute(
              path: 'help',
              builder: (context, state) => const HelpSupportPage(),
            ),
          ],
        ),
      ],
    );

Widget _app(GoRouter router) {
  return ProviderScope(
    overrides: [
      authenticationControllerProvider
          .overrideWith(StubAuthenticationController.new),
      settingsRepositoryProvider.overrideWithValue(StubSettingsRepository()),
      secureStorageProvider.overrideWithValue(StubSecureStorageService()),
      appPreferencesProvider.overrideWithValue(AppPreferences(InMemoryBox())),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('Settings Navigation Tests', () {
    testWidgets('Settings Home displays categories and navigates to ProfilePage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsHomePage), findsOneWidget);
      expect(find.text('User Profile'), findsOneWidget);

      await tester.tap(find.text('User Profile'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);
    });

    testWidgets('Navigates from ProfilePage to EditProfilePage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('User Profile'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(EditProfilePage), findsOneWidget);
    });

    testWidgets('Navigates to BusinessProfilePage and EditBusinessProfilePage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Business Profile'));
      await tester.pumpAndSettle();

      expect(find.byType(BusinessProfilePage), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(EditBusinessProfilePage), findsOneWidget);
    });

    testWidgets('Navigates to ThemeSettingsPage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Theme Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(ThemeSettingsPage), findsOneWidget);
    });

    testWidgets('Navigates to LanguageSettingsPage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Language Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(LanguageSettingsPage), findsOneWidget);
    });

    testWidgets('Navigates to NotificationSettingsPage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notification Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(NotificationSettingsPage), findsOneWidget);
    });

    testWidgets('Navigates to SecuritySettingsPage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Security Settings'));
      await tester.pumpAndSettle();

      expect(find.byType(SecuritySettingsPage), findsOneWidget);
    });

    testWidgets('Navigates to BackupRestorePage', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Backup & Restore'));
      await tester.pumpAndSettle();

      expect(find.byType(BackupRestorePage), findsOneWidget);
    });

    testWidgets('Navigates to AboutPage, HelpSupportPage, Privacy & Terms', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = _router();
      await tester.pumpWidget(_app(router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutPage), findsOneWidget);

      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Help & Support'));
      await tester.pumpAndSettle();
      expect(find.byType(HelpSupportPage), findsOneWidget);

      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyPolicyPage), findsOneWidget);

      router.go(AppRoutes.settings);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Terms & Conditions'));
      await tester.pumpAndSettle();
      expect(find.byType(TermsConditionsPage), findsOneWidget);
    });
  });
}
