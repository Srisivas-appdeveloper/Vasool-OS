import 'package:equatable/equatable.dart';

enum PhotoUploadStatus {
  pending,
  uploading,
  uploaded,
  failed,
}

enum PhotoSyncStatus {
  pending,
  synced,
}

final class PhotoMetadata extends Equatable {
  const PhotoMetadata({
    required this.localPath,
    required this.fileSizeBytes,
    required this.capturedAt,
    this.thumbnailPath,
    this.remoteUrl,
    this.uploadStatus = PhotoUploadStatus.pending,
    this.syncStatus = PhotoSyncStatus.pending,
    this.lastError,
  });

  factory PhotoMetadata.fromJson(Map<String, dynamic> json) => PhotoMetadata(
        localPath: json['localPath'] as String,
        thumbnailPath: json['thumbnailPath'] as String?,
        remoteUrl: json['remoteUrl'] as String?,
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
        capturedAt: DateTime.tryParse(json['capturedAt'] as String? ?? '') ??
            DateTime.now(),
        uploadStatus: PhotoUploadStatus.values.firstWhere(
          (e) => e.name == json['uploadStatus'],
          orElse: () => PhotoUploadStatus.pending,
        ),
        syncStatus: PhotoSyncStatus.values.firstWhere(
          (e) => e.name == json['syncStatus'],
          orElse: () => PhotoSyncStatus.pending,
        ),
        lastError: json['lastError'] as String?,
      );

  final String localPath;
  final String? thumbnailPath;
  final String? remoteUrl;
  final int fileSizeBytes;
  final DateTime capturedAt;
  final PhotoUploadStatus uploadStatus;
  final PhotoSyncStatus syncStatus;
  final String? lastError;

  bool get isUploaded => uploadStatus == PhotoUploadStatus.uploaded;
  bool get isPendingUpload => uploadStatus == PhotoUploadStatus.pending;

  PhotoMetadata copyWith({
    String? localPath,
    String? thumbnailPath,
    String? remoteUrl,
    int? fileSizeBytes,
    DateTime? capturedAt,
    PhotoUploadStatus? uploadStatus,
    PhotoSyncStatus? syncStatus,
    String? lastError,
  }) {
    return PhotoMetadata(
      localPath: localPath ?? this.localPath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      capturedAt: capturedAt ?? this.capturedAt,
      uploadStatus: uploadStatus ?? this.uploadStatus,
      syncStatus: syncStatus ?? this.syncStatus,
      lastError: lastError ?? this.lastError,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'localPath': localPath,
        'thumbnailPath': thumbnailPath,
        'remoteUrl': remoteUrl,
        'fileSizeBytes': fileSizeBytes,
        'capturedAt': capturedAt.toIso8601String(),
        'uploadStatus': uploadStatus.name,
        'syncStatus': syncStatus.name,
        'lastError': lastError,
      };

  @override
  List<Object?> get props => <Object?>[
        localPath,
        thumbnailPath,
        remoteUrl,
        fileSizeBytes,
        capturedAt,
        uploadStatus,
        syncStatus,
        lastError,
      ];
}
