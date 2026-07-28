import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vasool_os/core/models/photo_metadata.dart';
import 'package:vasool_os/shared/design_system/tokens/app_tokens.dart';

abstract interface class PhotoService {
  Future<String?> captureFromCamera({
    CameraDevice preferredCamera = CameraDevice.rear,
  });

  Future<String?> pickFromGallery();

  Future<String?> cropImage(String sourcePath, {bool isSquare = true});

  Future<String?> compressAndStoreImage(
    String rawPath, {
    String? customFileName,
  });

  Future<bool> validateImage(String path);

  Future<void> deletePhoto(String path);

  Future<String> getPermanentPhotoPath(String fileName);

  Future<PhotoMetadata?> getPhotoMetadata(String path);
}

final class ProductionPhotoService implements PhotoService {
  ProductionPhotoService({
    ImagePicker? picker,
    ImageCropper? cropper,
  })  : _picker = picker ?? ImagePicker(),
        _cropper = cropper ?? ImageCropper();

  final ImagePicker _picker;
  final ImageCropper _cropper;

  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const List<String> supportedExtensions = <String>[
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  ];

  @override
  Future<String?> captureFromCamera({
    CameraDevice preferredCamera = CameraDevice.rear,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: preferredCamera,
        imageQuality: 90,
      );
      return image?.path;
    } catch (e) {
      debugPrint('Error capturing photo from camera: $e');
      return null;
    }
  }

  @override
  Future<String?> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      return image?.path;
    } catch (e) {
      debugPrint('Error picking photo from gallery: $e');
      return null;
    }
  }

  @override
  Future<String?> cropImage(String sourcePath, {bool isSquare = true}) async {
    try {
      final CroppedFile? cropped = await _cropper.cropImage(
        sourcePath: sourcePath,
        aspectRatio: isSquare ? const CropAspectRatio(ratioX: 1, ratioY: 1) : null,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Photo',
            // This configures a native Android system screen (image_cropper's
            // own UI), not a Flutter widget — there's no BuildContext/Theme
            // available here to pull a ColorScheme from. `toolbarColor` uses
            // the app's brand color directly; `toolbarWidgetColor` stays
            // white since that always contrasts against it, regardless of
            // the app's own light/dark theme (this native screen isn't
            // itself theme-aware).
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: isSquare
                ? CropAspectRatioPreset.square
                : CropAspectRatioPreset.original,
            lockAspectRatio: isSquare,
          ),
          IOSUiSettings(
            title: 'Crop Photo',
            aspectRatioLockEnabled: isSquare,
          ),
        ],
      );
      return cropped?.path ?? sourcePath;
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return sourcePath;
    }
  }

  @override
  Future<String?> compressAndStoreImage(
    String rawPath, {
    String? customFileName,
  }) async {
    final bool valid = await validateImage(rawPath);
    if (!valid) return null;

    try {
      final Directory appDocDir = await getApplicationDocumentsDirectory();
      final Directory photosDir = Directory('${appDocDir.path}/customer_photos');
      if (!await photosDir.exists()) {
        await photosDir.create(recursive: true);
      }

      final String name = customFileName ??
          'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String targetPath = '${photosDir.path}/$name';

      // Compress using flutter_image_compress
      XFile? compressed;
      try {
        compressed = await FlutterImageCompress.compressAndGetFile(
          rawPath,
          targetPath,
          quality: 80,
          minWidth: 1024,
          minHeight: 1024,
          format: CompressFormat.jpeg,
        );
      } catch (e) {
        debugPrint('Image compression plugin error, falling back to direct copy: $e');
      }

      if (compressed != null && await File(compressed.path).exists()) {
        return compressed.path;
      } else {
        // Fallback: Copy raw file directly to permanent storage directory
        final File rawFile = File(rawPath);
        if (await rawFile.exists()) {
          final File savedFile = await rawFile.copy(targetPath);
          return savedFile.path;
        }
      }
    } catch (e) {
      debugPrint('Error storing compressed image: $e');
    }
    return null;
  }

  @override
  Future<bool> validateImage(String path) async {
    if (path.isEmpty) return false;

    final String lower = path.toLowerCase();
    final bool hasValidExtension =
        supportedExtensions.any((ext) => lower.endsWith(ext));
    if (!hasValidExtension) return false;

    final File file = File(path);
    if (await file.exists()) {
      final int size = await file.length();
      if (size > maxFileSizeBytes) return false;
    }
    return true;
  }

  @override
  Future<void> deletePhoto(String path) async {
    if (path.isEmpty) return;
    try {
      final File file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting photo at $path: $e');
    }
  }

  @override
  Future<String> getPermanentPhotoPath(String fileName) async {
    final Directory appDocDir = await getApplicationDocumentsDirectory();
    return '${appDocDir.path}/customer_photos/$fileName';
  }

  @override
  Future<PhotoMetadata?> getPhotoMetadata(String path) async {
    final File file = File(path);
    if (!await file.exists()) return null;

    final int size = await file.length();
    final DateTime modified = await file.lastModified();

    return PhotoMetadata(
      localPath: path,
      fileSizeBytes: size,
      capturedAt: modified,
      uploadStatus: PhotoUploadStatus.pending,
      syncStatus: PhotoSyncStatus.pending,
    );
  }
}

