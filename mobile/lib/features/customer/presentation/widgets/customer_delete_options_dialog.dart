import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

enum CustomerDeleteChoice { archive, cascadeDelete }

/// Shown instead of the plain delete confirmation when a customer has an
/// outstanding balance or collections, so a mistaken entry can still be
/// corrected instead of being permanently blocked.
Future<CustomerDeleteChoice?> showCustomerDeleteOptionsDialog(
  BuildContext context, {
  required bool canCascadeDelete,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showAppDialog<CustomerDeleteChoice>(
    context: context,
    title: l10n.customerHasRelatedDataTitle,
    icon: Icons.info_outline_rounded,
    // The dialog's `content`/`actions` widgets are constructed eagerly, right
    // now, using the caller's `context` — but by the time the user taps an
    // option, that context may belong to a page that has since rebuilt or
    // gone away. Wrapping in `Builder` gets a context that's a genuine
    // descendant of the dialog's own route, so `Navigator.of(...)` here
    // always resolves against the dialog that's actually showing.
    content: Builder(
      builder: (BuildContext dialogContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            l10n.customerHasRelatedDataMessage,
            style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
              color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _DeleteOptionTile(
            icon: Icons.archive_outlined,
            title: l10n.archiveCustomerOption,
            subtitle: l10n.archiveCustomerOptionDescription,
            recommended: true,
            onTap: () => Navigator.of(
              dialogContext,
            ).pop(CustomerDeleteChoice.archive),
          ),
          if (canCascadeDelete) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            _DeleteOptionTile(
              icon: Icons.delete_forever_outlined,
              title: l10n.cascadeDeleteCustomerOption,
              subtitle: l10n.cascadeDeleteCustomerOptionDescription,
              destructive: true,
              onTap: () => Navigator.of(
                dialogContext,
              ).pop(CustomerDeleteChoice.cascadeDelete),
            ),
          ],
        ],
      ),
    ),
    actions: <Widget>[
      Builder(
        builder: (BuildContext dialogContext) => TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.cancel),
        ),
      ),
    ],
  );
}

/// A second, explicit confirmation before a superAdmin's cascade delete —
/// separate from [showCustomerDeleteOptionsDialog] so the destructive choice
/// always needs one more deliberate tap.
Future<bool> showCascadeDeleteConfirmationDialog(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showConfirmationDialog(
    context: context,
    title: l10n.cascadeDeleteConfirmTitle,
    message: l10n.cascadeDeleteConfirmMessage,
    confirmLabel: l10n.cascadeDeleteConfirmAction,
    cancelLabel: l10n.cancel,
    destructive: true,
    icon: Icons.delete_forever_outlined,
  );
}

class _DeleteOptionTile extends StatelessWidget {
  const _DeleteOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.recommended = false,
    this.destructive = false,
  });

  final bool destructive;
  final IconData icon;
  final VoidCallback onTap;
  final bool recommended;
  final String subtitle;
  final String title;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Color accent = destructive ? colorScheme.error : colorScheme.primary;
    return Material(
      color: accent.withValues(alpha: 0.08),
      borderRadius: AppRadii.medium,
      child: InkWell(
        borderRadius: AppRadii.medium,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: <Widget>[
              Icon(icon, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ),
                        if (recommended) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              AppLocalizations.of(context).recommendedBadge,
                              style: TextStyle(fontSize: 10, color: accent, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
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
}
