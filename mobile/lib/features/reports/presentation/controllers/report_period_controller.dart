import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';
import 'package:vasool_os/features/reports/domain/entities/report_type.dart';

/// Holds the period for report screens that have no other list controller
/// of their own (Cash Summary, Collector Performance). Scoped per
/// [ReportType] so switching one report's period never affects another.
final periodControllerProvider =
    NotifierProvider.family<ReportPeriodController, ReportDateRange, ReportType>(
      (ReportType type) => ReportPeriodController(type),
    );

final class ReportPeriodController extends Notifier<ReportDateRange> {
  ReportPeriodController(this.type);

  final ReportType type;

  @override
  ReportDateRange build() => ReportDateRange.thisMonth(DateTime.now());

  void selectCustomRange({required DateTime startDate, required DateTime endDate}) {
    state = ReportDateRange.custom(startDate: startDate, endDate: endDate);
  }

  void selectPeriod(ReportPeriod period) {
    if (period == ReportPeriod.custom) {
      return;
    }
    state = ReportDateRange.fromPeriod(period, DateTime.now());
  }
}
