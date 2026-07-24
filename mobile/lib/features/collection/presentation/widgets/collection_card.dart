import 'package:flutter/material.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/presentation/widgets/payment_status_badge.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionCard extends StatelessWidget {
  const CollectionCard({
    required this.collection,
    required this.customerName,
    required this.dueAmount,
    required this.remainingAmount,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final Collection collection;
  final String customerName;
  final String dueAmount;
  final VoidCallback onTap;
  final String remainingAmount;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        '$customerName, ${collection.status.name}, '
        'remaining $remainingAmount',
    child: AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                child: Text(
                  customerName.trim().isEmpty
                      ? '?'
                      : customerName.trim()[0].toUpperCase(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(collection.collectionCode),
                  ],
                ),
              ),
              PaymentStatusBadge(status: collection.status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: _Amount(label: 'Due', value: dueAmount),
              ),
              Expanded(
                child: _Amount(
                  label: 'Remaining',
                  value: remainingAmount,
                  emphasize: collection.hasOutstanding,
                ),
              ),
              if (trailing case final Widget trailingWidget) trailingWidget,
            ],
          ),
        ],
      ),
    ),
  );
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final bool emphasize;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(label, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        value,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: emphasize ? Theme.of(context).colorScheme.error : null,
        ),
      ),
    ],
  );
}
