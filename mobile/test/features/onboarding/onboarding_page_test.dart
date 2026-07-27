import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';
import 'package:vasool_os/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

final class _InMemoryBox implements Box<Object?> {
  final Map<dynamic, dynamic> _data = <dynamic, dynamic>{};

  @override
  Object? get(dynamic key, {Object? defaultValue}) =>
      _data[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, Object? value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _data.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap(AppPreferences preferences) => ProviderScope(
  overrides: [appPreferencesProvider.overrideWithValue(preferences)],
  child: const MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: OnboardingPage(),
  ),
);

void main() {
  group('OnboardingPage', () {
    testWidgets('shows the first slide with a Skip and Next button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_wrap(AppPreferences(_InMemoryBox())));
      await tester.pumpAndSettle();

      expect(find.text('Manage Customers'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Get Started'), findsNothing);
    });

    testWidgets(
      'Next advances through every slide and becomes Get Started on the last',
      (WidgetTester tester) async {
        await tester.pumpWidget(_wrap(AppPreferences(_InMemoryBox())));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Collect Payments Faster'), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Secure. Offline. Reliable.'), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Track Your Business'), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text('Ready to Start'), findsOneWidget);
        expect(find.text('Skip'), findsNothing);
        expect(find.text('Get Started'), findsOneWidget);
      },
    );

    testWidgets('tapping Skip marks onboarding completed', (
      WidgetTester tester,
    ) async {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      await tester.pumpWidget(_wrap(preferences));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(preferences.readOnboardingCompleted(), isTrue);
    });

    testWidgets('tapping Get Started on the last slide marks onboarding completed', (
      WidgetTester tester,
    ) async {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      await tester.pumpWidget(_wrap(preferences));
      await tester.pumpAndSettle();

      for (int i = 0; i < 4; i++) {
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }

      expect(preferences.readOnboardingCompleted(), isFalse);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(preferences.readOnboardingCompleted(), isTrue);
    });
  });
}
