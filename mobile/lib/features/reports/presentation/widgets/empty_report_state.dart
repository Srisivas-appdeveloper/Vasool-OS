import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class EmptyReportState extends StatelessWidget {
  const EmptyReportState({
    this.title = 'No data yet',
    this.message = 'There is nothing to show for this period and filters.',
    this.icon = Icons.query_stats_outlined,
    super.key,
  });

  final IconData icon;
  final String message;
  final String title;

  @override
  Widget build(BuildContext context) =>
      AppEmptyState(icon: icon, title: title, message: message);
}

class EmptyReportSearchState extends StatelessWidget {
  const EmptyReportSearchState({required this.onClear, super.key});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => AppEmptyState(
    icon: Icons.search_off,
    title: 'No matching results',
    message: 'Try another search term or clear the filters.',
    actionLabel: 'Clear search',
    onAction: onClear,
  );
}
