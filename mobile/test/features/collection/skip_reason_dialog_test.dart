import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/widgets/skip_reason_dialog.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'returns the selected reason and notes when confirmed',
    (WidgetTester tester) async {
      (CollectionSkipReason, String)? result;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) => ElevatedButton(
                onPressed: () async {
                  result = await showSkipReasonDialog(context: context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Shop Closed'), findsOneWidget);
      expect(find.text('Will Pay Later'), findsOneWidget);

      await tester.tap(find.text('Will Pay Later'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Back tomorrow');
      await tester.tap(
        find.descendant(
          of: find.byType(FilledButton),
          matching: find.text('Skip'),
        ),
      );
      await tester.pumpAndSettle();

      expect(result, (CollectionSkipReason.willPayLater, 'Back tomorrow'));
    },
  );

  testWidgets('returns null when cancelled', (WidgetTester tester) async {
    (CollectionSkipReason, String)? result = (
      CollectionSkipReason.shopClosed,
      'sentinel',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () async {
                result = await showSkipReasonDialog(context: context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
