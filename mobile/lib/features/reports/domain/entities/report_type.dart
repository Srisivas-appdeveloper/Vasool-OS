import 'package:vasool_os/l10n/app_localizations.dart';

/// The nine report types this sprint ships. Collector performance is a
/// placeholder until a collector/team directory module exists.
enum ReportType {
  dailyCollection,
  weeklyCollection,
  monthlyCollection,
  customerLedger,
  outstanding,
  missedCollections,
  collectorPerformance,
  cashSummary,
  paymentHistory,
}

extension ReportTypeLabel on ReportType {
  String get label => switch (this) {
    ReportType.dailyCollection => 'Daily collection report',
    ReportType.weeklyCollection => 'Weekly collection report',
    ReportType.monthlyCollection => 'Monthly collection report',
    ReportType.customerLedger => 'Customer ledger',
    ReportType.outstanding => 'Outstanding report',
    ReportType.missedCollections => 'Missed collections report',
    ReportType.collectorPerformance => 'Collector performance',
    ReportType.cashSummary => 'Cash summary',
    ReportType.paymentHistory => 'Payment history',
  };

  String localizedLabel(AppLocalizations strings) => switch (this) {
    ReportType.dailyCollection => strings.dailyCollectionReport,
    ReportType.weeklyCollection => strings.weeklyCollectionReport,
    ReportType.monthlyCollection => strings.monthlyCollectionReport,
    ReportType.customerLedger => strings.customerLedger,
    ReportType.outstanding => strings.outstandingReport,
    ReportType.missedCollections => strings.missedCollections,
    ReportType.collectorPerformance => strings.collectorPerformance,
    ReportType.cashSummary => strings.cashSummary,
    ReportType.paymentHistory => strings.paymentHistory,
  };

  String get description => switch (this) {
    ReportType.dailyCollection => "Today's collections against target",
    ReportType.weeklyCollection => 'Collections across the current week',
    ReportType.monthlyCollection => 'Collections across the current month',
    ReportType.customerLedger => 'Loan, payments, and balance for a customer',
    ReportType.outstanding => 'Customers with an open balance',
    ReportType.missedCollections => 'Occurrences that were not collected',
    ReportType.collectorPerformance => 'Collector totals (placeholder)',
    ReportType.cashSummary => 'Amount collected by payment method',
    ReportType.paymentHistory => 'Every recorded payment, newest first',
  };

  String localizedDescription(AppLocalizations strings) => description;
}
