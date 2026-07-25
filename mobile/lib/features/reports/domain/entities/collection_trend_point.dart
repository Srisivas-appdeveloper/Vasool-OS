import 'package:equatable/equatable.dart';

enum TrendBucket { daily, weekly, monthly }

final class TrendQuery extends Equatable {
  const TrendQuery({
    required this.startDate,
    required this.endDate,
    required this.bucket,
  });

  final TrendBucket bucket;
  final DateTime endDate;
  final DateTime startDate;

  @override
  List<Object?> get props => <Object?>[startDate, endDate, bucket];
}

/// One bucket on a collection trend chart. Amounts are integer minor units.
final class TrendPoint extends Equatable {
  const TrendPoint({
    required this.bucketStart,
    required this.dueAmountMinor,
    required this.collectedAmountMinor,
  });

  final DateTime bucketStart;
  final int collectedAmountMinor;
  final int dueAmountMinor;

  @override
  List<Object?> get props => <Object?>[
    bucketStart,
    dueAmountMinor,
    collectedAmountMinor,
  ];
}

/// One bucket on the customer growth chart.
final class CustomerGrowthPoint extends Equatable {
  const CustomerGrowthPoint({
    required this.bucketStart,
    required this.newCustomerCount,
    required this.totalCustomerCount,
  });

  final DateTime bucketStart;
  final int newCustomerCount;
  final int totalCustomerCount;

  @override
  List<Object?> get props => <Object?>[
    bucketStart,
    newCustomerCount,
    totalCustomerCount,
  ];
}
