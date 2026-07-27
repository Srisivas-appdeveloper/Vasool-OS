import 'package:hive/hive.dart';
import 'package:vasool_os/features/users/data/models/business_user_model.dart';

abstract interface class BusinessUserLocalDataSource {
  Future<List<BusinessUserModel>> getAll();

  Future<BusinessUserModel?> getById(String userId);

  Future<void> put(BusinessUserModel user);
}

final class HiveBusinessUserLocalDataSource
    implements BusinessUserLocalDataSource {
  const HiveBusinessUserLocalDataSource(this._box);

  final Box<Object?> _box;

  @override
  Future<List<BusinessUserModel>> getAll() async {
    final List<BusinessUserModel> users = <BusinessUserModel>[];
    for (final Object? key in _box.keys) {
      if (key is String) {
        users.add(BusinessUserModel.fromStorage(_box.get(key)));
      }
    }
    return users;
  }

  @override
  Future<BusinessUserModel?> getById(String userId) async {
    final Object? value = _box.get(userId);
    return value == null ? null : BusinessUserModel.fromStorage(value);
  }

  @override
  Future<void> put(BusinessUserModel user) =>
      _box.put(user.user.id, user.toStorage());
}
