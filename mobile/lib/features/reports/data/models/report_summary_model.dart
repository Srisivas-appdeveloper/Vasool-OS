import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';

/// Serializable form of [ReportSummary]. The JSON shape doubles as the local
/// cache format and the expected payload of a future reports API.
final class ReportSummaryModel {
  const ReportSummaryModel(this.summary);

  factory ReportSummaryModel.fromDomain(ReportSummary summary) =>
      ReportSummaryModel(summary);

  factory ReportSummaryModel.fromJson(Map<String, Object?> json) {
    final Map<String, Object?> payload = (json['data'] is Map<String, Object?>)
        ? json['data'] as Map<String, Object?>
        : json;

    return ReportSummaryModel(
      ReportSummary(
        totalCollections:
            ((payload['totalCollections'] ?? payload['total_collections']) as num?)?.toInt() ?? 0,
        totalAmountCollectedMinor:
            ((payload['totalAmountCollectedMinor'] ?? payload['total_amount_collected_minor']) as num?)?.toInt() ?? 0,
        outstandingAmountMinor:
            ((payload['outstandingAmountMinor'] ?? payload['outstanding_amount_minor']) as num?)?.toInt() ?? 0,
        missedCollectionsCount:
            ((payload['missedCollectionsCount'] ?? payload['missed_collections_count']) as num?)?.toInt() ?? 0,
        partialPaymentsCount:
            ((payload['partialPaymentsCount'] ?? payload['partial_payments_count']) as num?)?.toInt() ?? 0,
        collectionSuccessRatePercent:
            ((payload['collectionSuccessRatePercent'] ?? payload['collection_success_rate_percent']) as num?)?.toDouble() ?? 0,
        activeCustomerCount:
            ((payload['activeCustomerCount'] ?? payload['active_customers']) as num?)?.toInt() ?? 0,
        inactiveCustomerCount:
            ((payload['inactiveCustomerCount'] ?? payload['inactive_customers']) as num?)?.toInt() ?? 0,
      ),
    );
  }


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
