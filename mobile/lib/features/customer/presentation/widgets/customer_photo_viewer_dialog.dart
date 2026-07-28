import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/models/photo_metadata.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/services/photo_service.dart';
import 'package:vasool_os/features/customer/presentation/widgets/photo_picker_bottom_sheet.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerPhotoViewerDialog extends ConsumerStatefulWidget {
  const CustomerPhotoViewerDialog({
    required this.customerName,
    required this.photoPath,
    this.onPhotoUpdated,
    super.key,
  });

  final String customerName;
  final String photoPath;
  final ValueChanged<String?>? onPhotoUpdated;

  static void show(
    BuildContext context, {
    required String customerName,
    required String photoPath,
    ValueChanged<String?>? onPhotoUpdated,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext ctx) => CustomerPhotoViewerDialog(
        customerName: customerName,
        photoPath: photoPath,
        onPhotoUpdated: onPhotoUpdated,
      ),
    );
  }

  @override
  ConsumerState<CustomerPhotoViewerDialog> createState() =>
      _CustomerPhotoViewerDialogState();
}

class _CustomerPhotoViewerDialogState
    extends ConsumerState<CustomerPhotoViewerDialog> {
  PhotoMetadata? _metadata;
  late String _currentPath;

  @override
  void initState() {
    super.initState();
    _currentPath = widget.photoPath;
    _loadMetadata();
  }

  Future<void> _loadMetadata() async {
    final PhotoService photoService = ref.read(photoServiceProvider);
    final PhotoMetadata? meta =
        await photoService.getPhotoMetadata(_currentPath);
    if (mounted) {
      setState(() => _metadata = meta);
    }
  }

  Future<void> _handleReplacePhoto() async {
    final String? newPath = await PhotoPickerBottomSheet.show(
      context,
      currentPhotoPath: _currentPath,
    );

    if (newPath == null) return; // User cancelled

    if (newPath.isEmpty) {
      // User chose to remove photo
      _handleRemovePhoto();
      return;
    }

    if (mounted) {
      setState(() {
        _currentPath = newPath;
      });
      _loadMetadata();
      widget.onPhotoUpdated?.call(newPath);
    }
  }

  Future<void> _handleRemovePhoto() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.removePhoto),
        content: Text(l10n.confirmDeletePhoto),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colorScheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.removePhoto),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final PhotoService photoService = ref.read(photoServiceProvider);
      await photoService.deletePhoto(_currentPath);
      widget.onPhotoUpdated?.call(null);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool fileExists =
        _currentPath.isNotEmpty && File(_currentPath).existsSync();

    // A full-screen photo viewer is deliberately always dark, independent
    // of the app's active theme — photos read best against black, the
    // same convention every photo-viewing app uses. Expressed as an
    // explicit dark Theme override (not raw Colors.black/white literals)
    // so it's centrally controlled through ColorScheme like every other
    // screen, rather than scattered hardcoded colors.
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(),
      ),
      child: Builder(
        builder: (BuildContext themedContext) {
          final ColorScheme colorScheme = Theme.of(themedContext).colorScheme;
          return Dialog.fullscreen(
            child: Scaffold(
              backgroundColor: colorScheme.surface,
              appBar: AppBar(
                backgroundColor: colorScheme.surface,
                iconTheme: IconThemeData(color: colorScheme.onSurface),
                title: Text(
                  widget.customerName,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
                actions: <Widget>[
                  IconButton(
                    icon: Icon(Icons.edit, color: colorScheme.onSurface),
                    tooltip: l10n.replacePhoto,
                    onPressed: _handleReplacePhoto,
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: colorScheme.error),
                    tooltip: l10n.removePhoto,
                    onPressed: _handleRemovePhoto,
                  ),
                ],
              ),
              body: Column(
                children: <Widget>[
                  Expanded(
                    child: Center(
                      child: fileExists
                          ? InteractiveViewer(
                              panEnabled: true,
                              minScale: 0.5,
                              maxScale: 4.0,
                              child: Image.file(
                                File(_currentPath),
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) =>
                                    _buildErrorWidget(l10n, colorScheme),
                              ),
                            )
                          : _buildErrorWidget(l10n, colorScheme),
                    ),
                  ),
                  if (_metadata != null) _buildMetadataFooter(colorScheme),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorWidget(AppLocalizations l10n, ColorScheme colorScheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.broken_image, size: 64, color: colorScheme.onSurfaceVariant),
        const SizedBox(height: 16),
        Text(
          l10n.photoError,
          style: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
      ],
    );
  }

  Widget _buildMetadataFooter(ColorScheme colorScheme) {
    final int kb = ((_metadata?.fileSizeBytes ?? 0) / 1024).round();
    return Container(
      color: colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Size: ${kb}KB',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.collected.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppColors.collected),
              ),
              child: const Text(
                'Offline Saved',
                style: TextStyle(color: AppColors.collected, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
