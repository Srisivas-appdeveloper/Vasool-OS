import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/data/models/customer_model.dart';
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
