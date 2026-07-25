import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_status_badge.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets('renders every supported payment status', (
    WidgetTester tester,
  ) async {
    for (final PaymentStatus status in PaymentStatus.values) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PaymentStatusBadge(status: status)),
        ),
      );
      await tester.pumpAndSettle();
      final String label = switch (status) {
        PaymentStatus.paid => 'Paid',
        PaymentStatus.partial => 'Partial',
        PaymentStatus.missed => 'Missed collections report',
        PaymentStatus.cancelled => 'Cancel',
        PaymentStatus.pending => 'Pending',
      };
      expect(find.text(label), findsOneWidget);
    }
  });
}
