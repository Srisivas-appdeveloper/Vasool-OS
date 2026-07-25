import 'package:equatable/equatable.dart';

sealed class BackupException extends Equatable implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];

  @override
  String toString() => '$runtimeType: $message';
}

final class CorruptBackupException extends BackupException {
  const CorruptBackupException([super.message = 'The backup file is corrupt or invalid JSON.']);
}

final class InvalidChecksumException extends BackupException {
  const InvalidChecksumException([super.message = 'Backup checksum validation failed. File may be tampered or incomplete.']);
}

final class UnsupportedBackupVersionException extends BackupException {
  const UnsupportedBackupVersionException([super.message = 'The backup file version is unsupported by this application version.']);
}

final class BackupRestoreFailedException extends BackupException {
  const BackupRestoreFailedException(super.message);
}
