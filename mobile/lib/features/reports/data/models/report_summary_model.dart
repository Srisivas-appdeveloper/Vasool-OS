import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';

/// Serializable form of [ReportSummary]. The JSON shape doubles as the local
/// cache format and the expected payload of a future reports API.
final class ReportSummaryModel {
  const ReportSummaryModel(this.summary);

  factory ReportSummaryModel.fromDomain(ReportSummary summary) =>
      ReportSummaryModel(summary);

  factory ReportSummaryModel.fromJson(Map<String, Object?> json) =>
      ReportSummaryModel(
        ReportSummary(
          totalCollections: (json['totalCollections'] as num?)?.toInt() ?? 0,
          totalAmountCollectedMinor:
              (json['totalAmountCollectedMinor'] as num?)?.toInt() ?? 0,
          outstandingAmountMinor:
              (json['outstandingAmountMinor'] as num?)?.toInt() ?? 0,
          missedCollectionsCount:
              (json['missedCollectionsCount'] as num?)?.toInt() ?? 0,
          partialPaymentsCount:
              (json['partialPaymentsCount'] as num?)?.toInt() ?? 0,
          collectionSuccessRatePercent:
              (json['collectionSuccessRatePercent'] as num?)?.toDouble() ?? 0,
          activeCustomerCount:
              (json['activeCustomerCount'] as num?)?.toInt() ?? 0,
          inactiveCustomerCount:
              (json['inactiveCustomerCount'] as num?)?.toInt() ?? 0,
        ),
      );

  final ReportSummary summary;

  ReportSummary toDomain() => summary;

  Map<String, Object?> toJson() => <String, Object?>{
    'totalCollections': summary.totalCollections,
    'totalAmountCollectedMinor': summary.totalAmountCollectedMinor,
    'outstandingAmountMinor': summary.outstandingAmountMinor,
    'missedCollectionsCount': summary.missedCollectionsCount,
    'partialPaymentsCount': summary.partialPaymentsCount,
    'collectionSuccessRatePercent': summary.collectionSuccessRatePercent,
    'activeCustomerCount': summary.activeCustomerCount,
    'inactiveCustomerCount': summary.inactiveCustomerCount,
  };
}
