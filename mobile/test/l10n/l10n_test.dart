import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';
import 'package:vasool_os/features/settings/presentation/widgets/language_selector.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class _TestInMemoryBox implements Box<Object?> {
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
  group('AppLocalizations Unit & Widget Tests', () {
    late AppLocalizations en;
    late AppLocalizations ta;

    setUp(() async {
      en = await AppLocalizations.delegate.load(const Locale('en'));
      ta = await AppLocalizations.delegate.load(const Locale('ta'));
    });

    test('English and Tamil translation lookups match app requirements', () {
      expect(en.appName, equals('Vasool OS'));
      expect(ta.appName, equals('வசூல் OS'));

      expect(en.welcomeBack, equals('Welcome back'));
      expect(ta.welcomeBack, equals('மீண்டும் வரவேற்கிறோம்'));

      expect(en.dashboard, equals('Dashboard'));
      expect(ta.dashboard, equals('முகப்புப் பலகை'));

      expect(en.customers, equals('Customers'));
      expect(ta.customers, equals('வாடிக்கையாளர்கள்'));

      expect(en.collections, equals('Collections'));
      expect(ta.collections, equals('வசூல்கள்'));

      expect(en.reports, equals('Reports'));
      expect(ta.reports, equals('அறிக்கைகள்'));

      expect(en.settings, equals('Settings'));
      expect(ta.settings, equals('அமைப்புகள்'));
    });

    test('Dynamic placeholders format properly in English and Tamil', () {
      expect(en.helloUser('John'), equals('Hello John'));
      expect(ta.helloUser('John'), equals('வணக்கம் John'));

      expect(en.collectedAmount('₹500'), equals('Collected ₹500'));
      expect(ta.collectedAmount('₹500'), equals('₹500 வசூலிக்கப்பட்டது'));

      expect(en.dueAndPaidSummary('₹100', '₹50'), equals('Due ₹100 · Paid ₹50'));
      expect(ta.dueAndPaidSummary('₹100', '₹50'), equals('செலுத்த வேண்டியது ₹100 · செலுத்தியது ₹50'));
    });

    test('Pluralizations work as expected', () {
      expect(en.customerCount(1), equals('1 Customer'));
      expect(en.customerCount(5), equals('5 Customers'));

      expect(ta.customerCount(1), equals('1 வாடிக்கையாளர்'));
      expect(ta.customerCount(5), equals('5 வாடிக்கையாளர்கள்'));

      expect(en.pendingCollectionsCount(1), equals('1 Pending Collection'));
      expect(en.pendingCollectionsCount(3), equals('3 Pending Collections'));

      expect(ta.pendingCollectionsCount(1), equals('1 நிலுவை வசூல்'));
      expect(ta.pendingCollectionsCount(3), equals('3 நிலுவை வசூல்கள்'));
    });

    testWidgets('Live LocaleController changes language instantly in widget tree', (
      WidgetTester tester,
    ) async {
      final preferences = AppPreferences(_TestInMemoryBox());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appPreferencesProvider.overrideWithValue(preferences),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              final locale = ref.watch(localeProvider);
              return MaterialApp(
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: Column(
                    children: [
                      const LanguageSelector(),
                      Builder(
                        builder: (ctx) {
                          final strings = AppLocalizations.of(ctx);
                          return Text(strings.welcomeBack, key: const Key('welcome_text'));
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default is English
      expect(find.byKey(const Key('welcome_text')), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);

      // Select Tamil
      await tester.tap(find.text('தமிழ் (Tamil)'));
      await tester.pumpAndSettle();

      // UI updates instantly to Tamil
      expect(find.text('மீண்டும் வரவேற்கிறோம்'), findsOneWidget);
      expect(preferences.readLocale(), equals(const Locale('ta')));
    });
  });
}
