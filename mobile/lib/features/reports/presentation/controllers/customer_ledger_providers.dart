import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

final customerLedgerProvider = FutureProvider.autoDispose
    .family<CustomerLedger?, String>(
      (Ref ref, String customerId) =>
          ref.watch(getCustomerLedgerProvider).call(customerId),
    );

/// Backs the customer picker shown when the ledger report opens without a
/// customer selected. Kept local to the reports module rather than reusing
/// the customer module's own search page, which is not built to hand back a
/// picked customer.
final ledgerCustomerSearchProvider = FutureProvider.autoDispose
    .family<CustomerPage, String>(
      (Ref ref, String term) =>
          ref.watch(getCustomersProvider).call(CustomerQuery(searchTerm: term)),
    );

/// Whole-business snapshot used by report screens that have no list
/// controller of their own (Outstanding, Cash Summary, Collector
/// Performance).
final reportSummaryProvider = FutureProvider.autoDispose
    .family<ReportSummary, ReportDateRange>(
      (Ref ref, ReportDateRange range) =>
          ref.watch(getReportSummaryProvider).call(range),
    );
