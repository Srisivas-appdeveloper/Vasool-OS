abstract interface class CertificatePinningValidator {
  bool validateServerFingerprint(String host, String fingerprint);

  List<String> getPinnedFingerprints(String host);
}

final class DefaultCertificatePinningValidator implements CertificatePinningValidator {
  DefaultCertificatePinningValidator({
    Map<String, List<String>>? pinnedHashes,
  }) : _pinnedHashes = pinnedHashes ?? const <String, List<String>>{
          'api.vasoolos.com': <String>[
            'sha256/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
            'sha256/BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=',
          ],
        };

  final Map<String, List<String>> _pinnedHashes;

  @override
  bool validateServerFingerprint(String host, String fingerprint) {
    final List<String>? hashes = _pinnedHashes[host];
    if (hashes == null || hashes.isEmpty) {
      return false;
    }
    return hashes.contains(fingerprint);
  }

  @override
  List<String> getPinnedFingerprints(String host) =>
      _pinnedHashes[host] ?? const <String>[];
}
