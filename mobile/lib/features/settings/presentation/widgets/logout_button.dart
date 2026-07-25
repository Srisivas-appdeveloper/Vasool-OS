import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/confirmation_dialog.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class SettingsLogoutButton extends ConsumerWidget {
  const SettingsLogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.errorContainer.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.error.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        leading: Icon(
          Icons.logout_rounded,
          color: colorScheme.error,
        ),
        title: Text(
          strings.logout,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.error,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          'Securely log out of Vasool OS session',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onErrorContainer,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: colorScheme.error,
        ),
        onTap: () async {
          final confirmed = await ConfirmationDialog.show(
            context: context,
            title: strings.logoutConfirmationTitle,
            message: strings.logoutConfirmationMessage,
            confirmLabel: strings.logout,
            cancelLabel: strings.cancel,
            destructive: true,
          );

          if (confirmed) {
            await ref.read(authenticationControllerProvider.notifier).logout();
          }
        },
      ),
    );
  }
}
