import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';

abstract interface class CustomerRepository {
  Future<CustomerPage> getCustomers(CustomerQuery query);

  Future<Customer?> getCustomer(String customerId);

  Future<Customer> saveCustomer(Customer customer);

  Future<void> deleteCustomer(String customerId);

  Future<void> archiveCustomer(String customerId);

  Future<void> cascadeDeleteCustomer(String customerId);

  Future<Customer> unarchiveCustomer(String customerId);

  Future<List<Customer>> getArchivedCustomers();
}
