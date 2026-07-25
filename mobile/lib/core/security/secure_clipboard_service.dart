import 'dart:async';

abstract interface class SecureClipboardService {
  Future<void> copyWithAutoClear(String text, {Duration duration});

  Future<void> clear();
}

final class MockSecureClipboardService implements SecureClipboardService {
  String? _clipboardContent;
  Timer? _clearTimer;

  String? get currentContent => _clipboardContent;

  @override
  Future<void> copyWithAutoClear(
    String text, {
    Duration duration = const Duration(seconds: 30),
  }) async {
    _clipboardContent = text;
    _clearTimer?.cancel();
    _clearTimer = Timer(duration, () {
      _clipboardContent = null;
    });
  }

  @override
  Future<void> clear() async {
    _clearTimer?.cancel();
    _clipboardContent = null;
  }
}
