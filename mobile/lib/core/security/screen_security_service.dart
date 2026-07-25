abstract interface class ScreenSecurityService {
  Future<void> enableSecureScreen();

  Future<void> disableSecureScreen();

  bool get isSecureScreenEnabled;
}

final class MockScreenSecurityService implements ScreenSecurityService {
  bool _enabled = false;

  @override
  Future<void> enableSecureScreen() async {
    _enabled = true;
  }

  @override
  Future<void> disableSecureScreen() async {
    _enabled = false;
  }

  @override
  bool get isSecureScreenEnabled => _enabled;
}
