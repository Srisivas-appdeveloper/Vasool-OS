import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/secure_clipboard_service.dart';

void main() {
  group('MockSecureClipboardService Auto-Clear', () {
    test('copies content and auto-cleans after specified duration', () async {
      final service = MockSecureClipboardService();

      await service.copyWithAutoClear('Sensitive PII', duration: const Duration(milliseconds: 50));
      expect(service.currentContent, equals('Sensitive PII'));

      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(service.currentContent, isNull);
    });

    test('manual clear resets content immediately', () async {
      final service = MockSecureClipboardService();
      await service.copyWithAutoClear('Secret Token');
      expect(service.currentContent, equals('Secret Token'));

      await service.clear();
      expect(service.currentContent, isNull);
    });
  });
}
