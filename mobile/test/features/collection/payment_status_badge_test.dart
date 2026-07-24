import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_status_badge.dart';

void main() {
  testWidgets('renders every supported payment status', (
    WidgetTester tester,
  ) async {
    for (final PaymentStatus status in PaymentStatus.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PaymentStatusBadge(status: status)),
        ),
      );
      final String label =
          '${status.name[0].toUpperCase()}${status.name.substring(1)}';
      expect(find.text(label), findsOneWidget);
    }
  });
}
