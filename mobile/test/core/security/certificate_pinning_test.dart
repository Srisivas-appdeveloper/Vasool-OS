import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/security/certificate_pinning.dart';

void main() {
  group('DefaultCertificatePinningValidator Fingerprint Check', () {
    final validator = DefaultCertificatePinningValidator();

    test('validates correct pinned server hash', () {
      final isValid = validator.validateServerFingerprint(
        'api.vasoolos.com',
        'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
      );
      expect(isValid, isTrue);
    });

    test('rejects unpinned or spoofed server hash', () {
      final isValid = validator.validateServerFingerprint(
        'api.vasoolos.com',
        'sha256/MALICIOUS_HASH_ATTACK=',
      );
      expect(isValid, isFalse);
    });

    test('returns pinned hashes list for target domain', () {
      final fingerprints = validator.getPinnedFingerprints('api.vasoolos.com');
      expect(fingerprints.length, equals(2));
    });
  });
}
