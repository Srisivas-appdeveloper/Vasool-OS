import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/services/app_logger.dart';

/// Logs the resolved API base URL at startup, plus a warning whenever the
/// configuration looks wrong for the platform actually running it — the
/// single most common reason "the app can't reach the backend" (wrong host
/// for an Android emulator vs iOS simulator vs a physical device on the
/// same network) is otherwise invisible until a login attempt fails with a
/// generic connection error.
abstract final class ApiBaseUrlDiagnostics {
  static const Set<String> _loopbackHosts = <String>{'localhost', '127.0.0.1'};

  static Future<void> log(
    AppConfig config,
    AppLogger logger, {
    DeviceInfoPlugin? deviceInfoPlugin,
  }) async {
    final Uri url = config.apiBaseUrl;
    final String platform = Platform.isAndroid
        ? 'android'
        : Platform.isIOS
        ? 'ios'
        : Platform.operatingSystem;

    logger.info('Resolved API base URL', <String, Object?>{
      'url': url.toString(),
      'platform': platform,
      'environment': config.environment.name,
      'hasBackendConfigured': config.hasBackendConfigured,
    });

    if (!config.hasBackendConfigured) {
      logger.warning(
        'API_BASE_URL was never set at build time — the app is still '
        'pointed at the placeholder host "api.invalid". Every backend '
        'call will fail. Rebuild with --dart-define=API_BASE_URL=<url>.',
      );
      return;
    }

    if (!_loopbackHosts.contains(url.host)) {
      return;
    }

    if (Platform.isAndroid) {
      final bool isEmulator = await _isAndroidEmulator(deviceInfoPlugin);
      if (isEmulator) {
        logger.warning(
          'API base URL host is "${url.host}", but the Android emulator '
          'cannot reach the host machine\'s localhost directly — use '
          '10.0.2.2, or rebuild with --dart-define=USE_EMULATOR_LOOPBACK=true.',
        );
      } else {
        logger.warning(
          'API base URL host is "${url.host}", but this is a physical '
          'Android device — it cannot reach "localhost" on your '
          'development machine. Use your computer\'s LAN IP or a deployed '
          'backend URL instead.',
        );
      }
      return;
    }

    if (Platform.isIOS) {
      final bool isSimulator = await _isIosSimulator(deviceInfoPlugin);
      if (!isSimulator) {
        logger.warning(
          'API base URL host is "${url.host}", but this is a physical iOS '
          'device — it cannot reach "localhost" on your development '
          'machine. Use your computer\'s LAN IP or a deployed backend URL '
          'instead.',
        );
      }
    }
  }

  static Future<bool> _isAndroidEmulator(DeviceInfoPlugin? plugin) async {
    try {
      final AndroidDeviceInfo info = await (plugin ?? DeviceInfoPlugin())
          .androidInfo;
      return !info.isPhysicalDevice;
    } on Object {
      // Best-effort diagnostic only — never let a plugin failure here
      // affect app startup.
      return false;
    }
  }

  static Future<bool> _isIosSimulator(DeviceInfoPlugin? plugin) async {
    try {
      final IosDeviceInfo info = await (plugin ?? DeviceInfoPlugin()).iosInfo;
      return !info.isPhysicalDevice;
    } on Object {
      return false;
    }
  }
}
