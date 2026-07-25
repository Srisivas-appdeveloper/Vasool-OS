import 'package:flutter/material.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_status_badge.dart';
import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// One row of a customer's collection history / payment timeline.
class CustomerLedgerCard extends StatelessWidget {
  const CustomerLedgerCard({
    required this.entry,
    required this.dateLabel,
    required this.dueLabel,
    required this.paidLabel,
    super.key,
  });

  final String dateLabel;
  final String dueLabel;
  final CustomerLedgerEntry entry;
  final String paidLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(dateLabel, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(AppLocalizations.of(context).dueAndPaidSummary(dueLabel, paidLabel)),
                if (entry.notes.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(entry.notes, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          PaymentStatusBadge(status: entry.status),
        ],
      ),
    );
  }
}
