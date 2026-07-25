import 'package:equatable/equatable.dart';

/// One labelled share of a distribution chart: outstanding buckets, payment
/// statuses, or cash-summary payment methods all use this shape.
final class AmountBreakdown extends Equatable {
  const AmountBreakdown({
    required this.label,
    required this.count,
    required this.amountMinor,
  });

  final int amountMinor;
  final int count;
  final String label;

  @override
  List<Object?> get props => <Object?>[label, count, amountMinor];
}
