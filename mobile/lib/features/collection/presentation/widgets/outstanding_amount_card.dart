import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class OutstandingAmountCard extends StatelessWidget {
  const OutstandingAmountCard({
    required this.due,
    required this.paid,
    required this.remaining,
    super.key,
  });

  final String due;
  final String paid;
  final String remaining;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AppCard(
      child: Row(
        children: <Widget>[
          Expanded(child: _Metric(label: strings.due, value: due)),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: _Metric(label: strings.paid, value: paid)),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: _Metric(label: strings.remaining, value: remaining, highlight: true)),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final bool highlight;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        label,
        style: Theme.of(context).textTheme.labelMedium,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      const SizedBox(height: AppSpacing.xxs),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: highlight ? Theme.of(context).colorScheme.primary : null,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}
