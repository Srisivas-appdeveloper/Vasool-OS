import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class PendingCollectionsSection extends StatefulWidget {
  const PendingCollectionsSection({
    required this.collections,
    super.key,
  });

  final List<Collection> collections;

  @override
  State<PendingCollectionsSection> createState() =>
      _PendingCollectionsSectionState();
}

class _PendingCollectionsSectionState extends State<PendingCollectionsSection> {
  String _search = '';
  _SortMode _sortMode = _SortMode.amount;

  List<Collection> get _filtered {
    final term = _search.toLowerCase();
    final items = widget.collections.where((c) {
      if (term.isEmpty) return true;
      return c.collectionCode.toLowerCase().contains(term) ||
          c.customerId.toLowerCase().contains(term);
    }).toList();

    items.sort((a, b) => switch (_sortMode) {
          _SortMode.amount => b.dueAmountMinor.compareTo(a.dueAmountMinor),
          _SortMode.date =>
            a.scheduledDate.compareTo(b.scheduledDate),
        });
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.pendingCollections,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.pendingCollections),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(l10n.viewAll),
            ),
          ],
        ),
        // Search + Sort row
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.search,
                  prefixIcon: const Icon(Icons.search, size: 18),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            DropdownButton<_SortMode>(
              value: _sortMode,
              underline: const SizedBox.shrink(),
              isDense: true,
              items: [
                DropdownMenuItem(
                  value: _SortMode.amount,
                  child: Text(l10n.amountHeader),
                ),
                DropdownMenuItem(
                  value: _SortMode.date,
                  child: Text(l10n.dateHeader),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _sortMode = v);
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Center(
              child: Text(
                l10n.noCollectionsYet,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.take(8).length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final col = items[i];
              final dueAmount = col.dueAmountMinor / 100;
              final isOverdue = col.scheduledDate.isBefore(DateTime.now()) &&
                  col.status != PaymentStatus.paid;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: isOverdue
                      ? AppColors.overdue.withValues(alpha: 0.15)
                      : AppColors.pending.withValues(alpha: 0.15),
                  child: Icon(
                    isOverdue ? Icons.warning_amber : Icons.pending_actions,
                    size: 16,
                    color: isOverdue ? AppColors.overdue : AppColors.pending,
                  ),
                ),
                title: Text(
                  col.collectionCode,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                subtitle: Text(
                  _formatDate(col.scheduledDate, l10n),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                trailing: Text(
                  '₹${dueAmount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isOverdue ? AppColors.overdue : AppColors.pending,
                    fontSize: 14,
                  ),
                ),
                onTap: () => context.push(AppRoutes.collectionDetails(col.id)),
              );
            },
          ),
      ],
    );
  }

  String _formatDate(DateTime date, AppLocalizations l10n) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return l10n.today;
    if (diff == 1) return l10n.yesterday;
    if (diff < 0) return '${l10n.pending} ${-diff}';
    return '${l10n.overdue} $diff';
  }
}

enum _SortMode { amount, date }
