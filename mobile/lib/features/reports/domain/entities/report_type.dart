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
}
