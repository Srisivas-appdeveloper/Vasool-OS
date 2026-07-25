import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_form_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets('CustomerFormPage renders Take Photo button', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: [Locale('en')],
          home: CustomerFormPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt), findsWidgets);
  });
}
