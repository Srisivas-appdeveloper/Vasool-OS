import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/core/router/app_router.dart';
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
          ),
    );
  }
}
