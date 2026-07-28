import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';

void main() {
  group('LoanDuration and Date Addition', () {
    test('addMonthsToDate adds exact months cleanly across month boundaries', () {
      final DateTime start = DateTime.utc(2026, 7, 28);
      expect(addMonthsToDate(start, 1), DateTime.utc(2026, 8, 28));
      expect(addMonthsToDate(start, 2), DateTime.utc(2026, 9, 28));
      expect(addMonthsToDate(start, 3), DateTime.utc(2026, 10, 28));
      expect(addMonthsToDate(start, 6), DateTime.utc(2027, 1, 28));
      expect(addMonthsToDate(start, 12), DateTime.utc(2027, 7, 28));
    });

    test('addMonthsToDate handles month-end clamping (e.g. Jan 31 + 1 month = Feb 28)', () {
      final DateTime jan31 = DateTime.utc(2026, 1, 31);
      expect(addMonthsToDate(jan31, 1), DateTime.utc(2026, 2, 28));
    });

    test('calculateEndDateFromDuration calculates correct end date', () {
      final DateTime start = DateTime.utc(2026, 7, 1);
      expect(
        calculateEndDateFromDuration(start, LoanDuration.oneMonth),
        DateTime.utc(2026, 8, 1),
      );
      expect(
        calculateEndDateFromDuration(start, LoanDuration.threeMonths),
        DateTime.utc(2026, 10, 1),
      );
      expect(
        calculateEndDateFromDuration(start, LoanDuration.custom),
        start,
      );
    });
  });

  group('LoanInformation Computed Metrics', () {
    test('calculates total collection days, total, completed, and pending installments', () {
      final LoanInformation loan = LoanInformation(
        loanAmountMinor: 1000000, // ₹10,000
        interestType: InterestType.flat,
        interestRateBasisPoints: 1000,
        startDate: DateTime.utc(2026, 7, 1),
        endDate: DateTime.utc(2026, 8, 1),
        collectionType: CollectionType.daily,
        collectionAmountMinor: 10000, // ₹100 / day
        outstandingAmountMinor: 900000,
        totalPaidMinor: 100000, // 10 installments paid
        balanceMinor: 900000,
      );

      expect(loan.totalCollectionDays, 31);
      expect(loan.totalInstallments, 100);
      expect(loan.completedInstallments, 10);
      expect(loan.pendingInstallments, 90);
      expect(loan.durationText, '1 Month');
    });

    test('nextCollectionDate is null when loan is fully paid', () {
      final LoanInformation paidLoan = LoanInformation(
        loanAmountMinor: 1000000,
        interestType: InterestType.flat,
        interestRateBasisPoints: 1000,
        startDate: DateTime.utc(2026, 7, 1),
        endDate: DateTime.utc(2026, 8, 1),
        collectionType: CollectionType.daily,
        collectionAmountMinor: 10000,
        outstandingAmountMinor: 0,
        totalPaidMinor: 1000000,
        balanceMinor: 0,
      );

      expect(paidLoan.nextCollectionDate, isNull);
    });
  });
}
