import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/security/app_lock_service.dart';

/// Mirrors the app-lock slice of the real redirect logic in
/// lib/core/router/app_router.dart: when [AppLockService.isLockedSync] is
/// true, every route except the lock route itself redirects there, and the
/// lock route redirects away once unlocked. The full router isn't
/// exercised here because AuthenticationController is a `final` class that
/// can't be swapped for a test double; this isolates the lock behavior the
/// same way the reports/dashboard navigation tests isolate their own slice.
GoRouter _buildRouter(_FakeAppLockService appLock) => GoRouter(
  initialLocation: '/home',
  refreshListenable: appLock.lockedListenable,
  redirect: (BuildContext context, GoRouterState state) {
    final bool isAppLock = state.matchedLocation == '/app-lock';
    if (appLock.isLockedSync) {
      return isAppLock ? null : '/app-lock';
    }
    if (isAppLock) {
      return '/home';
    }
    return null;
  },
  routes: <RouteBase>[
    GoRoute(
      path: '/home',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('home')),
    ),
    GoRoute(
      path: '/app-lock',
      builder: (BuildContext context, GoRouterState state) =>
          const Scaffold(body: Text('locked')),
    ),
  ],
);

void main() {
  testWidgets('locked state redirects any route to the lock screen', (
    WidgetTester tester,
  ) async {
    final appLock = _FakeAppLockService()..lockNow();
    await tester.pumpWidget(MaterialApp.router(routerConfig: _buildRouter(appLock)));
    await tester.pumpAndSettle();

    expect(find.text('locked'), findsOneWidget);
    expect(find.text('home'), findsNothing);
  });

  testWidgets('unlocking navigates away from the lock screen', (
    WidgetTester tester,
  ) async {
    final appLock = _FakeAppLockService()..lockNow();
    await tester.pumpWidget(MaterialApp.router(routerConfig: _buildRouter(appLock)));
    await tester.pumpAndSettle();
    expect(find.text('locked'), findsOneWidget);

    appLock.unlockNow();
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('unlocked state never shows the lock screen', (
    WidgetTester tester,
  ) async {
    final appLock = _FakeAppLockService();
    await tester.pumpWidget(MaterialApp.router(routerConfig: _buildRouter(appLock)));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });
}

final class _FakeAppLockService implements AppLockService {
  final ValueNotifier<bool> _locked = ValueNotifier<bool>(false);

  @override
  bool get isLockedSync => _locked.value;

  @override
  ValueListenable<bool> get lockedListenable => _locked;

  /// Test-only synchronous helpers; the interface's own [lockApp] is async.
  void lockNow() => _locked.value = true;

  void unlockNow() => _locked.value = false;

  @override
  Future<void> lockApp() async => lockNow();

  @override
  Future<bool> isAppLocked() async => _locked.value;

  @override
  Future<bool> isLockedOut() async => false;

  @override
  Future<bool> isPinSet() async => true;

  @override
  void onAppLifecycleStateChanged(AppLifecycleState state) {}

  @override
  int get remainingLockoutSeconds => 0;

  @override
  Future<void> setPin(String pin) async {}

  @override
  Future<bool> unlockWithBiometrics() async {
    unlockNow();
    return true;
  }

  @override
  Future<bool> verifyPin(String pin) async {
    unlockNow();
    return true;
  }
}
