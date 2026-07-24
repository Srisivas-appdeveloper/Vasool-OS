import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

void main() {
  group('HiveCustomerLocalDataSource', () {
    late Directory directory;
    late Box<Object?> box;
    late HiveCustomerLocalDataSource source;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('vasool_customer_test');
      Hive.init(directory.path);
      box = await Hive.openBox<Object?>('customers');
      source = HiveCustomerLocalDataSource(box, businessId: 'business-1');
    });

    tearDown(() async {
      await box.close();
      await Hive.deleteBoxFromDisk('customers');
      await directory.delete(recursive: true);
    });

    test('stores and retrieves a customer by stable UUID key', () async {
      final CustomerModel model = CustomerModel.fromDomain(_customer());

      await source.put(model);

      expect((await source.getById('customer-1'))?.toDomain(), model.customer);
      expect(await source.getAll(), hasLength(1));
    });

    test('never exposes another business tenant from the shared box', () async {
      final HiveCustomerLocalDataSource other = HiveCustomerLocalDataSource(
        box,
        businessId: 'business-2',
      );
      await source.put(CustomerModel.fromDomain(_customer()));

      expect(await other.getAll(), isEmpty);
      expect(await other.getById('customer-1'), isNull);
    });
  });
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
  status: CustomerStatus.active,
  notes: '',
  loan: LoanInformation(
    loanAmountMinor: 100000,
    interestType: InterestType.flat,
    interestRateBasisPoints: 1000,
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
