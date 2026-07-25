import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/audit/audit_logger.dart';
import 'package:vasool_os/core/permissions/app_permissions_manager.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/security/app_lock_service.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/certificate_pinning.dart';
import 'package:vasool_os/core/security/device_integrity_service.dart';
import 'package:vasool_os/core/security/mpin_service.dart';
import 'package:vasool_os/core/security/screen_security_service.dart';
import 'package:vasool_os/core/security/secure_clipboard_service.dart';
import 'package:vasool_os/core/security/session_timeout_service.dart';
import 'package:vasool_os/core/services/photo_service.dart';

final Provider<BiometricService> biometricServiceProvider =
    Provider<BiometricService>((Ref ref) {
  return DefaultBiometricService(
    secureStorage: ref.watch(secureStorageProvider),
  );
});

final Provider<MpinService> mpinServiceProvider =
    Provider<MpinService>((Ref ref) {
  return DefaultMpinService(ref.watch(secureStorageProvider));
});

final Provider<PhotoService> photoServiceProvider =
    Provider<PhotoService>((Ref ref) {
  return ProductionPhotoService();
});

final Provider<AppLockService> appLockServiceProvider =
    Provider<AppLockService>((Ref ref) {
  return DefaultAppLockService(
    biometricService: ref.watch(biometricServiceProvider),
    mpinService: ref.watch(mpinServiceProvider),
  );
});

final Provider<SessionTimeoutService> sessionTimeoutServiceProvider =
    Provider<SessionTimeoutService>((Ref ref) {
  return DefaultSessionTimeoutService();
});

final Provider<SecureClipboardService> secureClipboardServiceProvider =
    Provider<SecureClipboardService>((Ref ref) {
  return MockSecureClipboardService();
});

final Provider<DeviceIntegrityService> deviceIntegrityServiceProvider =
    Provider<DeviceIntegrityService>((Ref ref) {
  return MockDeviceIntegrityService();
});

final Provider<ScreenSecurityService> screenSecurityServiceProvider =
    Provider<ScreenSecurityService>((Ref ref) {
  return MockScreenSecurityService();
});

final Provider<CertificatePinningValidator> certificatePinningValidatorProvider =
    Provider<CertificatePinningValidator>((Ref ref) {
  return DefaultCertificatePinningValidator();
});

final Provider<AppPermissionsManager> appPermissionsManagerProvider =
    Provider<AppPermissionsManager>((Ref ref) {
  return MockAppPermissionsManager();
});

final Provider<AuditLogger> auditLoggerProvider =
    Provider<AuditLogger>((Ref ref) {
  final Box<Object?> box = Hive.box<Object?>('audit_logs');
  return HiveAuditLogger(box);
});
