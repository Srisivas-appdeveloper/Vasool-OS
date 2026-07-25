import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.pendingCount, super.key});

  final int pendingCount;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return MaterialBanner(
      leading: const Icon(Icons.cloud_upload_outlined),
      content: Text(
        '${strings.offlineBannerMessage} ($pendingCount)',
      ),
      actions: const <Widget>[SizedBox.shrink()],
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
    );
  }
}
