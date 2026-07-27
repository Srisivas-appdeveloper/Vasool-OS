import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/mpin_service.dart';

abstract interface class AppLockService {
  Future<bool> isAppLocked();

  /// Synchronous read of the current lock flag, for use in places (like a
  /// router redirect) that can't await. Mirrors [isAppLocked].
  bool get isLockedSync;

  /// Fires whenever the lock flag changes, so UI (e.g. GoRouter's
  /// `refreshListenable`) can react without polling.
  ValueListenable<bool> get lockedListenable;

  Future<bool> isPinSet();

  Future<void> setPin(String pin);

  Future<bool> verifyPin(String pin);

  Future<bool> unlockWithBiometrics();

  Future<void> lockApp();

  Future<bool> isLockedOut();

  int get remainingLockoutSeconds;

  void onAppLifecycleStateChanged(AppLifecycleState state);
}

/// PIN/biometrics are per-user (see [MpinService]/[BiometricService]), so
/// this service resolves whichever user is currently logged in via
/// [currentUserId] on every call rather than being constructed for one
/// fixed user — the same [DefaultAppLockService] instance stays correct
/// across logout/login on a shared device.
final class DefaultAppLockService extends WidgetsBindingObserver implements AppLockService {
  DefaultAppLockService({
    required this.biometricService,
    required this.mpinService,
    required this.currentUserId,
    this.inactivityLockThreshold = const Duration(seconds: 30),
  }) {
    WidgetsBinding.instance.addObserver(this);
  }

  final BiometricService biometricService;
  final MpinService mpinService;
  final String? Function() currentUserId;
  final Duration inactivityLockThreshold;

  final ValueNotifier<bool> _lockedNotifier = ValueNotifier<bool>(false);
  bool _isLocked = false;
  DateTime? _pausedAt;

  @override
  ValueListenable<bool> get lockedListenable => _lockedNotifier;

  @override
  bool get isLockedSync => _isLocked;

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lockedNotifier.dispose();
  }

  void _setLocked(bool locked) {
    _isLocked = locked;
    _lockedNotifier.value = locked;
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
        // The full backgrounding round trip fires `inactive` twice: once
        // leaving `resumed` (resumed -> inactive -> hidden -> paused) and
        // again on the way back (paused -> hidden -> inactive -> resumed).
        // Only the first should start the clock, so this doesn't overwrite
        // an in-progress pause with a fresh "just now" timestamp taken
        // moments before resume.
        _pausedAt ??= DateTime.now().toUtc();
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
  Future<bool> isPinSet() async {
    final String? userId = currentUserId();
    if (userId == null) return false;
    return mpinService.isMpinSet(userId);
  }

  @override
  Future<void> setPin(String pin) async {
    final String? userId = currentUserId();
    if (userId == null) return;
    await mpinService.createMpin(userId, pin);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final String? userId = currentUserId();
    if (userId == null) return false;
    final bool valid = await mpinService.validateMpin(userId, pin);
    if (valid) {
      _setLocked(false);
    }
    return valid;
  }

  @override
  Future<bool> unlockWithBiometrics() async {
    final String? userId = currentUserId();
    if (userId == null) return false;
    if (await isLockedOut()) return false;

    final authenticated = await biometricService.authenticateWithBiometrics(
      userId: userId,
      reason: 'Unlock Vasool OS',
    );
    if (authenticated) {
      _setLocked(false);
    }
    return authenticated;
  }

  @override
  Future<void> lockApp() async {
    if (await isPinSet()) {
      _setLocked(true);
    }
  }

  @override
  Future<bool> isLockedOut() async {
    final String? userId = currentUserId();
    if (userId == null) return false;
    return mpinService.isLockedOut(userId);
  }

  @override
  int get remainingLockoutSeconds {
    final String? userId = currentUserId();
    if (userId == null) return 0;
    return mpinService.remainingLockoutSeconds(userId);
  }
}
