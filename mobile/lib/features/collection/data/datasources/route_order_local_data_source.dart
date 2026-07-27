import 'package:hive/hive.dart';

/// Thin key/value wrapper over the `route_order` Hive box. Domain logic
/// (date math, ranking) lives in [RouteOrderRepositoryImpl], not here.
abstract interface class RouteOrderLocalDataSource {
  Object? get(String key);

  Future<void> put(String key, Object? value);

  Iterable<String> keysWithPrefix(String prefix);
}

final class HiveRouteOrderLocalDataSource implements RouteOrderLocalDataSource {
  const HiveRouteOrderLocalDataSource(this._box);

  final Box<Object?> _box;

  @override
  Object? get(String key) => _box.get(key);

  @override
  Future<void> put(String key, Object? value) => _box.put(key, value);

  @override
  Iterable<String> keysWithPrefix(String prefix) => _box.keys
      .whereType<String>()
      .where((String key) => key.startsWith(prefix));
}
