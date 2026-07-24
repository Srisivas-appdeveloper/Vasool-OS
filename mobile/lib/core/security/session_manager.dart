import 'dart:convert';

import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

final class SessionManager {
  SessionManager(this._secureStorage);

  final SecureStorageService _secureStorage;

  Future<void> clear() => _secureStorage.delete(AppConstants.sessionKeyName);

  Future<SessionTokens?> read() async {
    final String? encoded = await _secureStorage.read(
      AppConstants.sessionKeyName,
    );
    if (encoded == null) {
      return null;
    }
    try {
      final Object? json = jsonDecode(encoded);
      if (json is! Map<String, Object?>) {
        await clear();
        return null;
      }
      return SessionTokens.fromJson(json);
    } on FormatException {
      await clear();
      return null;
    }
  }

  Future<void> save(SessionTokens session) => _secureStorage.write(
    AppConstants.sessionKeyName,
    jsonEncode(session.toJson()),
  );
}
