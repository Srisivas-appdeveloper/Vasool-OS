import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/mpin_service.dart';

abstract interface class AppLockService {
  Future<bool> isAppLocked();

  Future<bool> isPinSet();

  Future<void> setPin(String pin);

  Future<bool> verifyPin(String pin);

  Future<bool> unlockWithBiometrics();

  Future<void> lockApp();

  Future<bool> isLockedOut();

  int get remainingLockoutSeconds;

  void onAppLifecycleStateChanged(AppLifecycleState state);
}

final class DefaultAppLockService extends WidgetsBindingObserver implements AppLockService {
  DefaultAppLockService({
    required this.biometricService,
    required this.mpinService,
    this.inactivityLockThreshold = const Duration(seconds: 30),
  }) {
    WidgetsBinding.instance.addObserver(this);
  }

  final BiometricService biometricService;
  final MpinService mpinService;
  final Duration inactivityLockThreshold;

  bool _isLocked = false;
  DateTime? _pausedAt;

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    onAppLifecycleStateChanged(state);
  }

  @override
  void onAppLifecycleStateChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        _pausedAt = DateTime.now().toUtc();
      case AppLifecycleState.resumed:
        if (_pausedAt != null) {
          final Duration spent = DateTime.now().toUtc().difference(_pausedAt!);
          if (spent >= inactivityLockThreshold) {
            unawaited(lockApp());
          }
        }
        _pausedAt = null;
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Future<bool> isAppLocked() async => _isLocked;

  @override
  Future<bool> isPinSet() => mpinService.isMpinSet();

  @override
  Future<void> setPin(String pin) async {
    await mpinService.createMpin(pin);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final bool valid = await mpinService.validateMpin(pin);
    if (valid) {
      _isLocked = false;
    }
    return valid;
  }

  @override
  Future<bool> unlockWithBiometrics() async {
    if (await isLockedOut()) return false;

    final authenticated = await biometricService.authenticateWithBiometrics(
      reason: 'Unlock Vasool OS',
    );
    if (authenticated) {
      _isLocked = false;
    }
    return authenticated;
  }

  @override
  Future<void> lockApp() async {
    if (await isPinSet()) {
      _isLocked = true;
    }
  }

  @override
  Future<bool> isLockedOut() => mpinService.isLockedOut();

  @override
  int get remainingLockoutSeconds => mpinService.remainingLockoutSeconds;
}
