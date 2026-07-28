import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({
    required this.activities,
    super.key,
  });

  final List<RecentActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = DateFormat('hh:mm a');

    if (activities.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.recentActivity,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: activities.take(5).length,
          itemBuilder: (context, index) {
            final item = activities[index];
            final (icon, color) = switch (item.type) {
              ActivityType.customerAdded => (Icons.person_add, AppColors.info),
              ActivityType.collectionRecorded => (Icons.payments, AppColors.collected),
              ActivityType.paymentUpdated => (Icons.edit_note, AppColors.pending),
              ActivityType.customerUpdated => (Icons.edit, AppColors.accentPurple),
              ActivityType.syncCompleted => (Icons.sync, AppColors.accentTeal),
              ActivityType.syncFailed => (Icons.sync_problem, AppColors.overdue),
            };

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        if (item.description.isNotEmpty)
                          Text(
                            item.description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  Text(
                    dateFormat.format(item.timestamp),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
