import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:vasool_os/features/customer/domain/entities/collection_location.dart';

part 'customer.freezed.dart';
part 'customer.g.dart';

enum CustomerStatus { active, inactive }

enum InterestType { flat, reducingBalance, none }

enum CollectionType { daily, weekly, monthly, custom }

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
