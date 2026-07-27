import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';

abstract interface class RouteOrderRepository {
  /// The collector's saved manual order for [date], or the most recently
  /// saved order from an earlier day if today has none yet ("remember
  /// preferred order").
  Future<List<String>> getManualOrder(String collectorId, DateTime date);

  Future<void> saveManualOrder(
    String collectorId,
    DateTime date,
    List<String> customerIdsInOrder,
  );

  /// Appends [customerId] to the end of [date]'s completion order for
  /// [collectorId]. Call this once per successful collection/skip so the
  /// "learned" heuristic can observe real visiting order over time.
  Future<void> recordCompletion({
    required String collectorId,
    required String customerId,
    required DateTime date,
  });

  /// Average completion-rank (0-based) per customer across the last
  /// [lookbackDays] days, excluding today. Customers with no history are
  /// simply absent from the result.
  Future<Map<String, double>> getLearnedAverageRanks(
    String collectorId, {
    int lookbackDays = 14,
  });

  Future<RouteSortMode> getSortMode(String collectorId);

  Future<void> saveSortMode(String collectorId, RouteSortMode mode);
}
