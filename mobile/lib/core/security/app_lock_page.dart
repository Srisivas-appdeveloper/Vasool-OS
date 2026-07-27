import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/security/biometric_service.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Shown whenever [AppLockService] reports the app as locked — after the
/// app has been backgrounded past its inactivity threshold, or after the
/// session-timeout watchdog fires. Demands the user's MPIN, or their
/// fingerprint/Face ID if enabled and available, before letting them back
/// into the app. The router's redirect keeps them here until they succeed.
class AppLockPage extends ConsumerStatefulWidget {
  const AppLockPage({super.key});

  @override
  ConsumerState<AppLockPage> createState() => _AppLockPageState();
}

class _AppLockPageState extends ConsumerState<AppLockPage> {
  final TextEditingController _pin = TextEditingController();
  Timer? _lockoutTicker;
  bool _biometricOffered = false;
  bool _submitting = false;
  String? _error;
  int _remainingLockoutSeconds = 0;

  @override
  void dispose() {
    _lockoutTicker?.cancel();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? userId = ref
        .watch(authenticationControllerProvider)
        .value
        ?.user
        .id;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.lock_outline,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Vasool OS is locked',
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Enter your MPIN to continue',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'MPIN',
                      controller: _pin,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      enabled: !_submitting && _remainingLockoutSeconds == 0,
                      errorText: _error,
                      onSubmitted: (_) => unawaited(_submitPin()),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_remainingLockoutSeconds > 0)
                      Text(
                        'Too many attempts. Try again in '
                        '$_remainingLockoutSeconds s.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      )
                    else
                      AppPrimaryButton(
                        label: _submitting ? 'Checking…' : 'Unlock',
                        onPressed: _submitting ? null : () => unawaited(_submitPin()),
                      ),
                    FutureBuilder<bool>(
                      future: userId == null
                          ? Future<bool>.value(false)
                          : ref
                                .read(biometricServiceProvider)
                                .isBiometricsEnabled(userId),
                      builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
                        if (snapshot.data != true) {
                          return const SizedBox.shrink();
                        }
                        if (!_biometricOffered) {
                          _biometricOffered = true;
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => unawaited(_tryBiometrics(auto: true)),
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: TextButton.icon(
                            onPressed: _submitting
                                ? null
                                : () => unawaited(_tryBiometrics(auto: false)),
                            icon: const Icon(Icons.fingerprint),
                            label: const Text('Use fingerprint / Face ID'),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextButton(
                      onPressed: _submitting ? null : _confirmLogout,
                      child: const Text('Log out instead'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: 'Log out?',
      message: "You'll need to sign in again to use Vasool OS.",
      confirmLabel: 'Log out',
      cancelLabel: 'Cancel',
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(authenticationControllerProvider.notifier).logout();
  }

  Future<void> _submitPin() async {
    final String pin = _pin.text.trim();
    if (pin.length != 4) {
      setState(() => _error = 'Enter your 4-digit MPIN');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final bool valid = await ref
        .read(appLockServiceProvider)
        .verifyPin(pin);
    if (!mounted) return;
    if (valid) {
      _pin.clear();
      setState(() => _submitting = false);
      return;
    }
    _pin.clear();
    await _refreshLockoutState();
    setState(() {
      _submitting = false;
      _error = _remainingLockoutSeconds > 0 ? null : 'Incorrect MPIN';
    });
  }

  Future<void> _tryBiometrics({required bool auto}) async {
    final BiometricService biometrics = ref.read(biometricServiceProvider);
    if (!await biometrics.isBiometricsAvailable()) {
      if (!auto && mounted) {
        setState(() => _error = 'Biometrics are not available on this device');
      }
      return;
    }
    final bool unlocked = await ref
        .read(appLockServiceProvider)
        .unlockWithBiometrics();
    if (!mounted || unlocked) return;
    if (!auto) {
      setState(() => _error = 'Biometric authentication failed');
    }
  }

  Future<void> _refreshLockoutState() async {
    final int remaining = await _readRemainingLockoutSeconds();
    if (!mounted) return;
    setState(() => _remainingLockoutSeconds = remaining);
    _lockoutTicker?.cancel();
    if (remaining > 0) {
      _lockoutTicker = Timer.periodic(const Duration(seconds: 1), (_) async {
        final int current = await _readRemainingLockoutSeconds();
        if (!mounted) return;
        setState(() => _remainingLockoutSeconds = current);
        if (current == 0) {
          _lockoutTicker?.cancel();
        }
      });
    }
  }

  Future<int> _readRemainingLockoutSeconds() async {
    final service = ref.read(appLockServiceProvider);
    final bool lockedOut = await service.isLockedOut();
    return lockedOut ? service.remainingLockoutSeconds : 0;
  }
}
