import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/reports/domain/entities/amount_breakdown.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_summary.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/controllers/customer_ledger_providers.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_chart_providers.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_period_controller.dart';
import 'package:vasool_os/features/reports/presentation/widgets/chart_section.dart';
import 'package:vasool_os/features/reports/presentation/widgets/date_range_picker.dart';
import 'package:vasool_os/features/reports/presentation/widgets/export_button.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_distribution_chart.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_skeleton.dart';
import 'package:vasool_os/features/reports/presentation/widgets/summary_tile.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CashSummaryPage extends ConsumerWidget {
  const CashSummaryPage({super.key});

  static const ReportType _type = ReportType.cashSummary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ReportDateRange range = ref.watch(periodControllerProvider(_type));
    final AsyncValue<ReportSummary> summary = ref.watch(
      reportSummaryProvider(range),
    );
    final AsyncValue<List<AmountBreakdown>> breakdown = ref.watch(
      cashSummaryProvider(range),
    );
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);

    return Scaffold(
      appBar: const VasoolAppBar(
        title: 'Cash summary',
        actions: <Widget>[ExportButton()],
      ),
      body: summary.isLoading && !summary.hasValue
          ? const ReportSkeleton()
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                96,
              ),
              children: <Widget>[
                ReportDateRangePicker(
                  range: range,
                  onPeriodSelected: (period) => ref
                      .read(periodControllerProvider(_type).notifier)
                      .selectPeriod(period),
                  onCustomRangeSelected: (picked) => ref
                      .read(periodControllerProvider(_type).notifier)
                      .selectCustomRange(
                        startDate: picked.start,
                        endDate: picked.end,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                summary.when(
                  loading: () => const AppLoadingIndicator(),
                  error: (Object error, StackTrace stack) => Center(
                    child: TextButton(
                      onPressed: () =>
                          ref.invalidate(reportSummaryProvider(range)),
                      child: const Text('Could not load. Tap to retry.'),
                    ),
                  ),
                  data: (ReportSummary value) => Row(
                    children: <Widget>[
                      Expanded(
                        child: SummaryTile(
                          label: 'Amount collected',
                          value: money(value.totalAmountCollectedMinor),
                          icon: Icons.payments_outlined,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: SummaryTile(
                          label: 'Success rate',
                          value:
                              '${value.collectionSuccessRatePercent.toStringAsFixed(0)}%',
                          icon: Icons.trending_up,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ChartSection(
                  title: 'Amount by payment method',
                  child: breakdown.when(
                    loading: () => const AppLoadingIndicator(),
                    error: (Object error, StackTrace stack) => Center(
                      child: TextButton(
                        onPressed: () =>
                            ref.invalidate(cashSummaryProvider(range)),
                        child: const Text('Could not load. Tap to retry.'),
                      ),
                    ),
                    data: (List<AmountBreakdown> slices) => slices.isEmpty
                        ? const Center(
                            child: Text('No payments recorded in this period'),
                          )
                        : ReportDistributionChart(
                            slices: slices,
                            valueLabel: (AmountBreakdown slice) =>
                                '${slice.count} · ${money(slice.amountMinor)}',
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}
