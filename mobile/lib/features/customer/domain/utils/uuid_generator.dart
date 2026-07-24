import 'dart:math';

abstract interface class UuidGenerator {
  String generate();
}

final class SecureUuidV4Generator implements UuidGenerator {
  SecureUuidV4Generator({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  @override
  String generate() {
    final List<int> bytes = List<int>.generate(
      16,
      (_) => _random.nextInt(256),
      growable: false,
    );
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final String value = bytes
        .map((int byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${value.substring(0, 8)}-'
        '${value.substring(8, 12)}-'
        '${value.substring(12, 16)}-'
        '${value.substring(16, 20)}-'
        '${value.substring(20)}';
  }
}
