import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    return IconButton(
      tooltip: strings.logout,
      icon: const Icon(Icons.logout),
      onPressed: () async {
        final bool confirmed = await showConfirmationDialog(
          context: context,
          title: strings.logout,
          message: strings.logoutConfirmation,
          confirmLabel: strings.logout,
          cancelLabel: strings.cancel,
          destructive: true,
        );
        if (confirmed) {
          await ref.read(authenticationControllerProvider.notifier).logout();
        }
      },
    );
  }
}
