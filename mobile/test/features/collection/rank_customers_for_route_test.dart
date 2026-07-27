import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/geo_position.dart';
import 'package:vasool_os/features/collection/domain/entities/route_sort_mode.dart';
import 'package:vasool_os/features/collection/domain/usecases/rank_customers_for_route.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

void main() {
  const RankCustomersForRoute rank = RankCustomersForRoute();

  final Customer kumar = _customer(id: 'kumar', fullName: 'Kumar');
  final Customer ravi = _customer(id: 'ravi', fullName: 'Ravi');
  final Customer mani = _customer(id: 'mani', fullName: 'Mani');

  group('manual mode', () {
    test('orders customers by the saved manual order', () {
      final List<Customer> result = rank(
        customers: <Customer>[kumar, ravi, mani],
        mode: RouteSortMode.manual,
        manualOrder: <String>['ravi', 'mani', 'kumar'],
      );

      expect(result.map((Customer c) => c.id), <String>['ravi', 'mani', 'kumar']);
    });

    test('appends customers missing from the manual order alphabetically', () {
      final List<Customer> result = rank(
        customers: <Customer>[kumar, ravi, mani],
        mode: RouteSortMode.manual,
        manualOrder: <String>['ravi'],
      );

      expect(result.map((Customer c) => c.id), <String>['ravi', 'kumar', 'mani']);
    });

    test('falls back entirely to alphabetical order with no manual order', () {
      final List<Customer> result = rank(
        customers: <Customer>[ravi, kumar, mani],
        mode: RouteSortMode.manual,
      );

      expect(result.map((Customer c) => c.id), <String>['kumar', 'mani', 'ravi']);
    });
  });

  group('nearest mode', () {
    test('sorts customers by distance to the current position', () {
      final Customer near = _customer(
        id: 'near',
        fullName: 'Near',
        latitude: 13.0827,
        longitude: 80.2707,
      );
      final Customer far = _customer(
        id: 'far',
        fullName: 'Far',
        latitude: 13.5,
        longitude: 80.8,
      );

      final List<Customer> result = rank(
        customers: <Customer>[far, near],
        mode: RouteSortMode.nearest,
        currentPosition: const GeoPosition(latitude: 13.0827, longitude: 80.2707),
      );

      expect(result.map((Customer c) => c.id), <String>['near', 'far']);
    });

    test('sinks customers without coordinates to the end', () {
      final Customer withGeo = _customer(
        id: 'with-geo',
        fullName: 'WithGeo',
        latitude: 13.0827,
        longitude: 80.2707,
      );
      final Customer withoutGeo = _customer(id: 'without-geo', fullName: 'A');

      final List<Customer> result = rank(
        customers: <Customer>[withoutGeo, withGeo],
        mode: RouteSortMode.nearest,
        currentPosition: const GeoPosition(latitude: 13.0827, longitude: 80.2707),
      );

      expect(result.map((Customer c) => c.id), <String>['with-geo', 'without-geo']);
    });

    test('falls back to alphabetical order with no current position', () {
      final List<Customer> result = rank(
        customers: <Customer>[ravi, kumar],
        mode: RouteSortMode.nearest,
      );

      expect(result.map((Customer c) => c.id), <String>['kumar', 'ravi']);
    });
  });

  group('learned mode', () {
    test('sorts customers with history by ascending average rank', () {
      final List<Customer> result = rank(
        customers: <Customer>[kumar, ravi, mani],
        mode: RouteSortMode.learned,
        learnedRanks: <String, double>{'ravi': 0, 'mani': 1, 'kumar': 2},
      );

      expect(result.map((Customer c) => c.id), <String>['ravi', 'mani', 'kumar']);
    });

    test('falls back to manual order for customers with no learned history', () {
      final List<Customer> result = rank(
        customers: <Customer>[kumar, ravi, mani],
        mode: RouteSortMode.learned,
        learnedRanks: <String, double>{'kumar': 0},
        manualOrder: <String>['mani', 'ravi'],
      );

      expect(result.map((Customer c) => c.id), <String>['kumar', 'mani', 'ravi']);
    });
  });
}

Customer _customer({
  required String id,
  required String fullName,
  double? latitude,
  double? longitude,
}) => Customer(
  id: id,
  customerCode: 'CUS-$id',
  fullName: fullName,
  mobileNumber: '9876543210',
  address: '12 Market Road',
  city: 'Chennai',
  state: 'Tamil Nadu',
  pinCode: '600001',
  status: CustomerStatus.active,
  notes: '',
  collectionLocations: latitude == null
      ? const <CollectionLocation>[]
      : <CollectionLocation>[
          CollectionLocation(
            id: '$id-shop',
            type: CollectionLocationType.shop,
            label: 'Shop',
            address: '1 Shop Street',
            city: 'Chennai',
            state: 'Tamil Nadu',
            pinCode: '600002',
            latitude: latitude,
            longitude: longitude,
            isDefault: true,
          ),
        ],
  loan: LoanInformation(
    loanAmountMinor: 100000,
    interestType: InterestType.flat,
    interestRateBasisPoints: 1200,
    startDate: DateTime.utc(2026, 7),
    endDate: DateTime.utc(2027, 7),
    collectionType: CollectionType.daily,
    collectionAmountMinor: 5000,
    outstandingAmountMinor: 100000,
    totalPaidMinor: 0,
    balanceMinor: 100000,
  ),
  createdAt: DateTime.utc(2026, 7, 24),
  updatedAt: DateTime.utc(2026, 7, 24),
);
