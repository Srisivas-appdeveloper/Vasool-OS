import 'package:equatable/equatable.dart';

/// One row of the Collector Performance report.
///
/// Placeholder: there is no collector/team directory yet, so this reflects
/// only the signed-in collector. A future Team module can populate multiple
/// entries through the same [ReportRepository] contract.
final class CollectorPerformanceEntry extends Equatable {
  const CollectorPerformanceEntry({
    required this.collectorId,
    required this.collectorName,
    required this.collectionsCount,
    required this.collectedAmountMinor,
    required this.targetAmountMinor,
    required this.successRatePercent,
  });

  final int collectedAmountMinor;
  final int collectionsCount;
  final String collectorId;
  final String collectorName;
  final double successRatePercent;
  final int targetAmountMinor;

  @override
  List<Object?> get props => <Object?>[
    collectorId,
    collectorName,
    collectionsCount,
    collectedAmountMinor,
    targetAmountMinor,
    successRatePercent,
  ];
}
