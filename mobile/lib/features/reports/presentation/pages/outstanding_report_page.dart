import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/outstanding_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_failure.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/presentation/controllers/customer_ledger_providers.dart';
import 'package:vasool_os/features/reports/presentation/controllers/outstanding_report_controller.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_chart_providers.dart';
import 'package:vasool_os/features/reports/presentation/widgets/chart_section.dart';
import 'package:vasool_os/features/reports/presentation/widgets/empty_report_state.dart';
import 'package:vasool_os/features/reports/presentation/widgets/export_button.dart';
import 'package:vasool_os/features/reports/presentation/widgets/outstanding_card.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_distribution_chart.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_skeleton.dart';
import 'package:vasool_os/features/reports/presentation/widgets/summary_tile.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class OutstandingReportPage extends ConsumerStatefulWidget {
  const OutstandingReportPage({super.key});

  @override
  ConsumerState<OutstandingReportPage> createState() =>
      _OutstandingReportPageState();
}

class _OutstandingReportPageState extends ConsumerState<OutstandingReportPage> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<OutstandingReportState> value = ref.watch(
      outstandingReportControllerProvider,
    );
    return Scaffold(
      appBar: VasoolAppBar(
        title: 'Outstanding report',
        actions: <Widget>[
          PopupMenuButton<OutstandingSort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            onSelected: (OutstandingSort sort) => ref
                .read(outstandingReportControllerProvider.notifier)
                .applySort(sort),
            itemBuilder: (_) => const <PopupMenuEntry<OutstandingSort>>[
              PopupMenuItem<OutstandingSort>(
                value: OutstandingSort.balanceHighest,
                child: Text('Highest balance'),
              ),
              PopupMenuItem<OutstandingSort>(
                value: OutstandingSort.balanceLowest,
                child: Text('Lowest balance'),
              ),
              PopupMenuItem<OutstandingSort>(
                value: OutstandingSort.nameAscending,
                child: Text('Name (A–Z)'),
              ),
            ],
          ),
          const ExportButton(),
        ],
      ),
      body: value.when(
        loading: () => const ReportSkeleton(),
        error: (Object error, StackTrace stack) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(outstandingReportControllerProvider),
            child: Text('${_message(error)}\nTap to retry'),
          ),
        ),
        data: _body,
      ),
    );
  }

  Widget _body(OutstandingReportState state) {
    final currency = ref.watch(currencyFormatterProvider);
    final dates = ref.watch(dateFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    final ReportDateRange today = ReportDateRange.today(DateTime.now());
    final AsyncValue<ReportSummary> summary = ref.watch(
      reportSummaryProvider(today),
    );
    return RefreshIndicator(
      onRefresh: ref
          .read(outstandingReportControllerProvider.notifier)
          .refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          96,
        ),
        children: <Widget>[
          summary.when(
            loading: () => const AppLoadingIndicator(),
            error: (Object error, StackTrace stack) => const SizedBox.shrink(),
            data: (ReportSummary value) => Row(
              children: <Widget>[
                Expanded(
                  child: SummaryTile(
                    label: 'Outstanding amount',
                    value: money(value.outstandingAmountMinor),
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SummaryTile(
                    label: 'Active customers',
                    value: '${value.activeCustomerCount}',
                    icon: Icons.people_outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ChartSection(
            title: 'Outstanding distribution',
            subtitle: 'Customers grouped by outstanding balance.',
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? child) {
                final AsyncValue<List<AmountBreakdown>> value = ref.watch(
                  outstandingBreakdownProvider,
                );
                return value.when(
                  loading: () => const AppLoadingIndicator(),
                  error: (Object error, StackTrace stack) => Center(
                    child: TextButton(
                      onPressed: () =>
                          ref.invalidate(outstandingBreakdownProvider),
                      child: const Text('Could not load. Tap to retry.'),
                    ),
                  ),
                  data: (List<AmountBreakdown> slices) => ReportDistributionChart(
                    slices: slices,
                    valueLabel: (AmountBreakdown slice) =>
                        '${slice.count} · ${money(slice.amountMinor)}',
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppSearchBar(
            controller: _search,
            hintText: 'Search customer name or code',
            onChanged: ref.read(outstandingReportControllerProvider.notifier).search,
            onClear: _search.text.isEmpty
                ? null
                : () {
                    _search.clear();
                    unawaited(
                      ref
                          .read(outstandingReportControllerProvider.notifier)
                          .clearSearch(),
                    );
                    setState(() {});
                  },
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.items.isEmpty)
            state.hasSearch
                ? EmptyReportSearchState(
                    onClear: () {
                      _search.clear();
                      unawaited(
                        ref
                            .read(outstandingReportControllerProvider.notifier)
                            .clearSearch(),
                      );
                    },
                  )
                : const EmptyReportState(
                    title: 'No outstanding balances',
                    message: 'Every customer is fully settled.',
                    icon: Icons.check_circle_outline,
                  )
          else
            for (final OutstandingEntry entry in state.items) ...<Widget>[
              OutstandingReportCard(
                customerName: entry.customerName,
                customerCode: entry.customerCode,
                outstandingLabel: money(entry.outstandingMinor),
                isOverdue: entry.isOverdue,
                lastPaymentLabel: entry.lastPaymentDate == null
                    ? null
                    : dates.date(entry.lastPaymentDate!, locale),
                onTap: () => context.push(
                  AppRoutes.reportsCustomerLedgerFor(entry.customerId),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          if (state.hasMore)
            Center(
              child: TextButton(
                onPressed: state.isLoadingMore
                    ? null
                    : ref
                          .read(outstandingReportControllerProvider.notifier)
                          .loadMore,
                child: Text(state.isLoadingMore ? 'Loading…' : 'Load more'),
              ),
            ),
        ],
      ),
    );
  }

  String _message(Object error) => error is ReportFailure
      ? error.userMessage
      : error.toString().replaceFirst(RegExp(r'^[^:]+: '), '');
}
