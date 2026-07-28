import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';

final class ArchiveCustomer {
  const ArchiveCustomer(this._repository);

  final CustomerRepository _repository;

  Future<void> call(String customerId) =>
      _repository.archiveCustomer(customerId);
}
