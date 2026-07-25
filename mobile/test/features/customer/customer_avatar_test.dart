import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';

void main() {
  group('CustomerAvatar Widget Tests', () {
    testWidgets('renders initials when photoPath is null', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomerAvatar(
              name: 'John Doe',
            ),
          ),
        ),
      );

      expect(find.text('JD'), findsOneWidget);
    });

    testWidgets('renders single letter initial for single word name', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomerAvatar(
              name: 'Ramesh',
            ),
          ),
        ),
      );

      expect(find.text('R'), findsOneWidget);
    });

    testWidgets('renders fallback question mark when name is empty', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomerAvatar(
              name: '',
            ),
          ),
        ),
      );

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('renders edit badge when showEditBadge is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CustomerAvatar(
              name: 'Siva Kumar',
              showEditBadge: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.camera_alt), findsOneWidget);
    });

    testWidgets('triggers onTap callback when tapped', (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomerAvatar(
              name: 'Siva Kumar',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CustomerAvatar));
      expect(tapped, isTrue);
    });
  });
}
