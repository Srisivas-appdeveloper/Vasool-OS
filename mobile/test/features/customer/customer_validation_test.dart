import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/domain/validation/customer_validation.dart';

void main() {
  group('CustomerValidation', () {
    test('accepts Indian names and rejects incomplete names', () {
      expect(CustomerValidation.fullName('ஸ்ரீ வாஸ்'), isNull);
      expect(CustomerValidation.fullName(''), isNotNull);
      expect(CustomerValidation.fullName('1 Customer'), isNotNull);
    });

    test('validates Indian mobile, PIN, Aadhaar and PAN formats', () {
      expect(CustomerValidation.phone('98765 43210'), isNull);
      expect(CustomerValidation.phone('1234567890'), isNotNull);
      expect(CustomerValidation.pinCode('600001'), isNull);
      expect(CustomerValidation.aadhaar('2345 6789 1234'), isNull);
      expect(CustomerValidation.pan('abcde1234f'), isNull);
    });

    test('converts rupees to exact integer paise', () {
      expect(CustomerValidation.amountToMinor('1,234.56'), 123456);
      expect(CustomerValidation.amountToMinor('not money'), isNull);
      expect(
        CustomerValidation.positiveAmount('0', label: 'Loan amount'),
        'Loan amount must be greater than zero',
      );
    });

    test('rejects an end date before the start date', () {
      expect(
        CustomerValidation.dateRange(DateTime.utc(2026, 2), DateTime.utc(2026)),
        isNotNull,
      );
    });
  });
}
