import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';

/// Orchestrates a superAdmin-only cascade delete: the backend removes the
/// customer, its loan, and its collections in one transaction; this usecase
/// then purges the matching local collections too, since [CustomerRepository]
/// only owns customer records and can't reach into another feature's
/// local storage.
final class CascadeDeleteCustomer {
  const CascadeDeleteCustomer(this._customers, this._collections);

  final CollectionRepository _collections;
  final CustomerRepository _customers;

  Future<void> call(String customerId) async {
    await _customers.cascadeDeleteCustomer(customerId);
    await _collections.deleteLocalCollectionsForCustomer(customerId);
  }
}
