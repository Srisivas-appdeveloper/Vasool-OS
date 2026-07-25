import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/reports/domain/entities/collection_trend_point.dart';
import 'package:vasool_os/features/reports/domain/entities/report_failure.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/controllers/collection_report_controller.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_chart_providers.dart';
import 'package:vasool_os/features/reports/presentation/widgets/chart_section.dart';
import 'package:vasool_os/features/reports/presentation/widgets/date_range_picker.dart';
import 'package:vasool_os/features/reports/presentation/widgets/empty_report_state.dart';
import 'package:vasool_os/features/reports/presentation/widgets/export_button.dart';
import 'package:vasool_os/features/reports/presentation/widgets/filter_bottom_sheet.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_skeleton.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_trend_chart.dart';
import 'package:vasool_os/features/reports/presentation/widgets/summary_tile.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionReportPage extends ConsumerStatefulWidget {
  const CollectionReportPage({required this.type, super.key});

  final ReportType type;

  @override
  ConsumerState<CollectionReportPage> createState() =>
      _CollectionReportPageState();
}

class _CollectionReportPageState extends ConsumerState<CollectionReportPage> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final provider = collectionReportControllerProvider(widget.type);
    final AsyncValue<CollectionReportState> value = ref.watch(provider);
    return Scaffold(
      appBar: VasoolAppBar(
        title: widget.type.localizedLabel(strings),
        actions: <Widget>[
          IconButton(
            tooltip: strings.filterCustomers,
            onPressed: () => _showFilters(provider),
            icon: Badge(
              isLabelVisible: value.value?.query.filter.isActive ?? false,
              child: const Icon(Icons.filter_list),
            ),
          ),
          const ExportButton(),
        ],
      ),
      body: value.when(
        loading: () => const ReportSkeleton(),
        error: (Object error, StackTrace stack) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(provider),
            child: Text('${_message(error)}\n${strings.retry}'),
          ),
        ),
        data: (CollectionReportState state) => _body(provider, state, strings),
      ),
    );
  }

  Widget _body(
    AsyncNotifierProvider<CollectionReportController, CollectionReportState>
    provider,
    CollectionReportState state,
    AppLocalizations strings,
  ) {
    final currency = ref.watch(currencyFormatterProvider);
    final dates = ref.watch(dateFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    return RefreshIndicator(
      onRefresh: ref.read(provider.notifier).refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          96,
        ),
        children: <Widget>[
          ReportDateRangePicker(
            range: state.query.range,
            onPeriodSelected: ref.read(provider.notifier).setPeriod,
            onCustomRangeSelected: (DateTimeRange picked) => ref
                .read(provider.notifier)
                .setCustomRange(startDate: picked.start, endDate: picked.end),
          ),
          const SizedBox(height: AppSpacing.md),
          _summary(state.summary, money, strings),
          if (_showsTrend) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            _TrendCard(range: state.query.range, money: money),
          ],
          const SizedBox(height: AppSpacing.md),
          AppSearchBar(
            controller: _search,
            hintText: strings.searchCustomerOrCollectionId,
            onChanged: ref.read(provider.notifier).search,
            onClear: _search.text.isEmpty
                ? null
                : () {
                    _search.clear();
                    unawaited(ref.read(provider.notifier).clearSearch());
                    setState(() {});
                  },
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.items.isEmpty)
            state.hasSearch || state.query.filter.isActive
                ? EmptyReportSearchState(
                    onClear: () {
                      _search.clear();
                      unawaited(ref.read(provider.notifier).clearSearch());
                    },
                  )
                : const EmptyReportState()
          else
            for (final Collection item in state.items) ...<Widget>[
              _CollectionRow(
                collection: item,
                money: money,
                dateLabel: dates.date(item.scheduledDate, locale),
                strings: strings,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          if (state.hasMore)
            Center(
              child: TextButton(
                onPressed: state.isLoadingMore
                    ? null
                    : ref.read(provider.notifier).loadMore,
                child: Text(state.isLoadingMore ? strings.loadingCustomers : strings.loadMore),
              ),
            ),
        ],
      ),
    );
  }

  bool get _showsTrend =>
      widget.type == ReportType.dailyCollection ||
      widget.type == ReportType.weeklyCollection ||
      widget.type == ReportType.monthlyCollection;

  Widget _summary(ReportSummary summary, String Function(int) money, AppLocalizations strings) {
    final bool wide = MediaQuery.sizeOf(context).width >= 600;
    return GridView.count(
      crossAxisCount: wide ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: wide ? 1.4 : 1.1,
      children: <Widget>[
        SummaryTile(
          label: strings.collections,
          value: '${summary.totalCollections}',
          icon: Icons.receipt_long_outlined,
        ),
        SummaryTile(
          label: strings.totalCollected,
          value: money(summary.totalAmountCollectedMinor),
          icon: Icons.payments_outlined,
        ),
        SummaryTile(
          label: strings.missedCollections,
          value: '${summary.missedCollectionsCount}',
          icon: Icons.event_busy_outlined,
        ),
        SummaryTile(
          label: strings.successRate,
          value: '${summary.collectionSuccessRatePercent.toStringAsFixed(0)}%',
          icon: Icons.trending_up,
        ),
      ],
    );
  }

  Future<void> _showFilters(
    AsyncNotifierProvider<CollectionReportController, CollectionReportState>
    provider,
  ) async {
    final CollectionReportState? current = ref.read(provider).value;
    if (current == null) {
      return;
    }
    final String myCollectorId =
        ref.read(authenticationControllerProvider).value?.user.id ?? '';
    final (ReportFilter, ReportSort)? result =
        await showAppBottomSheet<(ReportFilter, ReportSort)>(
          context: context,
          child: ReportFilterSheet(
            initialFilter: current.query.filter,
            initialSort: current.query.sort,
            myCollectorId: myCollectorId,
          ),
        );
    if (result != null) {
      await ref
          .read(provider.notifier)
          .applyFilter(result.$1, sort: result.$2);
    }
  }

  String _message(Object error) => error is ReportFailure
      ? error.userMessage
      : error.toString().replaceFirst(RegExp(r'^[^:]+: '), '');
}

