import 'dart:convert';

import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_user.dart';

abstract interface class AuthenticationLocalDataSource {
  Future<void> clear();

  Future<SessionTokens?> readTokens();

  Future<AuthUser?> readUser();

  Future<void> saveTokens(SessionTokens tokens);

  Future<void> saveUser(AuthUser user);
}

final class SecureAuthenticationLocalDataSource
    implements AuthenticationLocalDataSource {
  SecureAuthenticationLocalDataSource(this._sessionManager, this._storage);

  final SessionManager _sessionManager;
  final SecureStorageService _storage;

  @override
  Future<void> clear() async {
    await Future.wait<void>(<Future<void>>[
      _sessionManager.clear(),
      _storage.delete(AppConstants.authenticatedUserKeyName),
    ]);
  }

  @override
  Future<SessionTokens?> readTokens() => _sessionManager.read();

  @override
  Future<AuthUser?> readUser() async {
    final String? encoded = await _storage.read(
      AppConstants.authenticatedUserKeyName,
    );
    if (encoded == null) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is! Map<String, Object?>) {
        await clear();
        return null;
      }
      return AuthUser.fromJson(decoded);
    } on Object {
      await clear();
      return null;
    }
  }

  @override
  Future<void> saveTokens(SessionTokens tokens) => _sessionManager.save(tokens);

  @override
  Future<void> saveUser(AuthUser user) => _storage.write(
    AppConstants.authenticatedUserKeyName,
    jsonEncode(user.toJson()),
  );
}
