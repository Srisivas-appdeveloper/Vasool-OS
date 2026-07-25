import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class OutstandingReportCard extends StatelessWidget {
  const OutstandingReportCard({
    required this.customerName,
    required this.customerCode,
    required this.outstandingLabel,
    required this.isOverdue,
    this.lastPaymentLabel,
    this.onTap,
    super.key,
  });

  final String customerCode;
  final String customerName;
  final bool isOverdue;
  final String? lastPaymentLabel;
  final VoidCallback? onTap;
  final String outstandingLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final strings = AppLocalizations.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(customerName, style: theme.textTheme.titleSmall),
                Text(
                  lastPaymentLabel == null
                      ? customerCode
                      : '$customerCode · ${strings.last30Days} $lastPaymentLabel',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(outstandingLabel, style: theme.textTheme.titleMedium),
              if (isOverdue) ...<Widget>[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  strings.overdue,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
