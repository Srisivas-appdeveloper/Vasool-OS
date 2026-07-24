import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

enum ReportSort { dateDescending, dateAscending, amountHighest, amountLowest }

/// Narrows a collection-backed report beyond its date range. [collectorId]
/// maps to "my collections only" today; a future Team module can populate it
/// from a real collector picker without changing this contract.
final class ReportFilter extends Equatable {
  const ReportFilter({
    this.customerId,
    this.collectorId,
    this.statuses = const <PaymentStatus>{},
    this.paymentMethods = const <PaymentMethod>{},
    this.searchTerm = '',
  });

  final String? collectorId;
  final String? customerId;
  final Set<PaymentMethod> paymentMethods;
  final String searchTerm;
  final Set<PaymentStatus> statuses;

  bool get isActive =>
      customerId != null ||
      collectorId != null ||
      statuses.isNotEmpty ||
      paymentMethods.isNotEmpty;

  ReportFilter copyWith({
    String? Function()? customerId,
    String? Function()? collectorId,
    Set<PaymentStatus>? statuses,
    Set<PaymentMethod>? paymentMethods,
    String? searchTerm,
  }) => ReportFilter(
    customerId: customerId == null ? this.customerId : customerId(),
    collectorId: collectorId == null ? this.collectorId : collectorId(),
    statuses: statuses ?? this.statuses,
    paymentMethods: paymentMethods ?? this.paymentMethods,
    searchTerm: searchTerm ?? this.searchTerm,
  );

  @override
  List<Object?> get props => <Object?>[
    customerId,
    collectorId,
    statuses,
    paymentMethods,
    searchTerm,
  ];
}
