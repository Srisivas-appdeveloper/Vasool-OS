import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';

final class SaveCustomer {
  const SaveCustomer(this._repository);

  final CustomerRepository _repository;

  Future<Customer> call(Customer customer) =>
      _repository.saveCustomer(customer);
}
