import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/authentication/presentation/pages/authentication_splash_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

/// Overriding [build] entirely skips the real dependency chain (token
/// refresh/session-invalidation handlers, secure-storage session restore)
/// that the base class wires up — this test only needs a stable
/// [AuthSession]? value to drive the splash page's own switch, not a real
/// authentication flow.
final class _PendingAuthController extends AuthenticationController {
  @override
  Future<AuthSession?> build() async =>
      Completer<AuthSession?>().future; // never resolves during the test
}

final class _ErroringAuthController extends AuthenticationController {
  @override
  Future<AuthSession?> build() async =>
      Future<AuthSession?>.error(StateError('restore failed'));
}

void main() {
  group('AuthenticationSplashPage', () {
    testWidgets('shows the app name, tagline, and a loading indicator', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticationControllerProvider.overrideWith(
              _PendingAuthController.new,
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AuthenticationSplashPage(),
          ),
        ),
      );
      // The entrance/breathing animations repeat indefinitely, so settle a
      // bounded number of frames instead of pumpAndSettle (which would
      // never terminate against a repeating AnimationController).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Vasool OS'), findsOneWidget);
      expect(find.text('Collections, simplified.'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a retry action when session restore fails', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authenticationControllerProvider.overrideWith(
              _ErroringAuthController.new,
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AuthenticationSplashPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
