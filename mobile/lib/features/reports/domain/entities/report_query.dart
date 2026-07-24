import 'package:equatable/equatable.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/domain/entities/report_period.dart';

/// Drives every collection-backed report listing: the range and filter
/// select which occurrences qualify, sort and paging control the page
/// handed back to the presentation layer.
final class ReportQuery extends Equatable {
  const ReportQuery({
    required this.range,
    this.filter = const ReportFilter(),
    this.sort = ReportSort.dateDescending,
    this.page = 1,
    this.pageSize = 20,
  }) : assert(page > 0),
       assert(pageSize > 0);

  final ReportFilter filter;
  final int page;
  final int pageSize;
  final ReportDateRange range;
  final ReportSort sort;

  ReportQuery copyWith({
    ReportDateRange? range,
    ReportFilter? filter,
    ReportSort? sort,
    int? page,
    int? pageSize,
  }) => ReportQuery(
    range: range ?? this.range,
    filter: filter ?? this.filter,
    sort: sort ?? this.sort,
    page: page ?? this.page,
    pageSize: pageSize ?? this.pageSize,
  );

  @override
  List<Object?> get props => <Object?>[range, filter, sort, page, pageSize];
}
