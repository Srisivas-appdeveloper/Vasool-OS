import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/reports/data/models/report_summary_model.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';

void main() {
  test('round-trips through JSON without loss', () {
    const ReportSummary summary = ReportSummary(
      totalCollections: 42,
      totalAmountCollectedMinor: 500000,
      outstandingAmountMinor: 1200000,
      missedCollectionsCount: 3,
      partialPaymentsCount: 5,
      collectionSuccessRatePercent: 76,
      activeCustomerCount: 30,
      inactiveCustomerCount: 4,
    );

    final ReportSummaryModel decoded = ReportSummaryModel.fromJson(
      ReportSummaryModel.fromDomain(summary).toJson(),
    );

    expect(decoded.toDomain(), summary);
  });

  test('tolerates missing fields from older caches', () {
    final ReportSummaryModel decoded = ReportSummaryModel.fromJson(
      const <String, Object?>{'totalCollections': 10},
    );

    expect(decoded.toDomain().totalCollections, 10);
    expect(decoded.toDomain().outstandingAmountMinor, 0);
  });
}
