import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';

final class GetCustomers {
  const GetCustomers(this._repository);

  final CustomerRepository _repository;

  Future<CustomerPage> call(CustomerQuery query) =>
      _repository.getCustomers(query);
}
