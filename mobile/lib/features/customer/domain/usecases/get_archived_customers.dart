import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';

final class GetArchivedCustomers {
  const GetArchivedCustomers(this._repository);

  final CustomerRepository _repository;

  Future<List<Customer>> call() => _repository.getArchivedCustomers();
}
