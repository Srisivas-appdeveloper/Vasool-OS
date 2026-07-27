import 'package:vasool_os/core/utils/geo_utils.dart';
import 'package:vasool_os/features/collection/domain/entities/geo_position.dart';
import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

/// Orders today's customers per the selected [RouteSortMode]. Pure and
/// framework-free so it's testable without Riverpod or geolocator.
final class RankCustomersForRoute {
  const RankCustomersForRoute();

  List<Customer> call({
    required List<Customer> customers,
    required RouteSortMode mode,
    GeoPosition? currentPosition,
    Map<String, double>? learnedRanks,
    List<String>? manualOrder,
  }) {
    switch (mode) {
      case RouteSortMode.manual:
        return _byManualOrder(customers, manualOrder ?? const <String>[]);
      case RouteSortMode.nearest:
        return _byNearest(customers, currentPosition);
      case RouteSortMode.learned:
        return _byLearned(
          customers,
          learnedRanks ?? const <String, double>{},
          manualOrder ?? const <String>[],
        );
    }
  }

  List<Customer> _byManualOrder(List<Customer> customers, List<String> order) {
    final Map<String, int> indexOf = <String, int>{
      for (int i = 0; i < order.length; i++) order[i]: i,
    };
    final List<Customer> sorted = List<Customer>.of(customers);
    sorted.sort((Customer a, Customer b) {
      final int? indexA = indexOf[a.id];
      final int? indexB = indexOf[b.id];
      if (indexA != null && indexB != null) {
        return indexA.compareTo(indexB);
      }
      if (indexA != null) {
        return -1;
      }
      if (indexB != null) {
        return 1;
      }
      return a.fullName.compareTo(b.fullName);
    });
    return sorted;
  }

  List<Customer> _byNearest(List<Customer> customers, GeoPosition? position) {
    final List<Customer> sorted = List<Customer>.of(customers);
    sorted.sort((Customer a, Customer b) {
      final double? distanceA = _distanceMeters(a, position);
      final double? distanceB = _distanceMeters(b, position);
      if (distanceA != null && distanceB != null) {
        return distanceA.compareTo(distanceB);
      }
      if (distanceA != null) {
        return -1;
      }
      if (distanceB != null) {
        return 1;
      }
      return a.fullName.compareTo(b.fullName);
    });
    return sorted;
  }

  List<Customer> _byLearned(
    List<Customer> customers,
    Map<String, double> ranks,
    List<String> manualOrder,
  ) {
    final Map<String, int> manualIndex = <String, int>{
      for (int i = 0; i < manualOrder.length; i++) manualOrder[i]: i,
    };
    final List<Customer> sorted = List<Customer>.of(customers);
    sorted.sort((Customer a, Customer b) {
      final double? rankA = ranks[a.id];
      final double? rankB = ranks[b.id];
      if (rankA != null && rankB != null) {
        return rankA.compareTo(rankB);
      }
      if (rankA != null) {
        return -1;
      }
      if (rankB != null) {
        return 1;
      }
      final int? indexA = manualIndex[a.id];
      final int? indexB = manualIndex[b.id];
      if (indexA != null && indexB != null) {
        return indexA.compareTo(indexB);
      }
      if (indexA != null) {
        return -1;
      }
      if (indexB != null) {
        return 1;
      }
      return a.fullName.compareTo(b.fullName);
    });
    return sorted;
  }

  double? _distanceMeters(Customer customer, GeoPosition? position) {
    if (position == null) {
      return null;
    }
    final loc = customer.defaultLocation;
    if (!loc.hasCoordinates) {
      return null;
    }
    return haversineMeters(
      position.latitude,
      position.longitude,
      loc.latitude!,
      loc.longitude!,
    );
  }
}
