import 'dart:convert';

import 'package:vasool_os/features/collection/data/datasources/route_order_local_data_source.dart';
import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';
import 'package:vasool_os/features/collection/domain/repositories/route_order_repository.dart';

final class RouteOrderRepositoryImpl implements RouteOrderRepository {
  RouteOrderRepositoryImpl(this._local, {required String businessId})
    : _keyPrefix = '$businessId:';

  static const int _manualOrderLookbackDays = 30;

  final RouteOrderLocalDataSource _local;
  final String _keyPrefix;

  @override
  Future<List<String>> getManualOrder(
    String collectorId,
    DateTime date,
  ) async {
    for (int i = 0; i <= _manualOrderLookbackDays; i++) {
      final List<String> order = _readOrder(
        _manualKey(collectorId, date.subtract(Duration(days: i))),
      );
      if (order.isNotEmpty) {
        return order;
      }
    }
    return const <String>[];
  }

  @override
  Future<void> saveManualOrder(
    String collectorId,
    DateTime date,
    List<String> customerIdsInOrder,
  ) => _local.put(_manualKey(collectorId, date), jsonEncode(customerIdsInOrder));

  @override
  Future<void> recordCompletion({
    required String collectorId,
    required String customerId,
    required DateTime date,
  }) async {
    final String key = _completionKey(collectorId, date);
    final List<String> order = _readOrder(key);
    if (order.contains(customerId)) {
      return;
    }
    await _local.put(key, jsonEncode(<String>[...order, customerId]));
  }

  @override
  Future<Map<String, double>> getLearnedAverageRanks(
    String collectorId, {
    int lookbackDays = 14,
  }) async {
    final DateTime today = _dateOnly(DateTime.now());
    final Map<String, List<int>> ranksByCustomer = <String, List<int>>{};
    for (int i = 1; i <= lookbackDays; i++) {
      final List<String> order = _readOrder(
        _completionKey(collectorId, today.subtract(Duration(days: i))),
      );
      for (int rank = 0; rank < order.length; rank++) {
        ranksByCustomer.putIfAbsent(order[rank], () => <int>[]).add(rank);
      }
    }
    return <String, double>{
      for (final MapEntry<String, List<int>> entry in ranksByCustomer.entries)
        entry.key:
            entry.value.reduce((int a, int b) => a + b) / entry.value.length,
    };
  }

  @override
  Future<RouteSortMode> getSortMode(String collectorId) async {
    final Object? value = _local.get(_sortModeKey(collectorId));
    if (value is! String) {
      return RouteSortMode.manual;
    }
    return RouteSortMode.values.firstWhere(
      (RouteSortMode mode) => mode.name == value,
      orElse: () => RouteSortMode.manual,
    );
  }

  @override
  Future<void> saveSortMode(String collectorId, RouteSortMode mode) =>
      _local.put(_sortModeKey(collectorId), mode.name);

  List<String> _readOrder(String key) {
    final Object? value = _local.get(key);
    if (value is! String) {
      return const <String>[];
    }
    final Object? decoded = jsonDecode(value);
    if (decoded is! List) {
      return const <String>[];
    }
    return decoded.cast<String>();
  }

  String _manualKey(String collectorId, DateTime date) =>
      '${_keyPrefix}manual:$collectorId:${_dateKey(date)}';

  String _completionKey(String collectorId, DateTime date) =>
      '${_keyPrefix}completion:$collectorId:${_dateKey(date)}';

  String _sortModeKey(String collectorId) =>
      '${_keyPrefix}sortMode:$collectorId';

  DateTime _dateOnly(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  String _dateKey(DateTime date) =>
      _dateOnly(date).toIso8601String().split('T').first;
}
