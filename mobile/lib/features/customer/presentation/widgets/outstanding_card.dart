import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class OutstandingCard extends StatelessWidget {
  const OutstandingCard({
    required this.outstanding,
    required this.paid,
    required this.balance,
    super.key,
  });

  final String balance;
  final String outstanding;
  final String paid;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        children: <Widget>[
          _Metric(label: l10n.outstanding, value: outstanding),
          _Metric(label: l10n.totalPaid, value: paid),
          _Metric(label: l10n.balance, value: balance),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}
