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
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectorPerformancePage extends ConsumerWidget {
  const CollectorPerformancePage({super.key});

  static const ReportType _type = ReportType.collectorPerformance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final ReportDateRange range = ref.watch(periodControllerProvider(_type));
    final AsyncValue<List<CollectorPerformanceEntry>> value = ref.watch(
      collectorPerformanceProvider(range),
    );
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);

    return Scaffold(
      appBar: VasoolAppBar(
        title: strings.collectorPerformance,
        actions: const <Widget>[ExportButton()],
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
          AppCard(
            child: Row(
              children: <Widget>[
                const Icon(Icons.info_outline),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    strings.showingPerformanceNote,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          value.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: AppLoadingIndicator(),
            ),
            error: (Object error, StackTrace stack) => Center(
              child: TextButton(
                onPressed: () =>
                    ref.invalidate(collectorPerformanceProvider(range)),
                child: Text(strings.retry),
              ),
            ),
            data: (List<CollectorPerformanceEntry> entries) => entries.isEmpty
                ? EmptyReportState(
                    title: strings.noReportData,
                    message: strings.noCollectionsMessage,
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
                                      strings.collections,
                                      '${entry.collectionsCount}',
                                    ),
                                    _metric(
                                      context,
                                      strings.totalCollected,
                                      money(entry.collectedAmountMinor),
                                    ),
                                    _metric(
                                      context,
                                      strings.collectionTarget,
                                      money(entry.targetAmountMinor),
                                    ),
                                    _metric(
                                      context,
                                      strings.successRate,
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
