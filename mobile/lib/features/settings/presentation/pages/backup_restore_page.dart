import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/settings/domain/entities/backup_info.dart';
import 'package:vasool_os/features/settings/presentation/controllers/backup_controller.dart';
import 'package:vasool_os/features/settings/presentation/widgets/backup_card.dart';
import 'package:vasool_os/features/settings/presentation/widgets/confirmation_dialog.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class BackupRestorePage extends ConsumerWidget {
  const BackupRestorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AsyncValue<BackupInfo> backupAsync = ref.watch(backupControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.backupAndRestore),
      ),
      body: backupAsync.when(
        data: (BackupInfo info) => _buildBody(context, ref, info, strings, theme, colorScheme),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object err, StackTrace stack) => _buildBody(
          context,
          ref,
          BackupInfo.defaultInfo,
          strings,
          theme,
          colorScheme,
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    BackupInfo info,
    AppLocalizations strings,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: <Widget>[
          BackupCard(
            backupInfo: info,
            onExport: () async {
              try {
                final String payload =
                    await ref.read(backupControllerProvider.notifier).exportBackup();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${strings.backupSuccess} (${payload.length} bytes)'),
                      backgroundColor: colorScheme.primary,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Backup export failed: $e'),
                      backgroundColor: colorScheme.error,
                    ),
                  );
                }
              }
            },
            onImport: () async {
              final bool confirm = await ConfirmationDialog.show(
                context: context,
                title: strings.importData,
                message:
                    'Restoring data will replace current database records with the backup package. Continue?',
                confirmLabel: strings.restore,
                cancelLabel: strings.cancel,
              );

              if (confirm) {
                try {
                  final String currentPayload =
                      await ref.read(backupControllerProvider.notifier).exportBackup();
                  await ref
                      .read(backupControllerProvider.notifier)
                      .restoreBackup(currentPayload);

                  final AsyncValue<BackupInfo> state = ref.read(backupControllerProvider);
                  if (state.hasError) {
                    throw state.error!;
                  }

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(strings.restoreSuccess),
                        backgroundColor: AppColors.collected,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Restore failed: $e'),
                        backgroundColor: colorScheme.error,
                      ),
                    );
                  }
                }
              }
            },
          ),
          const SizedBox(height: 20),
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.cloud_upload_outlined,
                        color: colorScheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        strings.cloudBackup,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Chip(
                        label: const Text('Future Ready'),
                        backgroundColor: colorScheme.secondaryContainer,
                        labelStyle: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.cloudSyncFuture,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
