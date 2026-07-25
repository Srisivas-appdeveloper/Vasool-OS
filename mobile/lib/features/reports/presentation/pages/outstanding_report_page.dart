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
import 'package:vasool_os/l10n/app_localizations.dart';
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
    final strings = AppLocalizations.of(context);
    final AsyncValue<OutstandingReportState> value = ref.watch(
      outstandingReportControllerProvider,
    );
    return Scaffold(
      appBar: VasoolAppBar(
        title: strings.outstandingReport,
        actions: <Widget>[
          PopupMenuButton<OutstandingSort>(
            tooltip: strings.filterCustomers,
            icon: const Icon(Icons.sort),
            onSelected: (OutstandingSort sort) => ref
                .read(outstandingReportControllerProvider.notifier)
                .applySort(sort),
            itemBuilder: (_) => <PopupMenuEntry<OutstandingSort>>[
              PopupMenuItem<OutstandingSort>(
                value: OutstandingSort.balanceHighest,
                child: Text(strings.outstanding),
              ),
              PopupMenuItem<OutstandingSort>(
                value: OutstandingSort.balanceLowest,
                child: Text(strings.balance),
              ),
              PopupMenuItem<OutstandingSort>(
                value: OutstandingSort.nameAscending,
                child: Text(strings.fullName),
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
            child: Text('${_message(error)}\n${strings.retry}'),
          ),
        ),
        data: _body,
      ),
    );
  }

  Widget _body(OutstandingReportState state) {
    final strings = AppLocalizations.of(context);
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
                    label: strings.outstanding,
                    value: money(value.outstandingAmountMinor),
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SummaryTile(
                    label: strings.customers,
                    value: '${value.activeCustomerCount}',
                    icon: Icons.people_outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ChartSection(
            title: strings.outstandingReport,
            subtitle: strings.outstanding,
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
                      child: Text(strings.retry),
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
            hintText: strings.customerSearchHint,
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
                : EmptyReportState(
                    title: strings.noMatchingCustomers,
                    message: strings.noMatchingCustomersMessage,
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
                child: Text(state.isLoadingMore ? strings.loadingCustomers : strings.loadMore),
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
