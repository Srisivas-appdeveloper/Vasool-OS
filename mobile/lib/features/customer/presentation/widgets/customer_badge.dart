import 'package:flutter/material.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class CustomerBadge extends StatelessWidget {
  const CustomerBadge({required this.status, super.key});

  final CustomerStatus status;

  @override
  Widget build(BuildContext context) {
    final bool active = status == CustomerStatus.active;
    final bool archived = status == CustomerStatus.archived;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = active
        ? l10n.active
        : archived
        ? l10n.archivedStatusLabel
        : l10n.inactive;
    final Color color = active
        ? Theme.of(context).colorScheme.primary
        : archived
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.outline;
    return Semantics(
      label: '${l10n.status}: $label',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
