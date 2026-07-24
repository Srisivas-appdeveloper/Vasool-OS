import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/validation/collection_validation.dart';

void main() {
  group('CollectionValidation', () {
    test('parses rupee input into exact minor units', () {
      expect(CollectionValidation.amountToMinor('1,250.50'), 125050);
      expect(CollectionValidation.amountToMinor('10.5'), 1050);
      expect(CollectionValidation.amountToMinor('10.555'), isNull);
    });

    test('rejects zero and amounts above remaining balance', () {
      expect(
        CollectionValidation.paymentAmount('0', maximumMinor: 5000),
        isNotNull,
      );
      expect(
        CollectionValidation.paymentAmount('50.01', maximumMinor: 5000),
        isNotNull,
      );
      expect(
        CollectionValidation.paymentAmount('50', maximumMinor: 5000),
        isNull,
      );
    });

    test('requires notes for missed and cancelled status', () {
      expect(
        CollectionValidation.requiredStatusNote(
          '',
          status: PaymentStatus.missed,
          required: true,
        ),
        isNotNull,
      );
      expect(
        CollectionValidation.requiredStatusNote(
          'Customer unavailable',
          status: PaymentStatus.cancelled,
          required: true,
        ),
        isNull,
      );
    });
  });
}