final class MockPhotoService implements PhotoService {
  MockPhotoService({
    String? mockCameraPath,
    String? mockGalleryPath,
    this.shouldFailValidation = false,
  })  : _mockCameraPath = mockCameraPath ?? '/mock/storage/camera_photo.jpg',
        _mockGalleryPath = mockGalleryPath ?? '/mock/storage/gallery_photo.png';

  final String _mockCameraPath;
  final String _mockGalleryPath;
  final bool shouldFailValidation;

  static const int maxFileSizeBytes = 10 * 1024 * 1024;
  static const List<String> supportedExtensions = <String>[
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  ];

  @override
  Future<String?> captureFromCamera({
    CameraDevice preferredCamera = CameraDevice.rear,
  }) async {
    return _mockCameraPath;
  }

  @override
  Future<String?> pickFromGallery() async {
    return _mockGalleryPath;
  }

  @override
  Future<String?> cropImage(String sourcePath, {bool isSquare = true}) async {
    return sourcePath.contains('_cropped')
        ? sourcePath
        : '${sourcePath.split('.').first}_cropped.${sourcePath.split('.').last}';
  }

  @override
  Future<String?> compressAndStoreImage(
    String rawPath, {
    String? customFileName,
  }) async {
    final bool valid = await validateImage(rawPath);
    if (!valid) return null;
    return rawPath.endsWith('_compressed.jpg')
        ? rawPath
        : '${rawPath.split('.').first}_compressed.jpg';
  }

  @override
  Future<bool> validateImage(String path) async {
    if (shouldFailValidation) return false;

    final String lower = path.toLowerCase();
    final bool hasValidExtension =
        supportedExtensions.any((ext) => lower.endsWith(ext));
    if (!hasValidExtension) return false;

    final File file = File(path);
    if (await file.exists()) {
      final int size = await file.length();
      if (size > maxFileSizeBytes) return false;
    }
    return true;
  }

  @override
  Future<void> deletePhoto(String path) async {
    final File file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<String> getPermanentPhotoPath(String fileName) async {
    return '/app/documents/customer_photos/$fileName';
  }

  @override
  Future<PhotoMetadata?> getPhotoMetadata(String path) async {
    return PhotoMetadata(
      localPath: path,
      fileSizeBytes: 1024 * 100,
      capturedAt: DateTime.now(),
      uploadStatus: PhotoUploadStatus.pending,
      syncStatus: PhotoSyncStatus.pending,
    );
  }
}
