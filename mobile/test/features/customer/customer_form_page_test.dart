import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_form_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets('edit form initializes after build without mutating Riverpod', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CustomerFormPage(customer: _customer()),
        ),
      ),
    );

    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Anbu Selvan'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
  });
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
