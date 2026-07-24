import 'dart:io';

abstract interface class CertificateContextFactory {
  Future<SecurityContext> create();
}

final class SystemCertificateContextFactory
    implements CertificateContextFactory {
  const SystemCertificateContextFactory();

  @override
  Future<SecurityContext> create() async =>
      SecurityContext(withTrustedRoots: true);
}

final class PinnedCertificateContextFactory
    implements CertificateContextFactory {
  const PinnedCertificateContextFactory(this.trustedCertificates);

  final List<List<int>> trustedCertificates;

  @override
  Future<SecurityContext> create() async {
    if (trustedCertificates.isEmpty) {
      throw StateError(
        'Certificate pinning requires at least one certificate.',
      );
    }
    final SecurityContext context = SecurityContext();
    for (final List<int> certificate in trustedCertificates) {
      context.setTrustedCertificatesBytes(certificate);
    }
    return context;
  }
}
