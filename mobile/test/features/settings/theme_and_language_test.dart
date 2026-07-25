import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';
import 'package:vasool_os/core/theme/theme_mode_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/language_selector.dart';
import 'package:vasool_os/features/settings/presentation/widgets/theme_selector.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class InMemoryBox implements Box<Object?> {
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

void main() {
  group('Theme & Language Controller & UI Tests', () {
    late AppPreferences preferences;

    setUp(() {
      preferences = AppPreferences(InMemoryBox());
    });

    test('ThemeModeController updates and reads persisted theme', () async {
      final container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);

      await container.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(preferences.readThemeMode(), ThemeMode.dark);
    });

    test('LocaleController updates and reads persisted locale', () async {
      final container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(localeProvider), isNull);

      await container.read(localeProvider.notifier).setLocale(const Locale('ta'));
      expect(container.read(localeProvider), const Locale('ta'));
      expect(preferences.readLocale(), const Locale('ta'));
    });

    testWidgets('ThemeSelector allows switching theme via UI', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appPreferencesProvider.overrideWithValue(preferences),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: ThemeSelector()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dark Theme'), findsOneWidget);
      await tester.tap(find.text('Dark Theme'));
      await tester.pumpAndSettle();

      expect(preferences.readThemeMode(), ThemeMode.dark);
    });

    testWidgets('LanguageSelector allows switching language via UI', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appPreferencesProvider.overrideWithValue(preferences),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: LanguageSelector()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('தமிழ் (Tamil)'), findsOneWidget);
      await tester.tap(find.text('தமிழ் (Tamil)'));
      await tester.pumpAndSettle();

      expect(preferences.readLocale(), const Locale('ta'));
    });
  });
}
