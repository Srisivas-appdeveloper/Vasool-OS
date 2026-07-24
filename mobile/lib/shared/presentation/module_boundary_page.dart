import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class ModuleBoundaryPage extends StatelessWidget {
  const ModuleBoundaryPage({
    required this.title,
    required this.icon,
    super.key,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Scaffold(
      appBar: VasoolAppBar(title: title),
      body: AppEmptyState(
        icon: icon,
        title: localizations.foundationReady,
        message: localizations.featureBoundaryMessage,
      ),
    );
  }
}
