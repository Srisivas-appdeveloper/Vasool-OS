import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/models/photo_metadata.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/services/photo_service.dart';
import 'package:vasool_os/features/customer/presentation/widgets/photo_picker_bottom_sheet.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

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
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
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

    return Dialog.fullscreen(
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            widget.customerName,
            style: const TextStyle(color: Colors.white),
          ),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: l10n.replacePhoto,
              onPressed: _handleReplacePhoto,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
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
                              _buildErrorWidget(l10n),
                        ),
                      )
                    : _buildErrorWidget(l10n),
              ),
            ),
            if (_metadata != null) _buildMetadataFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Icon(Icons.broken_image, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(
          l10n.photoError,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildMetadataFooter(BuildContext context) {
    final int kb = ((_metadata?.fileSizeBytes ?? 0) / 1024).round();
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Size: ${kb}KB',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.green),
              ),
              child: const Text(
                'Offline Saved',
                style: TextStyle(color: Colors.green, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
