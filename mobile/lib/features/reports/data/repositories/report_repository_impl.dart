import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/services/api/report_api_service.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/collection/domain/repositories/collection_repository.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/domain/repositories/customer_repository.dart';
import 'package:vasool_os/features/reports/data/datasources/report_local_data_source.dart';
import 'package:vasool_os/features/reports/data/models/report_summary_model.dart';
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
import 'package:vasool_os/features/reports/domain/repositories/report_repository.dart';

typedef Clock = DateTime Function();

final class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl({
    required CustomerRepository customers,
    required CollectionRepository collections,
    required ReportLocalDataSource local,
    required AppLogger logger,
    ReportApiService? apiService,
    ConnectivityService? connectivityService,
    AppConfig? appConfig,
    Clock? clock,
  }) : this._(
         customers,
         collections,
         local,
         logger,
         apiService,
         connectivityService,
         appConfig,
         clock ?? DateTime.now,
       );

  ReportRepositoryImpl._(
    this._customers,
    this._collections,
    this._local,
    this._logger,
    this._apiService,
    this._connectivityService,
    this._appConfig,
    this._clock,
  );

  static const int _pageSize = 200;
  static const int _maxPages = 100;

  static const List<(String, int?)> _outstandingBuckets = <(String, int?)>[
    ('Under ₹5,000', 500000),
    ('₹5,000 – ₹25,000', 2500000),
    ('₹25,000 – ₹1,00,000', 10000000),
    ('Above ₹1,00,000', null),
  ];

  final ReportApiService? _apiService;
  final AppConfig? _appConfig;
  final Clock _clock;
  final CollectionRepository _collections;
  final ConnectivityService? _connectivityService;
  final CustomerRepository _customers;
  final ReportLocalDataSource _local;
  final AppLogger _logger;

  @override
  Future<ReportSummary> getSummary(ReportDateRange range) async {
    final String key = _rangeKey(range);
    final ReportApiService? api = _apiService;
    if (await _isOnline() && api != null) {
      try {
        final Map<String, Object?> data = await api.getSummary(
          startDate: range.startDate.toIso8601String(),
          endDate: range.endDate.toIso8601String(),
        );
        if (data.isNotEmpty) {
          final ReportSummary remote = ReportSummaryModel.fromJson(data).toDomain();
          if (remote.totalCollections > 0 ||
              remote.outstandingAmountMinor > 0 ||
              remote.totalAmountCollectedMinor > 0) {
            await _local.writeSummary(key, ReportSummaryModel.fromDomain(remote));
            return remote;
          }
        }
      } catch (error) {
        _logger.warning('Report summary API failed, fallback to local', <String, Object?>{'error': error.toString()});
      }
    }

    try {
      final List<Collection> inRange = await _collectionsInRange(
        range.startDate,
        range.endDate,
      );
      final List<Customer> customers = await _allCustomers();

      int totalAmountCollected = 0;
      int missed = 0;
      int partial = 0;
      int completed = 0;
      int scheduled = 0;
      for (final Collection item in inRange) {
        totalAmountCollected += item.paidAmountMinor;
        if (item.status == PaymentStatus.missed) {
          missed += 1;
        } else if (item.status == PaymentStatus.partial) {
          partial += 1;
        }
        if (item.status == PaymentStatus.paid) {
          completed += 1;
        }
        if (item.status != PaymentStatus.cancelled) {
          scheduled += 1;
        }
      }

      int outstanding = 0;
      int active = 0;
      int inactive = 0;
      for (final Customer customer in customers) {
        outstanding += customer.loan.outstandingAmountMinor;
        if (customer.status == CustomerStatus.active) {
          active += 1;
        } else {
          inactive += 1;
        }
      }

      final ReportSummary summary = ReportSummary(
        totalCollections: inRange.length,
        totalAmountCollectedMinor: totalAmountCollected,
        outstandingAmountMinor: outstanding,
        missedCollectionsCount: missed,
        partialPaymentsCount: partial,
        collectionSuccessRatePercent: scheduled == 0
            ? 0
            : completed * 100 / scheduled,
        activeCustomerCount: active,
        inactiveCustomerCount: inactive,
      );
      await _local.writeSummary(key, ReportSummaryModel.fromDomain(summary));
      return summary;
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Report summary aggregation failed',
        error: error,
        stackTrace: stackTrace,
      );
      final ReportSummaryModel? cached = await _local.readSummary(key);
      if (cached != null) {
        return cached.toDomain();
      }
      throw ReportFailure(
        ReportFailureType.aggregation,
        technicalMessage: error.toString(),
      );
    }
  }

  @override
  Future<CollectionPage> getCollectionEntries(
    ReportType type,
    ReportQuery query,
  ) async {
    final List<Collection> matches = await _collectionsInRange(
      query.range.startDate,
      query.range.endDate,
      filter: query.filter,
      searchTerm: query.filter.searchTerm,
    );
    final List<Collection> scoped = type == ReportType.paymentHistory
        ? matches.where((Collection item) => item.paymentDate != null).toList()
        : matches;
    scoped.sort(_comparator(query.sort));

    final int start = (query.page - 1) * query.pageSize;
    final List<Collection> items = start >= scoped.length
        ? const <Collection>[]
        : scoped.sublist(start, (start + query.pageSize).clamp(0, scoped.length));
    return CollectionPage(
      items: items,
      total: scoped.length,
      page: query.page,
      pageSize: query.pageSize,
    );
  }

  @override
  Future<OutstandingPage> getOutstandingReport(OutstandingQuery query) async {
    final List<Customer> customers = await _allCustomers();
    final DateTime today = _today();
    final Map<String, DateTime> lastPaymentByCustomer =
        await _lastPaymentDateByCustomer();

    final String term = query.searchTerm.trim().toLowerCase();
    final List<OutstandingEntry> entries =
        customers
            .where((Customer customer) => customer.loan.outstandingAmountMinor > 0)
            .where(
              (Customer customer) =>
                  term.isEmpty ||
                  customer.fullName.toLowerCase().contains(term) ||
                  customer.customerCode.toLowerCase().contains(term),
            )
            .map(
              (Customer customer) => OutstandingEntry(
                customerId: customer.id,
                customerName: customer.fullName,
                customerCode: customer.customerCode,
                outstandingMinor: customer.loan.outstandingAmountMinor,
                isOverdue: customer.loan.endDate.isBefore(today),
                lastPaymentDate: lastPaymentByCustomer[customer.id],
              ),
            )
            .toList()
          ..sort(_outstandingComparator(query.sort));

    final int start = (query.page - 1) * query.pageSize;
    final List<OutstandingEntry> items = start >= entries.length
        ? const <OutstandingEntry>[]
        : entries.sublist(
            start,
            (start + query.pageSize).clamp(0, entries.length),
          );
    return OutstandingPage(
      items: items,
      total: entries.length,
      page: query.page,
      pageSize: query.pageSize,
    );
  }

  @override
  Future<CustomerLedger?> getCustomerLedger(String customerId) async {
    final Customer? customer = await _customers.getCustomer(customerId);
    if (customer == null) {
      return null;
    }
    final List<Collection> all = await _allCollectionsForCustomer(customerId);
    all.sort(
      (Collection a, Collection b) => b.scheduledDate.compareTo(a.scheduledDate),
    );
    return CustomerLedger(
      customer: customer,
      entries: <CustomerLedgerEntry>[
        for (final Collection item in all)
          CustomerLedgerEntry(
            collectionId: item.id,
            scheduledDate: item.scheduledDate,
            dueAmountMinor: item.dueAmountMinor,
            paidAmountMinor: item.paidAmountMinor,
            status: item.status,
            paymentMethod: item.paymentMethod,
            paymentDate: item.paymentDate,
            notes: item.notes,
          ),
      ],
    );
  }

  @override
  Future<List<CollectorPerformanceEntry>> getCollectorPerformance(
    ReportDateRange range,
  ) async {
    final List<Collection> inRange = await _collectionsInRange(
      range.startDate,
      range.endDate,
    );
    final Map<String, ({int collected, int due, int count, int completed})>
    byCollector = <String, ({int collected, int due, int count, int completed})>{};
    for (final Collection item in inRange) {
      final ({int collected, int due, int count, int completed}) current =
          byCollector[item.collectorId] ??
          (collected: 0, due: 0, count: 0, completed: 0);
      byCollector[item.collectorId] = (
        collected: current.collected + item.paidAmountMinor,
        due: current.due + item.dueAmountMinor,
        count: current.count + 1,
        completed: current.completed + (item.status == PaymentStatus.paid ? 1 : 0),
      );
    }
    return <CollectorPerformanceEntry>[
      for (final MapEntry<String, ({int collected, int due, int count, int completed})>
          entry in byCollector.entries)
        CollectorPerformanceEntry(
          collectorId: entry.key,
          collectorName: 'Collector ${entry.key.length > 6 ? entry.key.substring(0, 6) : entry.key}',
          collectionsCount: entry.value.count,
          collectedAmountMinor: entry.value.collected,
          targetAmountMinor: entry.value.due,
          successRatePercent: entry.value.count == 0
              ? 0
              : entry.value.completed * 100 / entry.value.count,
        ),
    ];
  }

  @override
  Future<List<AmountBreakdown>> getCashSummary(ReportDateRange range) async {
    final List<Collection> inRange = await _collectionsInRange(
      range.startDate,
      range.endDate,
    );
    final Map<PaymentMethod, ({int count, int amount})> byMethod =
        <PaymentMethod, ({int count, int amount})>{};
    for (final Collection item in inRange) {
      if (item.paidAmountMinor <= 0) {
        continue;
      }
      final ({int count, int amount}) current =
          byMethod[item.paymentMethod] ?? (count: 0, amount: 0);
      byMethod[item.paymentMethod] = (
        count: current.count + 1,
        amount: current.amount + item.paidAmountMinor,
      );
    }
    return <AmountBreakdown>[
      for (final PaymentMethod method in PaymentMethod.values)
        if (byMethod.containsKey(method))
          AmountBreakdown(
            label: _methodLabel(method),
            count: byMethod[method]!.count,
            amountMinor: byMethod[method]!.amount,
          ),
    ];
  }

  @override
  Future<List<TrendPoint>> getCollectionTrend(TrendQuery query) async {
    final List<Collection> inRange = await _collectionsInRange(
      query.startDate,
      query.endDate,
    );
    final Map<DateTime, ({int due, int collected})> totalsByBucket =
        <DateTime, ({int due, int collected})>{
          for (DateTime bucket = _bucketStart(query.startDate, query.bucket);
              !bucket.isAfter(query.endDate);
              bucket = _nextBucket(bucket, query.bucket))
            bucket: (due: 0, collected: 0),
        };
    for (final Collection item in inRange) {
      final DateTime bucket = _bucketStart(item.scheduledDate, query.bucket);
      final ({int due, int collected}) current =
          totalsByBucket[bucket] ?? (due: 0, collected: 0);
      totalsByBucket[bucket] = (
        due: current.due + item.dueAmountMinor,
        collected: current.collected + item.paidAmountMinor,
      );
    }
    final List<DateTime> buckets = totalsByBucket.keys.toList()..sort();
    return <TrendPoint>[
      for (final DateTime bucket in buckets)
        TrendPoint(
          bucketStart: bucket,
          dueAmountMinor: totalsByBucket[bucket]!.due,
          collectedAmountMinor: totalsByBucket[bucket]!.collected,
        ),
    ];
  }

  @override
  Future<List<AmountBreakdown>> getOutstandingBreakdown() async {
    final List<Customer> customers = await _allCustomers();
    final List<int> counts = List<int>.filled(_outstandingBuckets.length, 0);
    final List<int> amounts = List<int>.filled(_outstandingBuckets.length, 0);
    for (final Customer customer in customers) {
      final int outstanding = customer.loan.outstandingAmountMinor;
      if (outstanding <= 0) {
        continue;
      }
      for (int index = 0; index < _outstandingBuckets.length; index++) {
        final int? upperBound = _outstandingBuckets[index].$2;
        if (upperBound == null || outstanding < upperBound) {
          counts[index] += 1;
          amounts[index] += outstanding;
          break;
        }
      }
    }
    return <AmountBreakdown>[
      for (int index = 0; index < _outstandingBuckets.length; index++)
        AmountBreakdown(
          label: _outstandingBuckets[index].$1,
          count: counts[index],
          amountMinor: amounts[index],
        ),
    ];
  }

  @override
  Future<List<AmountBreakdown>> getPaymentStatusBreakdown(
    ReportDateRange range,
  ) async {
    final List<Collection> inRange = await _collectionsInRange(
      range.startDate,
      range.endDate,
    );
    final Map<PaymentStatus, ({int count, int amount})> byStatus =
        <PaymentStatus, ({int count, int amount})>{};
    for (final Collection item in inRange) {
      final ({int count, int amount}) current =
          byStatus[item.status] ?? (count: 0, amount: 0);
      byStatus[item.status] = (
        count: current.count + 1,
        amount: current.amount + item.dueAmountMinor,
      );
    }
    return <AmountBreakdown>[
      for (final PaymentStatus status in PaymentStatus.values)
        if (byStatus.containsKey(status))
          AmountBreakdown(
            label: _statusLabel(status),
            count: byStatus[status]!.count,
            amountMinor: byStatus[status]!.amount,
          ),
    ];
  }

  @override
  Future<List<CustomerGrowthPoint>> getCustomerGrowth(TrendQuery query) async {
    final List<Customer> customers = await _allCustomers();
    final Map<DateTime, int> newByBucket = <DateTime, int>{
      for (DateTime bucket = _bucketStart(query.startDate, query.bucket);
          !bucket.isAfter(query.endDate);
          bucket = _nextBucket(bucket, query.bucket))
        bucket: 0,
    };
    int totalBefore = 0;
    for (final Customer customer in customers) {
      final DateTime created = DateTime.utc(
        customer.createdAt.year,
        customer.createdAt.month,
        customer.createdAt.day,
      );
      if (created.isBefore(query.startDate)) {
        totalBefore += 1;
        continue;
      }
      final DateTime bucket = _bucketStart(customer.createdAt, query.bucket);
      if (newByBucket.containsKey(bucket)) {
        newByBucket[bucket] = newByBucket[bucket]! + 1;
      }
    }
    final List<DateTime> buckets = newByBucket.keys.toList()..sort();
    int running = totalBefore;
    return <CustomerGrowthPoint>[
      for (final DateTime bucket in buckets)
        CustomerGrowthPoint(
          bucketStart: bucket,
          newCustomerCount: newByBucket[bucket]!,
          totalCustomerCount: running += newByBucket[bucket]!,
        ),
    ];
  }

  Future<bool> _isOnline() async {
    if (_appConfig?.shouldSyncWithBackend != true) {
      return false;
    }
    final ConnectivityService? conn = _connectivityService;
    if (conn == null) {
      return false;
    }
    final NetworkStatus status = await conn.currentStatus();
    return status == NetworkStatus.online;
  }

  int Function(Collection, Collection) _comparator(ReportSort sort) =>
      switch (sort) {
        ReportSort.dateDescending => (Collection a, Collection b) =>
            b.scheduledDate.compareTo(a.scheduledDate),
        ReportSort.dateAscending => (Collection a, Collection b) =>
            a.scheduledDate.compareTo(b.scheduledDate),
        ReportSort.amountHighest => (Collection a, Collection b) =>
            b.dueAmountMinor.compareTo(a.dueAmountMinor),
        ReportSort.amountLowest => (Collection a, Collection b) =>
            a.dueAmountMinor.compareTo(b.dueAmountMinor),
      };

  int Function(OutstandingEntry, OutstandingEntry) _outstandingComparator(
    OutstandingSort sort,
  ) => switch (sort) {
    OutstandingSort.balanceHighest => (OutstandingEntry a, OutstandingEntry b) =>
        b.outstandingMinor.compareTo(a.outstandingMinor),
    OutstandingSort.balanceLowest => (OutstandingEntry a, OutstandingEntry b) =>
        a.outstandingMinor.compareTo(b.outstandingMinor),
    OutstandingSort.nameAscending => (OutstandingEntry a, OutstandingEntry b) =>
        a.customerName.compareTo(b.customerName),
  };

  Future<List<Collection>> _allCollectionsForCustomer(String customerId) async {
    final List<Collection> results = <Collection>[];
    for (int page = 1; page <= _maxPages; page++) {
      final CollectionPage batch = await _collections.getCollections(
        CollectionQuery(page: page, pageSize: _pageSize),
      );
      results.addAll(
        batch.items.where((Collection item) => item.customerId == customerId),
      );
      if (!batch.hasMore) {
        break;
      }
    }
    return results;
  }

  Future<List<Customer>> _allCustomers() async {
    final List<Customer> results = <Customer>[];
    for (int page = 1; page <= _maxPages; page++) {
      final CustomerPage batch = await _customers.getCustomers(
        CustomerQuery(page: page, pageSize: _pageSize),
      );
      results.addAll(batch.items);
      if (!batch.hasMore) {
        break;
      }
    }
    return results;
  }

  DateTime _bucketStart(DateTime value, TrendBucket bucket) {
    final DateTime day = DateTime.utc(value.year, value.month, value.day);
    return switch (bucket) {
      TrendBucket.daily => day,
      TrendBucket.weekly => day.subtract(Duration(days: day.weekday - 1)),
      TrendBucket.monthly => DateTime.utc(day.year, day.month),
    };
  }

  Future<List<Collection>> _collectionsInRange(
    DateTime startDate,
    DateTime endDate, {
    ReportFilter filter = const ReportFilter(),
    String searchTerm = '',
  }) async {
    final List<Collection> results = <Collection>[];
    for (int page = 1; page <= _maxPages; page++) {
      final CollectionPage batch = await _collections.getCollections(
        CollectionQuery(
          searchTerm: searchTerm,
          startDate: startDate,
          endDate: endDate,
          filter: CollectionFilter(
            statuses: filter.statuses,
            paymentMethods: filter.paymentMethods,
          ),
          page: page,
          pageSize: _pageSize,
        ),
      );
      results.addAll(batch.items);
      if (!batch.hasMore) {
        break;
      }
    }
    if (filter.customerId == null && filter.collectorId == null) {
      return results;
    }
    return results
        .where(
          (Collection item) =>
              (filter.customerId == null ||
                  item.customerId == filter.customerId) &&
              (filter.collectorId == null ||
                  item.collectorId == filter.collectorId),
        )
        .toList();
  }

  Future<Map<String, DateTime>> _lastPaymentDateByCustomer() async {
    final Map<String, DateTime> result = <String, DateTime>{};
    for (int page = 1; page <= _maxPages; page++) {
      final CollectionPage batch = await _collections.getCollections(
        CollectionQuery(page: page, pageSize: _pageSize),
      );
      for (final Collection item in batch.items) {
        final DateTime? paymentDate = item.paymentDate;
        if (paymentDate == null) {
          continue;
        }
        final DateTime? existing = result[item.customerId];
        if (existing == null || paymentDate.isAfter(existing)) {
          result[item.customerId] = paymentDate;
        }
      }
      if (!batch.hasMore) {
        break;
      }
    }
    return result;
  }

  String _methodLabel(PaymentMethod method) => switch (method) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.upi => 'UPI',
    PaymentMethod.bankTransfer => 'Bank transfer',
    PaymentMethod.card => 'Card',
    PaymentMethod.other => 'Other',
  };

  DateTime _nextBucket(DateTime bucket, TrendBucket kind) => switch (kind) {
    TrendBucket.daily => bucket.add(const Duration(days: 1)),
    TrendBucket.weekly => bucket.add(const Duration(days: 7)),
    TrendBucket.monthly => DateTime.utc(bucket.year, bucket.month + 1),
  };

  String _rangeKey(ReportDateRange range) =>
      '${range.period.name}-${range.startDate.toIso8601String()}'
      '-${range.endDate.toIso8601String()}';

  String _statusLabel(PaymentStatus status) => switch (status) {
    PaymentStatus.pending => 'Pending',
    PaymentStatus.paid => 'Paid',
    PaymentStatus.partial => 'Partial',
    PaymentStatus.missed => 'Missed',
    PaymentStatus.cancelled => 'Cancelled',
  };

  DateTime _today() {
    final DateTime now = _clock();
    return DateTime.utc(now.year, now.month, now.day);
  }
}
