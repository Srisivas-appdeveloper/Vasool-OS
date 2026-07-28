import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class TodayCollectionsSection extends StatelessWidget {
  const TodayCollectionsSection({
    required this.collections,
    super.key,
  });

  final List<Collection> collections;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (collections.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Text(
                l10n.todayCollections,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.noCollectionsYet,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.todayCollections,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoutes.collections),
              child: Text(l10n.viewAll),
            ),
          ],
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: collections.take(5).length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final col = collections[index];
            final dueAmount = col.dueAmountMinor / 100;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                col.collectionCode,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'ID: ${col.customerId.substring(0, col.customerId.length.clamp(0, 8))}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${dueAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _StatusChip(status: col.status),
                ],
              ),
              onTap: () => context.push(AppRoutes.collectionDetails(col.id)),
            );
          },
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (status) {
      PaymentStatus.paid => (l10n.paid, AppColors.collected),
      PaymentStatus.pending => (l10n.pending, AppColors.pending),
      PaymentStatus.partial => (l10n.partial, AppColors.info),
      PaymentStatus.missed => (l10n.missedCollections, AppColors.overdue),
      PaymentStatus.cancelled => ('Cancelled', AppColors.inactive),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
