import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class AuthenticationSplashPage extends ConsumerWidget {
  const AuthenticationSplashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<AuthSession?> authentication = ref.watch(
      authenticationControllerProvider,
    );
    return Scaffold(
      body: SafeArea(
        child: switch (authentication) {
          AsyncError<AuthSession?>() => AppErrorState(
            title: strings.unexpectedError,
            message: strings.sessionRestoreError,
            retryLabel: strings.retry,
            onRetry: ref
                .read(authenticationControllerProvider.notifier)
                .retryRestore,
          ),
          _ => AppLoadingIndicator(label: strings.checkingSession),
        },
      ),
    );
  }
}
