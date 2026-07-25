import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vasool_os/core/models/photo_metadata.dart';
import 'package:vasool_os/core/services/photo_service.dart';

void main() {
  group('MockPhotoService Camera & Gallery Photo Validation', () {
    late MockPhotoService photoService;

    setUp(() {
      photoService = MockPhotoService();
    });

    test('captures photo from camera and returns mock path', () async {
      final path = await photoService.captureFromCamera();
      expect(path, isNotNull);
      expect(path, contains('camera_photo.jpg'));
    });

    test('captures photo with front or rear camera preference', () async {
      final rearPath = await photoService.captureFromCamera(
        preferredCamera: CameraDevice.rear,
      );
      final frontPath = await photoService.captureFromCamera(
        preferredCamera: CameraDevice.front,
      );
      expect(rearPath, isNotNull);
      expect(frontPath, isNotNull);
    });

    test('picks photo from gallery and returns mock path', () async {
      final path = await photoService.pickFromGallery();
      expect(path, isNotNull);
      expect(path, contains('gallery_photo.png'));
    });

    test('validates supported extensions and rejects unsupported formats', () async {
      final validJpg = await photoService.validateImage('/storage/photo.jpg');
      final validPng = await photoService.validateImage('/storage/photo.png');
      final validWebp = await photoService.validateImage('/storage/photo.webp');
      final invalidTxt = await photoService.validateImage('/storage/document.txt');
      final emptyPath = await photoService.validateImage('');

      expect(validJpg, isTrue);
      expect(validPng, isTrue);
      expect(validWebp, isTrue);
      expect(invalidTxt, isFalse);
      expect(emptyPath, isFalse);
    });

    test('compresses and returns compressed path', () async {
      final compressed = await photoService.compressAndStoreImage('/storage/photo.jpg');
      expect(compressed, isNotNull);
      expect(compressed, contains('_compressed.jpg'));
    });

    test('crops image path', () async {
      final cropped = await photoService.cropImage('/storage/photo.jpg', isSquare: true);
      expect(cropped, isNotNull);
      expect(cropped, contains('_cropped'));
    });

    test('fetches photo metadata', () async {
      final meta = await photoService.getPhotoMetadata('/storage/photo.jpg');
      expect(meta, isNotNull);
      expect(meta?.localPath, equals('/storage/photo.jpg'));
      expect(meta?.uploadStatus, equals(PhotoUploadStatus.pending));
      expect(meta?.syncStatus, equals(PhotoSyncStatus.pending));
    });
  });

  group('ProductionPhotoService Validation & Metadata Tests', () {
    late ProductionPhotoService service;

    setUp(() {
      service = ProductionPhotoService();
    });

    test('validates image file extensions', () async {
      expect(await service.validateImage('test.jpg'), isTrue);
      expect(await service.validateImage('test.jpeg'), isTrue);
      expect(await service.validateImage('test.png'), isTrue);
      expect(await service.validateImage('test.webp'), isTrue);
      expect(await service.validateImage('test.pdf'), isFalse);
      expect(await service.validateImage(''), isFalse);
    });

    test('deletes photo file if it exists without throwing error', () async {
      final tempFile = File('${Directory.systemTemp.path}/test_delete_photo.jpg');
      await tempFile.writeAsString('test photo data');
      expect(await tempFile.exists(), isTrue);

      await service.deletePhoto(tempFile.path);
      expect(await tempFile.exists(), isFalse);
    });
  });
}
