import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/permissions/app_permissions_manager.dart';

void main() {
  group('MockAppPermissionsManager Runtime Permissions', () {
    test('returns correct permission rationale strings', () {
      final manager = MockAppPermissionsManager();
      expect(manager.getRationale(AppPermission.camera), contains('Camera permission'));
      expect(manager.getRationale(AppPermission.biometrics), contains('Biometric permission'));
    });

    test('requests and updates permission status', () async {
      final manager = MockAppPermissionsManager(
        initialStatuses: <AppPermission, AppPermissionStatus>{
          AppPermission.camera: AppPermissionStatus.denied,
        },
      );

      var status = await manager.checkPermission(AppPermission.camera);
      expect(status, equals(AppPermissionStatus.denied));

      status = await manager.requestPermission(AppPermission.camera);
      expect(status, equals(AppPermissionStatus.granted));
    });
  });
}
