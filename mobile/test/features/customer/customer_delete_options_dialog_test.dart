import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_delete_options_dialog.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  Future<void> pumpAndOpen(
    WidgetTester tester, {
    required bool canCascadeDelete,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () => showCustomerDeleteOptionsDialog(
              context,
              canCascadeDelete: canCascadeDelete,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows only Archive and Cancel when canCascadeDelete is false',
    (WidgetTester tester) async {
      await pumpAndOpen(tester, canCascadeDelete: false);

      expect(find.text('Archive Customer'), findsOneWidget);
      expect(find.text('Delete All Related Data'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);
    },
  );

  testWidgets(
    'shows Delete All Related Data when canCascadeDelete is true',
    (WidgetTester tester) async {
      await pumpAndOpen(tester, canCascadeDelete: true);

      expect(find.text('Archive Customer'), findsOneWidget);
      expect(find.text('Delete All Related Data'), findsOneWidget);
    },
  );

  testWidgets('tapping Archive Customer resolves with the archive choice', (
    WidgetTester tester,
  ) async {
    CustomerDeleteChoice? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () async {
              result = await showCustomerDeleteOptionsDialog(
                context,
                canCascadeDelete: true,
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Archive Customer'));
    await tester.pumpAndSettle();

    expect(result, CustomerDeleteChoice.archive);
  });

  testWidgets(
    'tapping Delete All Related Data resolves with the cascade choice',
    (WidgetTester tester) async {
      CustomerDeleteChoice? result;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () async {
                result = await showCustomerDeleteOptionsDialog(
                  context,
                  canCascadeDelete: true,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete All Related Data'));
      await tester.pumpAndSettle();

      expect(result, CustomerDeleteChoice.cascadeDelete);
    },
  );

  testWidgets('tapping Cancel resolves with null', (
    WidgetTester tester,
  ) async {
    CustomerDeleteChoice? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () async {
              result = await showCustomerDeleteOptionsDialog(
                context,
                canCascadeDelete: true,
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });

  testWidgets('cascade confirmation dialog requires an explicit tap to confirm', (
    WidgetTester tester,
  ) async {
    bool? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () async {
              confirmed = await showCascadeDeleteConfirmationDialog(context);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Permanently delete everything?'), findsOneWidget);

    await tester.tap(find.text('Delete Permanently'));
    await tester.pumpAndSettle();

    expect(confirmed, isTrue);
  });
}
