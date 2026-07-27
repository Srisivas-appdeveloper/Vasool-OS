import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

void main() {
  test('customer storage JSON round-trips without losing money or dates', () {
    final Customer original = _customer();

    final Customer restored = CustomerModel.fromStorage(
      CustomerModel.fromDomain(original).toStorage(),
    ).toDomain();

    expect(restored, original);
    expect(restored.loan.loanAmountMinor, 125050);
    expect(restored.createdAt.isUtc, isTrue);
  });

  test('sensitive identity getters expose only masked values', () {
    final Customer customer = _customer();

    expect(customer.maskedAadhaar, '•••• •••• 1234');
    expect(customer.maskedPan, 'AB••••4F');
  });

  test('collection locations round-trip through storage', () {
    final Customer original = _customer().copyWith(
      collectionLocations: <CollectionLocation>[
        const CollectionLocation(
          id: 'loc-1',
          type: CollectionLocationType.shop,
          label: 'Main Shop',
          address: '1 Shop Street',
          city: 'Chennai',
          state: 'Tamil Nadu',
          pinCode: '600002',
          latitude: 13.08,
          longitude: 80.27,
          isDefault: true,
        ),
        const CollectionLocation(
          id: 'loc-2',
          type: CollectionLocationType.home,
          label: 'Home',
          address: '12 Market Road',
          city: 'Chennai',
          state: 'Tamil Nadu',
          pinCode: '600001',
        ),
      ],
    );

    final Customer restored = CustomerModel.fromStorage(
      CustomerModel.fromDomain(original).toStorage(),
    ).toDomain();

    expect(restored, original);
    expect(restored.defaultLocation.id, 'loc-1');
  });

  test('legacy JSON without collectionLocations decodes to an empty list', () {
    final Map<String, Object?> legacyJson =
        jsonDecode(jsonEncode(_customer().toJson())) as Map<String, Object?>
          ..remove('collectionLocations');

    final Customer restored = CustomerModel.fromJson(legacyJson).toDomain();

    expect(restored.collectionLocations, isEmpty);
  });

  test(
    'defaultLocation synthesizes a location from the flat address fields '
    'when none are set',
    () {
      final Customer customer = _customer();

      final CollectionLocation location = customer.defaultLocation;

      expect(location.address, customer.address);
      expect(location.city, customer.city);
      expect(location.isDefault, isTrue);
      expect(location.hasCoordinates, isFalse);
    },
  );

  test(
    'defaultLocation falls back to the first entry when none is marked default',
    () {
      final Customer customer = _customer().copyWith(
        collectionLocations: const <CollectionLocation>[
          CollectionLocation(
            id: 'loc-1',
            type: CollectionLocationType.market,
            label: 'Market Stall',
            address: '3 Market Road',
            city: 'Chennai',
            state: 'Tamil Nadu',
            pinCode: '600003',
          ),
        ],
      );

      expect(customer.defaultLocation.id, 'loc-1');
    },
  );
}

Customer _customer() => Customer(
  id: 'customer-1',
  customerCode: 'CUS-0001',
  fullName: 'Anbu Selvan',
  mobileNumber: '9876543210',
  address: '12 Market Road',
  city: 'Chennai',
  state: 'Tamil Nadu',
  pinCode: '600001',
  aadhaarNumber: '234567891234',
  panNumber: 'ABCDE1234F',
  status: CustomerStatus.active,
  notes: 'Morning visit',
  loan: LoanInformation(
    loanAmountMinor: 125050,
    interestType: InterestType.flat,
    interestRateBasisPoints: 1200,
    startDate: DateTime.utc(2026, 7),
    endDate: DateTime.utc(2027, 7),
    collectionType: CollectionType.daily,
    collectionAmountMinor: 5000,
    outstandingAmountMinor: 125050,
    totalPaidMinor: 0,
    balanceMinor: 125050,
  ),
  createdAt: DateTime.utc(2026, 7, 24),
  updatedAt: DateTime.utc(2026, 7, 24),
);
