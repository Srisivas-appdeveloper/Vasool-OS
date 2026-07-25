import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/idempotency.dart';

void main() {
  group('IdempotencyKeyGenerator UUID v4', () {
    test('generates valid UUID v4 string format', () {
      final key1 = IdempotencyKeyGenerator.generate();
      final key2 = IdempotencyKeyGenerator.generate();

      expect(key1.length, equals(36));
      expect(key2.length, equals(36));
      expect(key1, isNot(equals(key2)));
      expect(key1, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    });
  });
}
