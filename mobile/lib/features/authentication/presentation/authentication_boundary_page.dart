import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class AuthenticationBoundaryPage extends StatelessWidget {
  const AuthenticationBoundaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: VasoolAppBar(title: localizations.appName),
      body: AppEmptyState(
        icon: Icons.lock_outline,
        title: localizations.authenticationRequired,
        message: localizations.authenticationFoundationMessage,
      ),
    );
  }
}
