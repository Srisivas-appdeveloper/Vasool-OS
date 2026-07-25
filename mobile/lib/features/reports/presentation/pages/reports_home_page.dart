import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_card.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// The reports hub: one card per report type.
class ReportsHomePage extends StatelessWidget {
  const ReportsHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: VasoolAppBar(title: strings.reports),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: GridView.count(
            padding: const EdgeInsets.all(AppSpacing.md),
            crossAxisCount: MediaQuery.sizeOf(context).width >= 600 ? 3 : 2,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.1,
            children: <Widget>[
              for (final ReportType type in ReportType.values)
                ReportCard(
                  icon: _icon(type),
                  title: type.localizedLabel(strings),
                  description: type.localizedDescription(strings),
                  onTap: () => context.push(_route(type)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _icon(ReportType type) => switch (type) {
    ReportType.dailyCollection => Icons.today_outlined,
    ReportType.weeklyCollection => Icons.view_week_outlined,
    ReportType.monthlyCollection => Icons.calendar_month_outlined,
    ReportType.customerLedger => Icons.receipt_long_outlined,
    ReportType.outstanding => Icons.account_balance_wallet_outlined,
    ReportType.missedCollections => Icons.event_busy_outlined,
    ReportType.collectorPerformance => Icons.leaderboard_outlined,
    ReportType.cashSummary => Icons.payments_outlined,
    ReportType.paymentHistory => Icons.history_outlined,
  };

  String _route(ReportType type) => switch (type) {
    ReportType.dailyCollection => AppRoutes.reportsDaily,
    ReportType.weeklyCollection => AppRoutes.reportsWeekly,
    ReportType.monthlyCollection => AppRoutes.reportsMonthly,
    ReportType.customerLedger => AppRoutes.reportsCustomerLedger,
    ReportType.outstanding => AppRoutes.reportsOutstanding,
    ReportType.missedCollections => AppRoutes.reportsMissed,
    ReportType.collectorPerformance => AppRoutes.reportsCollectorPerformance,
    ReportType.cashSummary => AppRoutes.reportsCashSummary,
    ReportType.paymentHistory => AppRoutes.reportsPaymentHistory,
  };
}