class _TrendCard extends ConsumerWidget {
  const _TrendCard({required this.range, required this.money});

  final String Function(int minor) money;
  final ReportDateRange range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final TrendQuery query = TrendQuery(
      startDate: range.startDate,
      endDate: range.endDate,
      bucket: range.dayCount > 45
          ? TrendBucket.monthly
          : range.dayCount > 10
          ? TrendBucket.weekly
          : TrendBucket.daily,
    );
    final AsyncValue<List<TrendPoint>> trend = ref.watch(
      collectionTrendProvider(query),
    );
    return ChartSection(
      title: strings.todaySummary,
      subtitle: strings.todayCollections,
      child: trend.when(
        loading: () => const AppLoadingIndicator(),
        error: (Object error, StackTrace stack) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(collectionTrendProvider(query)),
            child: Text(strings.retry),
          ),
        ),
        data: (List<TrendPoint> points) => ReportTrendChart(
          points: points,
          bucketLabel: (DateTime bucket) =>
              MaterialLocalizations.of(context).formatShortMonthDay(bucket),
        ),
      ),
    );
  }
}

class _CollectionRow extends ConsumerWidget {
  const _CollectionRow({
    required this.collection,
    required this.money,
    required this.dateLabel,
    required this.strings,
  });

  final Collection collection;
  final String dateLabel;
  final String Function(int minor) money;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerDetailsProvider(collection.customerId));
    return AppCollectionCard(
      title: customer.value?.fullName ?? strings.customers,
      amount: money(collection.dueAmountMinor),
      status: _statusLabel(collection.status, strings),
      subtitle: '$dateLabel · ${collection.collectionCode}',
      onTap: () => context.push(AppRoutes.collectionDetails(collection.id)),
    );
  }

  String _statusLabel(PaymentStatus status, AppLocalizations strings) => switch (status) {
    PaymentStatus.paid => strings.paid,
    PaymentStatus.partial => strings.partial,
    PaymentStatus.missed => strings.missedCollections,
    PaymentStatus.cancelled => strings.cancel,
    PaymentStatus.pending => strings.pending,
  };
}
