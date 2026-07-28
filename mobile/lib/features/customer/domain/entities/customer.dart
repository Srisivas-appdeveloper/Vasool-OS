import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';

part 'customer.freezed.dart';
part 'customer.g.dart';

enum CustomerStatus { active, inactive, pendingDelete, archived }

enum InterestType { flat, reducingBalance, none }

enum CollectionType { daily, weekly, monthly, custom }

enum LoanDuration {
  oneMonth(1, '1 Month'),
  twoMonths(2, '2 Months'),
  threeMonths(3, '3 Months'),
  sixMonths(6, '6 Months'),
  twelveMonths(12, '12 Months'),
  custom(0, 'Custom');

  const LoanDuration(this.months, this.label);
  final int months;
  final String label;

  static LoanDuration fromMonths(int months) => switch (months) {
        1 => LoanDuration.oneMonth,
        2 => LoanDuration.twoMonths,
        3 => LoanDuration.threeMonths,
        6 => LoanDuration.sixMonths,
        12 => LoanDuration.twelveMonths,
        _ => LoanDuration.custom,
      };
}

DateTime addMonthsToDate(DateTime from, int months) {
  if (months == 0) return from;
  int year = from.year;
  int month = from.month + months;
  year += (month - 1) ~/ 12;
  month = ((month - 1) % 12) + 1;
  int day = from.day;
  final int daysInMonth = DateTime(year, month + 1, 0).day;
  if (day > daysInMonth) {
    day = daysInMonth;
  }
  return DateTime.utc(year, month, day, from.hour, from.minute, from.second);
}

DateTime calculateEndDateFromDuration(DateTime startDate, LoanDuration duration) {
  if (duration == LoanDuration.custom || duration.months == 0) {
    return startDate;
  }
  return addMonthsToDate(startDate, duration.months);
}

@freezed
abstract class LoanInformation with _$LoanInformation {
  const factory LoanInformation({
    required int loanAmountMinor,
    required InterestType interestType,
    required int interestRateBasisPoints,
    required DateTime startDate,
    required DateTime endDate,
    required CollectionType collectionType,
    required int collectionAmountMinor,
    required int outstandingAmountMinor,
    required int totalPaidMinor,
    required int balanceMinor,
  }) = _LoanInformation;

  const LoanInformation._();

  factory LoanInformation.fromJson(Map<String, Object?> json) =>
      _$LoanInformationFromJson(json);

  double get interestRatePercent => interestRateBasisPoints / 100;

  int get totalCollectionDays {
    final int diff = endDate.difference(startDate).inDays;
    return diff <= 0 ? 1 : diff;
  }

  int get totalInstallments {
    if (collectionAmountMinor > 0) {
      return (loanAmountMinor / collectionAmountMinor).ceil();
    }
    return switch (collectionType) {
      CollectionType.daily => totalCollectionDays,
      CollectionType.weekly => (totalCollectionDays / 7).ceil().clamp(1, 99999),
      CollectionType.monthly =>
        ((endDate.year - startDate.year) * 12 + (endDate.month - startDate.month)).clamp(1, 99999),
      CollectionType.custom => totalCollectionDays,
    };
  }

  int get completedInstallments {
    if (collectionAmountMinor > 0) {
      return (totalPaidMinor / collectionAmountMinor).floor();
    }
    return 0;
  }

  int get pendingInstallments =>
      (totalInstallments - completedInstallments).clamp(0, totalInstallments);

  DateTime? get nextCollectionDate {
    if (outstandingAmountMinor <= 0 || balanceMinor <= 0) {
      return null;
    }
    final DateTime today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final DateTime start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );
    final DateTime end = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    );

    if (today.isBefore(start)) {
      return start;
    }
    if (today.isAfter(end)) {
      return end;
    }

    return switch (collectionType) {
      CollectionType.daily => today,
      CollectionType.weekly => () {
          final DateTime target = start.add(Duration(days: 7 * completedInstallments));
          return target.isBefore(today) ? today : (target.isAfter(end) ? end : target);
        }(),
      CollectionType.monthly => () {
          final DateTime target = addMonthsToDate(start, completedInstallments);
          return target.isBefore(today) ? today : (target.isAfter(end) ? end : target);
        }(),
      CollectionType.custom => today,
    };
  }

  String get durationText {
    final int monthDiff =
        (endDate.year - startDate.year) * 12 + (endDate.month - startDate.month);
    if (startDate.day == endDate.day ||
        (endDate.day >= 28 && startDate.day >= 28)) {
      if (monthDiff == 1) return '1 Month';
      if (monthDiff == 2) return '2 Months';
      if (monthDiff == 3) return '3 Months';
      if (monthDiff == 6) return '6 Months';
      if (monthDiff == 12) return '12 Months';
    }
    return '$totalCollectionDays Days';
  }
}

@freezed
abstract class Customer with _$Customer {
  const factory Customer({
    required String id,
    required String customerCode,
    required String fullName,
    required String mobileNumber,
    required String address,
    required String city,
    required String state,
    required String pinCode,
    required CustomerStatus status,
    required String notes,
    required LoanInformation loan,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? alternateNumber,
    String? email,
    String? aadhaarNumber,
    String? panNumber,
    String? photoPath,
    DateTime? deletedAt,
    @Default(<CollectionLocation>[]) List<CollectionLocation> collectionLocations,
  }) = _Customer;

  const Customer._();

  factory Customer.fromJson(Map<String, Object?> json) =>
      _$CustomerFromJson(json);

  bool get isDeleted => deletedAt != null;

  bool get isArchived => status == CustomerStatus.archived;

  /// The collection point to use for navigate/distance features.
  ///
  /// Falls back to a location synthesized from the flat address fields so
  /// every existing customer works with zero backfill.
  CollectionLocation get defaultLocation {
    if (collectionLocations.isEmpty) {
      return CollectionLocation(
        id: 'legacy-default',
        type: CollectionLocationType.other,
        label: 'Primary',
        address: address,
        city: city,
        state: state,
        pinCode: pinCode,
        isDefault: true,
      );
    }
    return collectionLocations.firstWhere(
      (CollectionLocation location) => location.isDefault,
      orElse: () => collectionLocations.first,
    );
  }

  String? get maskedAadhaar {
    final String? value = aadhaarNumber;
    if (value == null || value.length < 4) {
      return null;
    }
    return '•••• •••• ${value.substring(value.length - 4)}';
  }

  String? get maskedPan {
    final String? value = panNumber;
    if (value == null || value.length < 4) {
      return null;
    }
    return '${value.substring(0, 2)}••••${value.substring(value.length - 2)}';
  }
}
