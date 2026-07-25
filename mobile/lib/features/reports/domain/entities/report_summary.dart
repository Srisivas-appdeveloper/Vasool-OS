import 'package:equatable/equatable.dart';

/// The figures shown as report summary cards. Amounts are integer minor
/// units.
final class ReportSummary extends Equatable {
  const ReportSummary({
    required this.totalCollections,
    required this.totalAmountCollectedMinor,
    required this.outstandingAmountMinor,
    required this.missedCollectionsCount,
    required this.partialPaymentsCount,
    required this.collectionSuccessRatePercent,
    required this.activeCustomerCount,
    required this.inactiveCustomerCount,
  });

  static const ReportSummary empty = ReportSummary(
    totalCollections: 0,
    totalAmountCollectedMinor: 0,
    outstandingAmountMinor: 0,
    missedCollectionsCount: 0,
    partialPaymentsCount: 0,
    collectionSuccessRatePercent: 0,
    activeCustomerCount: 0,
    inactiveCustomerCount: 0,
  );

  final int activeCustomerCount;
  final double collectionSuccessRatePercent;
  final int inactiveCustomerCount;
  final int missedCollectionsCount;
  final int outstandingAmountMinor;
  final int partialPaymentsCount;
  final int totalAmountCollectedMinor;
  final int totalCollections;

  @override
  List<Object?> get props => <Object?>[
    totalCollections,
    totalAmountCollectedMinor,
    outstandingAmountMinor,
    missedCollectionsCount,
    partialPaymentsCount,
    collectionSuccessRatePercent,
    activeCustomerCount,
    inactiveCustomerCount,
  ];
}
