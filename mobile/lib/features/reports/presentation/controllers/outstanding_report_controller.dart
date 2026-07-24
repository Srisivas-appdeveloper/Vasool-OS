import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

final AsyncNotifierProvider<OutstandingReportController, OutstandingReportState>
outstandingReportControllerProvider =
    AsyncNotifierProvider<
      OutstandingReportController,
      OutstandingReportState
    >(OutstandingReportController.new);

final class OutstandingReportState extends Equatable {
  const OutstandingReportState({
    this.query = const OutstandingQuery(),
    this.items = const <OutstandingEntry>[],
    this.total = 0,
    this.isLoadingMore = false,
  });

  final bool isLoadingMore;
  final List<OutstandingEntry> items;
  final OutstandingQuery query;
  final int total;

  bool get hasMore => items.length < total;
  bool get hasSearch => query.searchTerm.trim().isNotEmpty;

  OutstandingReportState copyWith({
    OutstandingQuery? query,
    List<OutstandingEntry>? items,
    int? total,
    bool? isLoadingMore,
  }) => OutstandingReportState(
    query: query ?? this.query,
    items: items ?? this.items,
    total: total ?? this.total,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => <Object?>[query, items, total, isLoadingMore];
}

final class OutstandingReportController
    extends AsyncNotifier<OutstandingReportState> {
  Timer? _searchDebounce;

  @override
  Future<OutstandingReportState> build() async {
    ref.onDispose(() => _searchDebounce?.cancel());
    return _load(const OutstandingQuery());
  }

  Future<void> applySort(OutstandingSort sort) => _reload(
    (state.value?.query ?? const OutstandingQuery()).copyWith(
      sort: sort,
      page: 1,
    ),
  );

  Future<void> clearSearch() => search('', immediate: true);

  Future<void> loadMore() async {
    final OutstandingReportState? current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }
    state = AsyncData<OutstandingReportState>(
      current.copyWith(isLoadingMore: true),
    );
    try {
      final OutstandingQuery nextQuery = current.query.copyWith(
        page: current.query.page + 1,
      );
      final OutstandingPage next = await ref
          .read(getOutstandingReportProvider)
          .call(nextQuery);
      state = AsyncData<OutstandingReportState>(
        current.copyWith(
          items: <OutstandingEntry>[...current.items, ...next.items],
          query: nextQuery,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } on Object catch (error, stackTrace) {
      state = AsyncError<OutstandingReportState>(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    final OutstandingQuery query = (state.value?.query ?? const OutstandingQuery())
        .copyWith(page: 1);
    await _reload(query);
  }

  Future<void> search(String value, {bool immediate = false}) async {
    _searchDebounce?.cancel();
    Future<void> action() => _reload(
      (state.value?.query ?? const OutstandingQuery()).copyWith(
        searchTerm: value,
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

  Future<OutstandingReportState> _load(OutstandingQuery query) async {
    final OutstandingPage page = await ref
        .read(getOutstandingReportProvider)
        .call(query);
    return OutstandingReportState(
      query: query,
      items: page.items,
      total: page.total,
    );
  }

  Future<void> _reload(OutstandingQuery query) async {
    state = const AsyncLoading<OutstandingReportState>();
    state = await AsyncValue.guard<OutstandingReportState>(() => _load(query));
  }
}
