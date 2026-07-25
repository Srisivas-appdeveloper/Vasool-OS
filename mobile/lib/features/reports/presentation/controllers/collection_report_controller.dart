import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

/// Drives every collection-backed report: Daily/Weekly/Monthly Collection,
/// Missed Collections, and Payment History. The report type only decides
/// the default period and pinned filter; the underlying query mechanics are
/// identical, mirroring [CollectionListController] in the collection module.
final collectionReportControllerProvider =
    AsyncNotifierProvider.family<
      CollectionReportController,
      CollectionReportState,
      ReportType
    >((ReportType type) => CollectionReportController(type));

final class CollectionReportState extends Equatable {
  const CollectionReportState({
    required this.query,
    this.items = const <Collection>[],
    this.total = 0,
    this.summary = ReportSummary.empty,
    this.isLoadingMore = false,
  });

  final bool isLoadingMore;
  final List<Collection> items;
  final ReportQuery query;
  final ReportSummary summary;
  final int total;

  bool get hasMore => items.length < total;
  bool get hasSearch => query.filter.searchTerm.trim().isNotEmpty;

  CollectionReportState copyWith({
    ReportQuery? query,
    List<Collection>? items,
    int? total,
    ReportSummary? summary,
    bool? isLoadingMore,
  }) => CollectionReportState(
    query: query ?? this.query,
    items: items ?? this.items,
    total: total ?? this.total,
    summary: summary ?? this.summary,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => <Object?>[
    query,
    items,
    total,
    summary,
    isLoadingMore,
  ];
}

final class CollectionReportController
    extends AsyncNotifier<CollectionReportState> {
  CollectionReportController(this.type);

  final ReportType type;
  Timer? _searchDebounce;

  @override
  Future<CollectionReportState> build() async {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _load(_initialQuery(type));
  }

  Future<void> applyFilter(ReportFilter filter, {ReportSort? sort}) => _reload(
    (state.value?.query ?? _initialQuery(type)).copyWith(
      filter: filter,
      sort: sort,
      page: 1,
    ),
  );

  Future<void> clearSearch() => search('', immediate: true);

  Future<void> loadMore() async {
    final CollectionReportState? current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData<CollectionReportState>(
      current.copyWith(isLoadingMore: true),
    );
    try {
      final ReportQuery nextQuery = current.query.copyWith(
        page: current.query.page + 1,
      );
      final CollectionPage next = await ref
          .read(getCollectionReportEntriesProvider)
          .call(type, nextQuery);
      state = AsyncData<CollectionReportState>(
        current.copyWith(
          items: <Collection>[...current.items, ...next.items],
          query: nextQuery,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } on Object catch (error, stackTrace) {
      state = AsyncError<CollectionReportState>(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    final ReportQuery query = (state.value?.query ?? _initialQuery(type))
        .copyWith(page: 1);
    await _reload(query);
  }

  Future<void> search(String value, {bool immediate = false}) async {
    _searchDebounce?.cancel();
    Future<void> action() => _reload(
      (state.value?.query ?? _initialQuery(type)).copyWith(
        filter: (state.value?.query ?? _initialQuery(type)).filter.copyWith(
          searchTerm: value,
        ),
        page: 1,
      ),
    );
    if (immediate) {
      await action();
      return;
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
      () => unawaited(action()),
    );
  }

  Future<void> setPeriod(ReportPeriod period) => _reload(
    (state.value?.query ?? _initialQuery(type)).copyWith(
      range: ReportDateRange.fromPeriod(period, DateTime.now()),
      page: 1,
    ),
  );

  Future<void> setCustomRange({
    required DateTime startDate,
    required DateTime endDate,
  }) => _reload(
    (state.value?.query ?? _initialQuery(type)).copyWith(
      range: ReportDateRange.custom(startDate: startDate, endDate: endDate),
      page: 1,
    ),
  );

  ReportQuery _initialQuery(ReportType type) {
    final DateTime now = DateTime.now();
    return switch (type) {
      ReportType.dailyCollection => ReportQuery(
        range: ReportDateRange.today(now),
      ),
      ReportType.weeklyCollection => ReportQuery(
        range: ReportDateRange.thisWeek(now),
      ),
      ReportType.monthlyCollection => ReportQuery(
        range: ReportDateRange.thisMonth(now),
      ),
      ReportType.missedCollections => ReportQuery(
        range: ReportDateRange.thisMonth(now),
        filter: const ReportFilter(
          statuses: <PaymentStatus>{PaymentStatus.missed},
        ),
      ),
      ReportType.paymentHistory => ReportQuery(
        range: ReportDateRange.thisMonth(now),
      ),
      ReportType.customerLedger ||
      ReportType.outstanding ||
      ReportType.collectorPerformance ||
      ReportType.cashSummary => ReportQuery(range: ReportDateRange.today(now)),
    };
  }

  Future<CollectionReportState> _load(ReportQuery query) async {
    final CollectionPage page = await ref
        .read(getCollectionReportEntriesProvider)
        .call(type, query);
    final ReportSummary summary = await ref
        .read(getReportSummaryProvider)
        .call(query.range);
    return CollectionReportState(
      query: query,
      items: page.items,
      total: page.total,
      summary: summary,
    );
  }

  Future<void> _reload(ReportQuery query) async {
    state = const AsyncLoading<CollectionReportState>();
    state = await AsyncValue.guard<CollectionReportState>(() => _load(query));
  }
}
