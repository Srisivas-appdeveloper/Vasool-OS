import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/reports/domain/entities/collector_performance_entry.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_chart_providers.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_period_controller.dart';
import 'package:vasool_os/features/reports/presentation/widgets/date_range_picker.dart';
import 'package:vasool_os/features/reports/presentation/widgets/empty_report_state.dart';
import 'package:vasool_os/features/reports/presentation/widgets/export_button.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Placeholder: there is no collector/team directory yet, so this shows only
/// the signed-in collector's own totals. A future Team module can populate
/// multiple collectors through the same [ReportRepository] contract without
/// changing this page.
class CollectorPerformancePage extends ConsumerWidget {
  const CollectorPerformancePage({super.key});

  static const ReportType _type = ReportType.collectorPerformance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ReportDateRange range = ref.watch(periodControllerProvider(_type));
    final AsyncValue<List<CollectorPerformanceEntry>> value = ref.watch(
      collectorPerformanceProvider(range),
    );
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);

    return Scaffold(
      appBar: const VasoolAppBar(
        title: 'Collector performance',
        actions: <Widget>[ExportButton()],
      ),
      body: ListView(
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
          const AppCard(
            child: Row(
              children: <Widget>[
                Icon(Icons.info_outline),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Showing your own performance. Team-wide comparison '
                    'arrives with a future collector directory.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          value.when(
            // A full-page skeleton would need a bounded height it can't get
            // as a ListView child; a plain indicator fits this inline slot.
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: AppLoadingIndicator(),
            ),
            error: (Object error, StackTrace stack) => Center(
              child: TextButton(
                onPressed: () =>
                    ref.invalidate(collectorPerformanceProvider(range)),
                child: const Text('Could not load. Tap to retry.'),
              ),
            ),
            data: (List<CollectorPerformanceEntry> entries) => entries.isEmpty
                ? const EmptyReportState(
                    title: 'No collections in this period',
                    message: 'Record a collection to see performance here.',
                  )
                : Column(
                    children: <Widget>[
                      for (final CollectorPerformanceEntry entry in entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  entry.collectorName,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Wrap(
                                  spacing: AppSpacing.lg,
                                  runSpacing: AppSpacing.xs,
                                  children: <Widget>[
                                    _metric(
                                      context,
                                      'Collections',
                                      '${entry.collectionsCount}',
                                    ),
                                    _metric(
                                      context,
                                      'Collected',
                                      money(entry.collectedAmountMinor),
                                    ),
                                    _metric(
                                      context,
                                      'Target',
                                      money(entry.targetAmountMinor),
                                    ),
                                    _metric(
                                      context,
                                      'Success rate',
                                      '${entry.successRatePercent.toStringAsFixed(0)}%',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(value, style: Theme.of(context).textTheme.titleSmall),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}
