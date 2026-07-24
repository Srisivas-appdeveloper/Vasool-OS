import 'package:flutter/material.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerFilterSheet extends StatefulWidget {
  const CustomerFilterSheet({required this.initial, super.key});

  final CustomerFilter initial;

  @override
  State<CustomerFilterSheet> createState() => _CustomerFilterSheetState();
}

class _CustomerFilterSheetState extends State<CustomerFilterSheet> {
  late final Set<CustomerStatus> _statuses = <CustomerStatus>{
    ...widget.initial.statuses,
  };
  late final Set<CollectionType> _types = <CollectionType>{
    ...widget.initial.collectionTypes,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.filterCustomers,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.status, style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: AppSpacing.xs,
            children: CustomerStatus.values
                .map(
                  (CustomerStatus value) => FilterChip(
                    label: Text(
                      value == CustomerStatus.active
                          ? l10n.active
                          : l10n.inactive,
                    ),
                    selected: _statuses.contains(value),
                    onSelected: (bool selected) => setState(
                      () => selected
                          ? _statuses.add(value)
                          : _statuses.remove(value),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.collectionType,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Wrap(
            spacing: AppSpacing.xs,
            children: CollectionType.values
                .map(
                  (CollectionType value) => FilterChip(
                    label: Text(_collectionLabel(l10n, value)),
                    selected: _types.contains(value),
                    onSelected: (bool selected) => setState(
                      () => selected ? _types.add(value) : _types.remove(value),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: AppSecondaryButton(
                  label: l10n.clear,
                  onPressed: () =>
                      Navigator.of(context).pop(const CustomerFilter()),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppPrimaryButton(
                  label: l10n.apply,
                  onPressed: () => Navigator.of(context).pop(
                    CustomerFilter(
                      statuses: Set<CustomerStatus>.unmodifiable(_statuses),
                      collectionTypes: Set<CollectionType>.unmodifiable(_types),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _collectionLabel(AppLocalizations l10n, CollectionType value) =>
      switch (value) {
        CollectionType.daily => l10n.daily,
        CollectionType.weekly => l10n.weekly,
        CollectionType.monthly => l10n.monthly,
        CollectionType.custom => l10n.custom,
      };
}
