import 'package:hive/hive.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';

abstract interface class CustomerLocalDataSource {
  Future<List<CustomerModel>> getAll();

  Future<CustomerModel?> getById(String customerId);

  Future<void> put(CustomerModel customer);

  Future<void> delete(String customerId);
}

final class HiveCustomerLocalDataSource implements CustomerLocalDataSource {
  const HiveCustomerLocalDataSource(this._box, {required String businessId})
    : _keyPrefix = '$businessId:';

  final Box<Object?> _box;
  final String _keyPrefix;

  @override
  Future<List<CustomerModel>> getAll() async {
    final List<CustomerModel> customers = <CustomerModel>[];
    for (final Object? key in _box.keys) {
      if (key is String && key.startsWith(_keyPrefix)) {
        customers.add(CustomerModel.fromStorage(_box.get(key)));
      }
    }
    return customers;
  }

  @override
  Future<CustomerModel?> getById(String customerId) async {
    final Object? value = _box.get(_key(customerId));
    return value == null ? null : CustomerModel.fromStorage(value);
  }

  @override
  Future<void> put(CustomerModel customer) =>
      _box.put(_key(customer.customer.id), customer.toStorage());

  @override
  Future<void> delete(String customerId) => _box.delete(_key(customerId));

  String _key(String customerId) => '$_keyPrefix$customerId';
}
