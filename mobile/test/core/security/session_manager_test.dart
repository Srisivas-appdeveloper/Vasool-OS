import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/session_manager.dart';
import 'package:vasool_os/core/security/session_tokens.dart';
import 'package:vasool_os/core/storage/secure_storage_service.dart';

void main() {
  group('SessionManager', () {
    late _MemorySecureStorage storage;
    late SessionManager manager;

    setUp(() {
      storage = _MemorySecureStorage();
      manager = SessionManager(storage);
    });

    test('round-trips immutable session tokens', () async {
      final SessionTokens expected = SessionTokens(
        accessToken: 'access',
        refreshToken: 'refresh',
        accessTokenExpiresAt: DateTime.utc(2026, 7, 24),
        refreshTokenExpiresAt: DateTime.utc(2026, 8, 24),
        businessId: 'business-1',
      );

      await manager.save(expected);

      expect(await manager.read(), expected);
    });

    test('clears corrupted session data', () async {
      await storage.write('secure_session', 'not-json');

      expect(await manager.read(), isNull);
      expect(await storage.read('secure_session'), isNull);
    });
  });
}

final class _MemorySecureStorage implements SecureStorageService {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _values.clear();
  }

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}
