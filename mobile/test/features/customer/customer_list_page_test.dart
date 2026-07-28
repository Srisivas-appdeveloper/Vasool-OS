import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/customer/presentation/pages/customer_list_page.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

final class _FakeCustomerRepository implements CustomerRepository {
  _FakeCustomerRepository([this.customers = const <Customer>[]]);

  final List<Customer> customers;

  @override
  Future<void> deleteCustomer(String customerId) async {}

  @override
  Future<void> archiveCustomer(String customerId) async {}

  @override
  Future<void> cascadeDeleteCustomer(String customerId) async {}

  @override
  Future<Customer> unarchiveCustomer(String customerId) async =>
      customers.firstWhere((Customer item) => item.id == customerId);

  @override
  Future<List<Customer>> getArchivedCustomers() async => <Customer>[];

  @override
  Future<Customer?> getCustomer(String customerId) async => null;

  @override
  Future<CustomerPage> getCustomers(CustomerQuery query) async =>
      CustomerPage(items: customers, total: customers.length, page: 1, pageSize: 20);

  @override
  Future<Customer> saveCustomer(Customer customer) async => customer;
}

void main() {
  testWidgets(
    'CustomerListPage renders FAB, AppBar action, and Empty State when no customers exist',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            customerRepositoryProvider.overrideWithValue(
              _FakeCustomerRepository(),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CustomerListPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify FAB and AppBar action for Add Customer exist
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.person_add_alt_1), findsNWidgets(2));

      // Verify Empty State titles and action button exist
      expect(find.text('No customers yet'), findsOneWidget);
      expect(
        find.text('Add your first customer to start managing their account.'),
        findsOneWidget,
      );
      expect(find.text('Add customer'), findsWidgets);
    },
  );
}
