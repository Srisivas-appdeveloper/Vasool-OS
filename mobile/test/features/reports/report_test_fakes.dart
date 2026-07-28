import 'package:vasool_os/core/services/api/report_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/collector_performance_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

final class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService(this.status);

  NetworkStatus status;

  @override
  Stream<NetworkStatus> get changes => Stream<NetworkStatus>.value(status);

  @override
  Future<NetworkStatus> currentStatus() async => status;
}

final class FakeReportApiService implements ReportApiService {
  FakeReportApiService({this.summaryResponse = const <String, Object?>{}});

  Map<String, Object?> summaryResponse;
  int getSummaryCalls = 0;

  @override
  Future<Map<String, Object?>> getSummary({
    required String startDate,
    required String endDate,
  }) async {
    getSummaryCalls += 1;
    return summaryResponse;
  }

  @override
  Future<List<Map<String, Object?>>> getOutstandingReport({
    String? search,
    String? sortBy,
  }) async => const <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>?> getCustomerLedger(String customerId) async =>
      null;

  @override
  Future<List<Map<String, Object?>>> getCashSummary({
    required String startDate,
    required String endDate,
  }) async => const <Map<String, Object?>>[];

  @override
  Future<List<Map<String, Object?>>> getCollectorPerformance({
    required String startDate,
    required String endDate,
  }) async => const <Map<String, Object?>>[];
}

final class RecordingLogger implements AppLogger {
  @override
  void debug(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, [Map<String, Object?> context = const {}]) {}

  @override
  void warning(String message, [Map<String, Object?> context = const {}]) {}
}

final class FakeCustomerRepository implements CustomerRepository {
  FakeCustomerRepository(this.values);

  final List<Customer> values;

  @override
  Future<void> deleteCustomer(String customerId) async {}

  @override
  Future<void> archiveCustomer(String customerId) async {}

  @override
  Future<void> cascadeDeleteCustomer(String customerId) async {}

  @override
  Future<Customer> unarchiveCustomer(String customerId) async =>
      values.firstWhere((Customer item) => item.id == customerId);

  @override
  Future<List<Customer>> getArchivedCustomers() async => <Customer>[];

  @override
  Future<Customer?> getCustomer(String customerId) async {
    for (final Customer customer in values) {
      if (customer.id == customerId) {
        return customer;
      }
    }
    return null;
  }

  @override
  Future<CustomerPage> getCustomers(CustomerQuery query) async {
    final String term = query.searchTerm.trim().toLowerCase();
    final List<Customer> matches = values
        .where(
          (Customer item) =>
              term.isEmpty ||
              item.fullName.toLowerCase().contains(term) ||
              item.customerCode.toLowerCase().contains(term),
        )
        .toList();
    final int start = (query.page - 1) * query.pageSize;
    final List<Customer> items = start >= matches.length
        ? const <Customer>[]
        : matches.sublist(
            start,
            (start + query.pageSize).clamp(0, matches.length),
          );
    return CustomerPage(
      items: items,
      total: matches.length,
      page: query.page,
      pageSize: query.pageSize,
    );
  }

  @override
  Future<Customer> saveCustomer(Customer customer) async => customer;
}

final class FakeCollectionRepository implements CollectionRepository {
  FakeCollectionRepository(this.values);

  final List<Collection> values;
  bool failCollections = false;
  bool failTotals = false;

  @override
  Future<void> ensureScheduledForDate(DateTime date) async {}

  @override
  Future<Collection?> getCollection(String collectionId) async {
    for (final Collection collection in values) {
      if (collection.id == collectionId) {
        return collection;
      }
    }
    return null;
  }

  @override
  Future<CollectionPage> getCollections(CollectionQuery query) async {
    if (failCollections) {
      throw StateError('collections unavailable');
    }
    final List<Collection> matches = values
        .where((Collection item) => _matches(item, query))
        .toList();
    final int start = (query.page - 1) * query.pageSize;
    final List<Collection> items = start >= matches.length
        ? const <Collection>[]
        : matches.sublist(
            start,
            (start + query.pageSize).clamp(0, matches.length),
          );
    return CollectionPage(
      items: items,
      total: matches.length,
      page: query.page,
      pageSize: query.pageSize,
    );
  }

