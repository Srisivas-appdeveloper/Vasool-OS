abstract interface class DeviceIntegrityService {
  Future<bool> isRootedOrJailbroken();

  Future<bool> isDeveloperModeEnabled();
}

final class MockDeviceIntegrityService implements DeviceIntegrityService {
  MockDeviceIntegrityService({
    this.isRooted = false,
    this.isDeveloperMode = false,
  });

  final bool isRooted;
  final bool isDeveloperMode;

  @override
  Future<bool> isRootedOrJailbroken() async => isRooted;

  @override
  Future<bool> isDeveloperModeEnabled() async => isDeveloperMode;
}
