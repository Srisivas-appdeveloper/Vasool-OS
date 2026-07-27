import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/reports/data/datasources/report_local_data_source.dart';
import 'package:vasool_os/features/reports/data/repositories/report_repository_impl.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/collector_performance_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_failure.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';

import 'report_test_fakes.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 7, 24, 12);
  final ReportDateRange today = ReportDateRange.today(now);

  late FakeCustomerRepository customers;
  late FakeCollectionRepository collections;
  late ReportRepositoryImpl repository;

  ReportRepositoryImpl build() => ReportRepositoryImpl(
    customers: customers,
    collections: collections,
    local: InMemoryReportLocalDataSource(),
    logger: RecordingLogger(),
    clock: () => now,
  );

  setUp(() {
    customers = FakeCustomerRepository(<Customer>[
      buildCustomer(id: 'c1', outstandingMinor: 300000),
      buildCustomer(
        id: 'c2',
        name: 'Bala Murugan',
        status: CustomerStatus.inactive,
        outstandingMinor: 800000,
        loanEndDate: DateTime.utc(2026, 6),
      ),
      buildCustomer(
        id: 'c3',
        name: 'Chitra Devi',
        outstandingMinor: 0,
      ),
    ]);
    collections = FakeCollectionRepository(<Collection>[
      buildCollection(
        id: 'k1',
        customerId: 'c1',
        scheduledDate: DateTime.utc(2026, 7, 24),
        paidMinor: 5000,
        status: PaymentStatus.paid,
        paymentDate: DateTime.utc(2026, 7, 24, 10),
      ),
      buildCollection(
        id: 'k2',
        customerId: 'c2',
        collectorId: 'collector-2',
        scheduledDate: DateTime.utc(2026, 7, 24),
        dueMinor: 7000,
      ),
      buildCollection(
        id: 'k3',
        customerId: 'c2',
        scheduledDate: DateTime.utc(2026, 7, 22),
        dueMinor: 7000,
        status: PaymentStatus.missed,
      ),
      buildCollection(
        id: 'k4',
        customerId: 'c1',
        scheduledDate: DateTime.utc(2026, 7, 20),
        paidMinor: 5000,
        status: PaymentStatus.paid,
        paymentMethod: PaymentMethod.upi,
        paymentDate: DateTime.utc(2026, 7, 20, 9),
      ),
    ]);
    repository = build();
  });

  group('getSummary', () {
    test('aggregates totals, missed/partial counts, and success rate', () async {
      final ReportSummary summary = await repository.getSummary(
        ReportDateRange.thisMonth(now),
      );

      expect(summary.totalCollections, 4);
      expect(summary.totalAmountCollectedMinor, 10000);
      expect(summary.missedCollectionsCount, 1);
      expect(summary.outstandingAmountMinor, 1100000);
      expect(summary.activeCustomerCount, 2);
      expect(summary.inactiveCustomerCount, 1);
      // 2 paid out of 4 non-cancelled scheduled in the month.
      expect(summary.collectionSuccessRatePercent, 50);
    });

    test('falls back to the cached snapshot when aggregation fails', () async {
      final ReportSummary first = await repository.getSummary(today);

      collections.failCollections = true;
      final ReportSummary cached = await repository.getSummary(today);

      expect(cached, first);
    });

    test('throws a ReportFailure when there is no cache', () async {
      collections.failCollections = true;

      expect(
        () => repository.getSummary(today),
        throwsA(isA<ReportFailure>()),
      );
    });
  });

  group('getCollectionEntries', () {
    test('scopes daily collection to the given range and sorts', () async {
      final CollectionPage page = await repository.getCollectionEntries(
        ReportType.dailyCollection,
        ReportQuery(range: today),
      );

      expect(page.items, hasLength(2));
      expect(page.items.map((Collection c) => c.id), containsAll(<String>['k1', 'k2']));
    });

    test('payment history only includes collections with a payment date', () async {
      final CollectionPage page = await repository.getCollectionEntries(
        ReportType.paymentHistory,
        ReportQuery(range: ReportDateRange.thisMonth(now)),
      );

      expect(page.items, hasLength(2));
      expect(page.items.every((Collection c) => c.paymentDate != null), isTrue);
    });

    test('filters by customerId and collectorId', () async {
      final CollectionPage byCustomer = await repository.getCollectionEntries(
        ReportType.monthlyCollection,
        ReportQuery(
          range: ReportDateRange.thisMonth(now),
          filter: const ReportFilter(customerId: 'c1'),
        ),
      );
      final CollectionPage byCollector = await repository.getCollectionEntries(
        ReportType.monthlyCollection,
        ReportQuery(
          range: ReportDateRange.thisMonth(now),
          filter: const ReportFilter(collectorId: 'collector-2'),
        ),
      );

      expect(byCustomer.items.every((Collection c) => c.customerId == 'c1'), isTrue);
      expect(byCustomer.items, hasLength(2));
      expect(byCollector.items, hasLength(1));
      expect(byCollector.items.single.id, 'k2');
    });

    test('sorts by amount and paginates', () async {
      final CollectionPage page = await repository.getCollectionEntries(
        ReportType.monthlyCollection,
        ReportQuery(
          range: ReportDateRange.thisMonth(now),
          sort: ReportSort.amountHighest,
          pageSize: 2,
        ),
      );

      expect(page.items, hasLength(2));
      expect(page.total, 4);
      expect(page.items.first.dueAmountMinor, greaterThanOrEqualTo(page.items.last.dueAmountMinor));
      expect(page.hasMore, isTrue);
    });
  });

  group('getOutstandingReport', () {
    test('excludes fully settled customers and flags overdue loans', () async {
      final OutstandingPage page = await repository.getOutstandingReport(
        const OutstandingQuery(),
      );

      expect(page.items, hasLength(2));
      expect(page.items.any((OutstandingEntry e) => e.customerId == 'c3'), isFalse);
      final OutstandingEntry c1 = page.items.firstWhere(
        (OutstandingEntry e) => e.customerId == 'c1',
      );
      final OutstandingEntry c2 = page.items.firstWhere(
        (OutstandingEntry e) => e.customerId == 'c2',
      );
      expect(c1.isOverdue, isFalse);
      expect(c1.lastPaymentDate, DateTime.utc(2026, 7, 24, 10));
      expect(c2.isOverdue, isTrue);
    });

    test('search narrows by name or code', () async {
      final OutstandingPage page = await repository.getOutstandingReport(
        const OutstandingQuery(searchTerm: 'bala'),
      );

      expect(page.items, hasLength(1));
      expect(page.items.single.customerName, 'Bala Murugan');
    });

    test('sorts by balance', () async {
      final OutstandingPage highest = await repository.getOutstandingReport(
        const OutstandingQuery(),
      );
      final OutstandingPage lowest = await repository.getOutstandingReport(
        const OutstandingQuery(sort: OutstandingSort.balanceLowest),
      );

      expect(highest.items.first.customerId, 'c2');
      expect(lowest.items.first.customerId, 'c1');
    });
  });

  test('getCustomerLedger returns the customer and their full history', () async {
    final CustomerLedger? ledger = await repository.getCustomerLedger('c1');

    expect(ledger, isNotNull);
    expect(ledger!.customer.fullName, 'Anbu Selvan');
    expect(ledger.entries, hasLength(2));
    expect(ledger.entries.first.scheduledDate, DateTime.utc(2026, 7, 24));
  });

  test('getCustomerLedger returns null for an unknown customer', () async {
    expect(await repository.getCustomerLedger('missing'), isNull);
  });

  test('getCollectorPerformance groups by collector within the range', () async {
    final List<CollectorPerformanceEntry> entries = await repository
        .getCollectorPerformance(ReportDateRange.thisMonth(now));

    final Map<String, CollectorPerformanceEntry> byId = <String, CollectorPerformanceEntry>{
      for (final CollectorPerformanceEntry e in entries) e.collectorId: e,
    };
    expect(byId['collector-1']!.collectionsCount, 3);
    expect(byId['collector-2']!.collectionsCount, 1);
  });

  test('getCashSummary groups collected amounts by payment method', () async {
    final List<AmountBreakdown> slices = await repository.getCashSummary(
      ReportDateRange.thisMonth(now),
    );

    final Map<String, AmountBreakdown> byLabel = <String, AmountBreakdown>{
      for (final AmountBreakdown s in slices) s.label: s,
    };
    expect(byLabel['Cash']!.amountMinor, 5000);
    expect(byLabel['UPI']!.amountMinor, 5000);
  });

  test('getCollectionTrend fills every daily bucket across the window', () async {
    final List<TrendPoint> points = await repository.getCollectionTrend(
      TrendQuery(
        startDate: DateTime.utc(2026, 7, 18),
        endDate: DateTime.utc(2026, 7, 24),
        bucket: TrendBucket.daily,
      ),
    );

    expect(points, hasLength(7));
    expect(points.first.dueAmountMinor, 0);
    expect(points.last.collectedAmountMinor, 5000);
  });

  test('getOutstandingBreakdown buckets customers by balance', () async {
    final List<AmountBreakdown> slices = await repository
        .getOutstandingBreakdown();

    expect(
      slices.fold(0, (int sum, AmountBreakdown s) => sum + s.count),
      2,
    );
  });

  test('getPaymentStatusBreakdown counts collections in range by status', () async {
    final List<AmountBreakdown> slices = await repository
        .getPaymentStatusBreakdown(ReportDateRange.thisMonth(now));

    final Map<String, int> counts = <String, int>{
      for (final AmountBreakdown s in slices) s.label: s.count,
    };
    expect(counts, <String, int>{'Pending': 1, 'Paid': 2, 'Missed': 1});
  });

  test('getCustomerGrowth tracks new and cumulative customers', () async {
    final List<CustomerGrowthPoint> points = await repository.getCustomerGrowth(
      TrendQuery(
        startDate: DateTime.utc(2026, 7, 18),
        endDate: DateTime.utc(2026, 7, 24),
        bucket: TrendBucket.daily,
      ),
    );

    final int totalNew = points.fold(
      0,
      (int sum, CustomerGrowthPoint p) => sum + p.newCustomerCount,
    );
    // All three fixture customers default to createdAt 2026-07-20, which
    // falls inside this window, so they all count as new here.
    expect(totalNew, 3);
    expect(points.last.totalCustomerCount, 3);
  });

  group('getSummary online gating', () {
    ReportRepositoryImpl buildWith({
      required AppConfig appConfig,
      required NetworkStatus network,
      required FakeReportApiService api,
    }) => ReportRepositoryImpl(
      customers: customers,
      collections: collections,
      local: InMemoryReportLocalDataSource(),
      logger: RecordingLogger(),
      clock: () => now,
      apiService: api,
      connectivityService: FakeConnectivityService(network),
      appConfig: appConfig,
    );

    final AppConfig configuredBackend = AppConfig(
      environment: AppEnvironment.development,
      apiBaseUrl: Uri.parse('https://api.vasool.example.com'),
      enableCertificatePinning: false,
      enableBackendSync: true,
    );
    final AppConfig placeholderBackend = AppConfig(
      environment: AppEnvironment.development,
      apiBaseUrl: Uri.parse('https://api.invalid'),
      enableCertificatePinning: false,
    );
    final AppConfig syncDisabled = AppConfig(
      environment: AppEnvironment.development,
      apiBaseUrl: Uri.parse('https://api.vasool.example.com'),
      enableCertificatePinning: false,
    );

    test(
      'never calls the API when the backend is unconfigured, even if the device is online',
      () async {
        final FakeReportApiService api = FakeReportApiService();
        final ReportRepositoryImpl repo = buildWith(
          appConfig: placeholderBackend,
          network: NetworkStatus.online,
          api: api,
        );

        await repo.getSummary(today);

        expect(api.getSummaryCalls, 0);
      },
    );

    test(
      'never calls the API when enableBackendSync is off, even if a real URL '
      'is configured and the device is online',
      () async {
        final FakeReportApiService api = FakeReportApiService();
        final ReportRepositoryImpl repo = buildWith(
          appConfig: syncDisabled,
          network: NetworkStatus.online,
          api: api,
        );

        await repo.getSummary(today);

        expect(api.getSummaryCalls, 0);
      },
    );

    test(
      'never calls the API when the device is offline, even if a backend is configured',
      () async {
        final FakeReportApiService api = FakeReportApiService();
        final ReportRepositoryImpl repo = buildWith(
          appConfig: configuredBackend,
          network: NetworkStatus.offline,
          api: api,
        );

        await repo.getSummary(today);

        expect(api.getSummaryCalls, 0);
      },
    );

    test(
      'calls the API and uses its data when online and configured',
      () async {
        final FakeReportApiService api = FakeReportApiService(
          summaryResponse: <String, Object?>{
            'totalCollections': 99,
            'totalAmountCollectedMinor': 12345,
            'outstandingAmountMinor': 6789,
            'missedCollectionsCount': 1,
            'partialPaymentsCount': 2,
            'collectionSuccessRatePercent': 88.5,
            'activeCustomerCount': 10,
            'inactiveCustomerCount': 3,
          },
        );
        final ReportRepositoryImpl repo = buildWith(
          appConfig: configuredBackend,
          network: NetworkStatus.online,
          api: api,
        );

        final ReportSummary summary = await repo.getSummary(today);

        expect(api.getSummaryCalls, 1);
        expect(summary.totalCollections, 99);
        expect(summary.totalAmountCollectedMinor, 12345);
      },
    );
  });
}
