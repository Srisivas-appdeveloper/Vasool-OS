import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/core/router/app_router.dart';
import 'package:vasool_os/core/security/app_lock_service.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/core/security/session_timeout_service.dart';
import 'package:vasool_os/core/theme/app_theme.dart';
import 'package:vasool_os/core/theme/theme_mode_controller.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class VasoolApp extends ConsumerWidget {
  const VasoolApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initializes session restoration and binds refresh/invalidation handlers.
    ref.watch(authenticationControllerProvider);
    final GoRouter router = ref.watch(appRouterProvider);
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final Locale? locale = ref.watch(localeProvider);

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) =>
          MaterialApp.router(
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context).appName,
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            themeMode: themeMode,
            theme: AppTheme.light(dynamicColorScheme: lightDynamic),
            darkTheme: AppTheme.dark(dynamicColorScheme: darkDynamic),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (BuildContext context, Widget? child) =>
                _SecuritySessionGuard(child: child ?? const SizedBox.shrink()),
          ),
    );
  }
}

/// Starts the app-lock lifecycle observer and the idle-session watchdog
/// exactly once, and records any user interaction as activity so the
/// watchdog doesn't fire while the app is actively being used.
class _SecuritySessionGuard extends ConsumerStatefulWidget {
  const _SecuritySessionGuard({required this.child});

  final Widget child;

  @override
  ConsumerState<_SecuritySessionGuard> createState() =>
      _SecuritySessionGuardState();
}

class _SecuritySessionGuardState extends ConsumerState<_SecuritySessionGuard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    // Reading (not watching) instantiates the singleton services and, for
    // AppLockService, registers its WidgetsBindingObserver for the lifetime
    // of the app.
    final AppLockService appLock = ref.read(appLockServiceProvider);
    final SessionTimeoutService timeout = ref.read(
      sessionTimeoutServiceProvider,
    );
    timeout.startMonitoring(onTimeout: () => unawaited(appLock.lockApp()));
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) =>
        ref.read(sessionTimeoutServiceProvider).recordUserActivity(),
    child: widget.child,
  );
}
