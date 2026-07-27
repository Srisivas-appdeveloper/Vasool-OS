import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_card.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'customer card presents identity, status and outstanding amount',
    (WidgetTester tester) async {
      bool opened = false;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CustomerCard(
              customer: _customer(),
              formattedOutstanding: '₹1,000',
              onTap: () => opened = true,
            ),
          ),
        ),
      );

      expect(find.text('Anbu Selvan'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Outstanding'), findsOneWidget);
      expect(find.text('₹1,000'), findsOneWidget);

      await tester.tap(find.byType(CustomerCard));
      expect(opened, isTrue);
    },
  );
}

Customer _customer() => Customer(
  id: 'customer-1',
  customerCode: 'CUS-0001',
  fullName: 'Anbu Selvan',
  mobileNumber: '9876543210',
  address: '12 Market Road',
  city: 'Chennai',
  state: 'Tamil Nadu',
  pinCode: '600001',
  status: CustomerStatus.active,
  notes: '',
  loan: LoanInformation(
    loanAmountMinor: 100000,
    interestType: InterestType.flat,
    interestRateBasisPoints: 1000,
    startDate: DateTime.utc(2026, 7),
    endDate: DateTime.utc(2027, 7),
    collectionType: CollectionType.daily,
    collectionAmountMinor: 5000,
    outstandingAmountMinor: 100000,
    totalPaidMinor: 0,
    balanceMinor: 100000,
  ),
  createdAt: DateTime.utc(2026, 7, 24),
  updatedAt: DateTime.utc(2026, 7, 24),
);
