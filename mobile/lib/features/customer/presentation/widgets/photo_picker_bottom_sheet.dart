import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/services/permission_service.dart';
import 'package:vasool_os/core/services/photo_service.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class PhotoPickerBottomSheet extends ConsumerStatefulWidget {
  const PhotoPickerBottomSheet({
    this.currentPhotoPath,
    super.key,
  });

  final String? currentPhotoPath;

  static Future<String?> show(
    BuildContext context, {
    String? currentPhotoPath,
  }) {
    return showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.md)),
      ),
      builder: (BuildContext ctx) => PhotoPickerBottomSheet(
        currentPhotoPath: currentPhotoPath,
      ),
    );
  }

  @override
  ConsumerState<PhotoPickerBottomSheet> createState() =>
      _PhotoPickerBottomSheetState();
}

class _PhotoPickerBottomSheetState
    extends ConsumerState<PhotoPickerBottomSheet> {
  bool _isLoading = false;

  Future<void> _handleCameraPick(CameraDevice cameraDevice) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PermissionService permissionService =
        ref.read(permissionServiceProvider);
    final PhotoService photoService = ref.read(photoServiceProvider);

    final AppPermissionStatus status =
        await permissionService.request(AppPermission.camera);

    if (!mounted) return;

    if (status != AppPermissionStatus.granted) {
      _showPermissionDialog(
        title: l10n.cameraPermissionRequired,
        message: l10n.permissionRationale,
        isPermanent: status == AppPermissionStatus.permanentlyDenied,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String? captured = await photoService.captureFromCamera(
        preferredCamera: cameraDevice,
      );
      if (captured == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final String? cropped = await photoService.cropImage(
        captured,
        isSquare: true,
      );
      if (cropped == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final String? compressedAndStored =
          await photoService.compressAndStoreImage(cropped);

      if (mounted) {
        Navigator.of(context).pop(compressedAndStored ?? cropped);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoError)),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGalleryPick() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PermissionService permissionService =
        ref.read(permissionServiceProvider);
    final PhotoService photoService = ref.read(photoServiceProvider);

    final AppPermissionStatus status =
        await permissionService.request(AppPermission.photos);

    if (!mounted) return;

    // Allow `limited` on iOS — user granted partial library access
    final bool canProceed = status == AppPermissionStatus.granted ||
        status == AppPermissionStatus.limited;

    if (!canProceed) {
      _showPermissionDialog(
        title: l10n.photoPermissionRequired,
        message: l10n.permissionRationale,
        isPermanent: status == AppPermissionStatus.permanentlyDenied,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final String? picked = await photoService.pickFromGallery();
      if (picked == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final String? cropped = await photoService.cropImage(
        picked,
        isSquare: true,
      );
      if (cropped == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final String? compressedAndStored =
          await photoService.compressAndStoreImage(cropped);

      if (mounted) {
        Navigator.of(context).pop(compressedAndStored ?? cropped);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoError)),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _showPermissionDialog({
    required String title,
    required String message,
    bool isPermanent = false,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PermissionService permissionService =
        ref.read(permissionServiceProvider);

    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(title),
        content: Text(
          isPermanent
              ? '${l10n.permissionDenied} ${l10n.openSettings}'
              : message,
        ),
        actions: <Widget>[
          TextButton(
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          if (isPermanent)
            FilledButton(
              child: Text(l10n.openSettings),
              onPressed: () {
                Navigator.of(ctx).pop();
                permissionService.openSettings();
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasExistingPhoto =
        widget.currentPhotoPath != null && widget.currentPhotoPath!.isNotEmpty;

    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.syncing),
          ],
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.cameraRear),
              onTap: () => _handleCameraPick(CameraDevice.rear),
            ),
            ListTile(
              leading: const Icon(Icons.linked_camera_outlined),
              title: Text(l10n.cameraFront),
              onTap: () => _handleCameraPick(CameraDevice.front),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: _handleGalleryPick,
            ),
            if (hasExistingPhoto) ...<Widget>[
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  l10n.removePhoto,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
                onTap: () async {
                  final PhotoService photoService =
                      ref.read(photoServiceProvider);
                  await photoService.deletePhoto(widget.currentPhotoPath!);
                  if (context.mounted) {
                    Navigator.of(context).pop('');
                  }
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
