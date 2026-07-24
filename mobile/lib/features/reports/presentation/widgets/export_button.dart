import 'package:flutter/material.dart';

/// Disabled placeholder for report export. The export abstraction
/// ([ReportExportService]) is wired end to end, but no format is generated
/// yet, so this action always stays disabled — the UI never depends on a
/// specific export implementation.
class ExportButton extends StatelessWidget {
  const ExportButton({super.key});

  @override
  Widget build(BuildContext context) => const IconButton(
    tooltip: 'Export (coming soon)',
    onPressed: null,
    icon: Icon(Icons.ios_share_outlined),
  );
}
