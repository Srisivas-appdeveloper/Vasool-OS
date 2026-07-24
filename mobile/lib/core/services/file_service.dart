import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract interface class FileService {
  Future<File> writeAtomically({
    required String relativePath,
    required List<int> bytes,
  });

  Future<List<int>?> read(String relativePath);
}

final class AppFileService implements FileService {
  @override
  Future<List<int>?> read(String relativePath) async {
    final File file = await _resolve(relativePath);
    return file.existsSync() ? file.readAsBytes() : null;
  }

  @override
  Future<File> writeAtomically({
    required String relativePath,
    required List<int> bytes,
  }) async {
    final File target = await _resolve(relativePath);
    await target.parent.create(recursive: true);
    final File temporary = File('${target.path}.tmp');
    await temporary.writeAsBytes(bytes, flush: true);
    if (target.existsSync()) {
      await target.delete();
    }
    return temporary.rename(target.path);
  }

  Future<File> _resolve(String relativePath) async {
    if (relativePath.startsWith('/') || relativePath.contains('..')) {
      throw ArgumentError.value(relativePath, 'relativePath');
    }
    final Directory root = await getApplicationDocumentsDirectory();
    return File('${root.path}/$relativePath');
  }
}
