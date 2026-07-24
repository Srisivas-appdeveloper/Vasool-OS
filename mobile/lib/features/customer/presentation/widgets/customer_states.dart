import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerEmptyState extends StatelessWidget {
  const CustomerEmptyState({required this.onAdd, super.key});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppEmptyState(
      icon: Icons.person_add_alt_1_outlined,
      title: l10n.noCustomersYet,
      message: l10n.noCustomersMessage,
      actionLabel: l10n.addCustomer,
      onAction: onAdd,
    );
  }
}

class CustomerNoResults extends StatelessWidget {
  const CustomerNoResults({required this.onClear, super.key});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppEmptyState(
      icon: Icons.search_off,
      title: l10n.noMatchingCustomers,
      message: l10n.noMatchingCustomersMessage,
      actionLabel: l10n.clearSearch,
      onAction: onClear,
    );
  }
}

class CustomerLoadingSkeleton extends StatelessWidget {
  const CustomerLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: AppLocalizations.of(context).loadingCustomers,
    child: ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (BuildContext context, int index) => AppCard(
        child: Row(
          children: <Widget>[
            const CircleAvatar(child: Icon(Icons.person_outline)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    height: 14,
                    width: 150,
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    height: 12,
                    width: 220,
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
