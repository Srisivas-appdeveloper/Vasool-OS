import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';

final class RestoreCustomer {
  const RestoreCustomer(this._repository);

  final CustomerRepository _repository;

  Future<Customer> call(String customerId) =>
      _repository.unarchiveCustomer(customerId);
}