  @override
  Future<CollectionTotals> getTotals({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (failTotals) {
      throw StateError('totals unavailable');
    }
    final List<Collection> matches = values
        .where(
          (Collection item) =>
              !item.scheduledDate.isBefore(startDate) &&
              !item.scheduledDate.isAfter(endDate),
        )
        .toList();
    int due = 0;
    int paid = 0;
    int outstanding = 0;
    int completed = 0;
    int pending = 0;
    for (final Collection item in matches) {
      due += item.dueAmountMinor;
      paid += item.paidAmountMinor;
      outstanding += item.remainingAmountMinor;
      if (item.status == PaymentStatus.paid) {
        completed += 1;
      } else if (item.status != PaymentStatus.cancelled) {
        pending += 1;
      }
    }
    return CollectionTotals(
      dueAmountMinor: due,
      paidAmountMinor: paid,
      outstandingAmountMinor: outstanding,
      completedCount: completed,
      pendingCount: pending,
    );
  }

  @override
  Future<Collection> retrySync(String collectionId) async =>
      values.firstWhere((Collection item) => item.id == collectionId);

  @override
  Future<Collection> saveCollection(Collection collection) async => collection;

  @override
  Future<bool> hasCollectionsForCustomer(String customerId) async => false;

  @override
  Future<void> deleteLocalCollectionsForCustomer(String customerId) async {}

  bool _matches(Collection item, CollectionQuery query) {
    final DateTime? start = query.startDate;
    final DateTime? end = query.endDate;
    if (start != null && item.scheduledDate.isBefore(start)) {
      return false;
    }
    if (end != null && item.scheduledDate.isAfter(end)) {
      return false;
    }
    if (query.filter.statuses.isNotEmpty &&
        !query.filter.statuses.contains(item.status)) {
      return false;
    }
    if (query.filter.paymentMethods.isNotEmpty &&
        !query.filter.paymentMethods.contains(item.paymentMethod)) {
      return false;
    }
    final String term = query.searchTerm.trim().toLowerCase();
    if (term.isNotEmpty &&
        !item.collectionCode.toLowerCase().contains(term)) {
      return false;
    }
    return true;
  }
}

Customer buildCustomer({
  String id = 'customer-1',
  String name = 'Anbu Selvan',
  CustomerStatus status = CustomerStatus.active,
  int outstandingMinor = 100000,
  DateTime? loanEndDate,
  DateTime? createdAt,
  DateTime? updatedAt,
}) => Customer(
  id: id,
  customerCode: 'CUS-$id',
  fullName: name,
  mobileNumber: '9876543210',
  address: '12 Market Road',
  city: 'Chennai',
  state: 'Tamil Nadu',
  pinCode: '600001',
  status: status,
  notes: '',
  loan: LoanInformation(
    loanAmountMinor: 500000,
    interestType: InterestType.flat,
    interestRateBasisPoints: 1000,
    startDate: DateTime.utc(2026, 6),
    endDate: loanEndDate ?? DateTime.utc(2027, 6),
    collectionType: CollectionType.daily,
    collectionAmountMinor: 5000,
    outstandingAmountMinor: outstandingMinor,
    totalPaidMinor: 400000,
    balanceMinor: outstandingMinor,
  ),
  createdAt: createdAt ?? DateTime.utc(2026, 7, 20),
  updatedAt: updatedAt ?? createdAt ?? DateTime.utc(2026, 7, 20),
);

Collection buildCollection({
  String id = 'collection-1',
  String customerId = 'customer-1',
  String collectorId = 'collector-1',
  DateTime? scheduledDate,
  int dueMinor = 5000,
  int paidMinor = 0,
  PaymentStatus status = PaymentStatus.pending,
  PaymentMethod paymentMethod = PaymentMethod.cash,
  DateTime? paymentDate,
  DateTime? updatedAt,
}) => Collection(
  id: id,
  collectionCode: 'COL-$id',
  customerId: customerId,
  scheduledDate: scheduledDate ?? DateTime.utc(2026, 7, 24),
  dueAmountMinor: dueMinor,
  paidAmountMinor: paidMinor,
  remainingAmountMinor: dueMinor - paidMinor,
  status: status,
  paymentMethod: paymentMethod,
  collectorId: collectorId,
  notes: '',
  syncStatus: CollectionSyncStatus.pending,
  createdAt: DateTime.utc(2026, 7, 20),
  updatedAt: updatedAt ?? DateTime.utc(2026, 7, 20),
  paymentDate: paymentDate,
);

/// Canned [ReportRepository] for controller, page, and navigation tests.
base class StubReportRepository implements ReportRepository {
  StubReportRepository({this.error});

  final Object? error;
  int summaryCalls = 0;
  ReportDateRange? lastRange;

  @override
  Future<CustomerLedger?> getCustomerLedger(String customerId) async => null;

  @override
  Future<List<AmountBreakdown>> getCashSummary(ReportDateRange range) async =>
      const <AmountBreakdown>[];

  @override
  Future<CollectionPage> getCollectionEntries(
    ReportType type,
    ReportQuery query,
  ) async => const CollectionPage(items: <Collection>[], total: 0, page: 1, pageSize: 20);

  @override
  Future<List<TrendPoint>> getCollectionTrend(TrendQuery query) async =>
      const <TrendPoint>[];

  @override
  Future<List<CollectorPerformanceEntry>> getCollectorPerformance(
    ReportDateRange range,
  ) async => const <CollectorPerformanceEntry>[];

  @override
  Future<List<AmountBreakdown>> getOutstandingBreakdown() async =>
      const <AmountBreakdown>[];

  @override
  Future<OutstandingPage> getOutstandingReport(OutstandingQuery query) async =>
      const OutstandingPage(items: <OutstandingEntry>[], total: 0, page: 1, pageSize: 20);

  @override
  Future<List<AmountBreakdown>> getPaymentStatusBreakdown(
    ReportDateRange range,
  ) async => const <AmountBreakdown>[];

  @override
  Future<List<CustomerGrowthPoint>> getCustomerGrowth(TrendQuery query) async =>
      const <CustomerGrowthPoint>[];

  @override
  Future<ReportSummary> getSummary(ReportDateRange range) async {
    final Object? failure = error;
    if (failure != null) {
      throw failure;
    }
    summaryCalls += 1;
    lastRange = range;
    return ReportSummary.empty;
  }
}
