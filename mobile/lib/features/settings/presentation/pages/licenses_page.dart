import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class LicensesPage extends StatelessWidget {
  const LicensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return LicensePage(
      applicationName: strings.appName,
      applicationVersion: '1.0.0 (100)',
      applicationIcon: Padding(
        padding: const EdgeInsets.all(12.0),
        child: CircleAvatar(
          radius: 32,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.account_balance_wallet_rounded,
            size: 32,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      applicationLegalese: '© 2026 Vasool OS Technologies Pvt Ltd. All rights reserved.',
    );
  }
}
