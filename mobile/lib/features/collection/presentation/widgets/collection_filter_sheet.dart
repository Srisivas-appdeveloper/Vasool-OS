import 'package:flutter/material.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_query.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionFilterSheet extends StatefulWidget {
  const CollectionFilterSheet({
    required this.initialFilter,
    required this.initialSort,
    super.key,
  });

  final CollectionFilter initialFilter;
  final CollectionSort initialSort;

  @override
  State<CollectionFilterSheet> createState() => _CollectionFilterSheetState();
}

class _CollectionFilterSheetState extends State<CollectionFilterSheet> {
  late Set<PaymentStatus> _statuses;
  late CollectionSort _sort;
  late bool _overdueOnly;

  @override
  void initState() {
    super.initState();
    _statuses = <PaymentStatus>{...widget.initialFilter.statuses};
    _sort = widget.initialSort;
    _overdueOnly = widget.initialFilter.overdueOnly;
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Filter collections',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Status', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: PaymentStatus.values
                .map(
                  (PaymentStatus status) => FilterChip(
                    label: Text(_label(status.name)),
                    selected: _statuses.contains(status),
                    onSelected: (bool selected) => setState(() {
                      selected
                          ? _statuses.add(status)
                          : _statuses.remove(status);
                    }),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Overdue only'),
            subtitle: const Text('Scheduled before today and still pending'),
            value: _overdueOnly,
            onChanged: (bool value) => setState(() => _overdueOnly = value),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<CollectionSort>(
            initialValue: _sort,
            decoration: const InputDecoration(labelText: 'Sort by'),
            items: CollectionSort.values
                .map(
                  (CollectionSort sort) => DropdownMenuItem<CollectionSort>(
                    value: sort,
                    child: Text(switch (sort) {
                      CollectionSort.scheduledAscending => 'Oldest scheduled',
                      CollectionSort.scheduledDescending => 'Newest scheduled',
                      CollectionSort.amountHighest => 'Highest amount',
                    }),
                  ),
                )
                .toList(growable: false),
            onChanged: (CollectionSort? value) {
              if (value != null) {
                setState(() => _sort = value);
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(const (
                  CollectionFilter(),
                  CollectionSort.scheduledAscending,
                )),
                child: const Text('Reset'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.of(context).pop((
                  CollectionFilter(
                    statuses: _statuses,
                    overdueOnly: _overdueOnly,
                  ),
                  _sort,
                )),
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  String _label(String value) =>
      '${value[0].toUpperCase()}${value.substring(1)}';
}
