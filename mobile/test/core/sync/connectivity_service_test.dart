import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';

void main() {
  group('EnhancedSyncConnectivityService Mapping', () {
    test('maps empty or none to offline', () {
      final NetworkStatus status = EnhancedSyncConnectivityService.mapToStatus(<ConnectivityResult>[ConnectivityResult.none]);
      final ConnectionQuality quality = EnhancedSyncConnectivityService.mapToQuality(<ConnectivityResult>[ConnectivityResult.none]);

      expect(status, equals(NetworkStatus.offline));
      expect(quality, equals(ConnectionQuality.offline));
    });

    test('maps wifi or ethernet to online quality', () {
      final ConnectionQuality quality = EnhancedSyncConnectivityService.mapToQuality(<ConnectivityResult>[ConnectivityResult.wifi]);
      expect(quality, equals(ConnectionQuality.online));
    });

    test('maps mobile connection to meteredConnection quality', () {
      final ConnectionQuality quality = EnhancedSyncConnectivityService.mapToQuality(<ConnectivityResult>[ConnectivityResult.mobile]);
      expect(quality, equals(ConnectionQuality.meteredConnection));
    });
  });
}
