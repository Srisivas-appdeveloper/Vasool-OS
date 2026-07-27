import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class AuthenticationSplashPage extends ConsumerStatefulWidget {
  const AuthenticationSplashPage({super.key});

  @override
  ConsumerState<AuthenticationSplashPage> createState() =>
      _AuthenticationSplashPageState();
}

class _AuthenticationSplashPageState
    extends ConsumerState<AuthenticationSplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final AnimationController _breathing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  late final Animation<double> _fade = CurvedAnimation(
    parent: _entrance,
    curve: Curves.easeOut,
  );

  late final Animation<double> _scale = Tween<double>(begin: 0.85, end: 1)
      .animate(CurvedAnimation(parent: _entrance, curve: Curves.easeOutBack));

  late final Animation<double> _glowScale = Tween<double>(
    begin: 0.94,
    end: 1.08,
  ).animate(CurvedAnimation(parent: _breathing, curve: Curves.easeInOut));

  @override
  void dispose() {
    _entrance.dispose();
    _breathing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<AuthSession?> authentication = ref.watch(
      authenticationControllerProvider,
    );
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) =>
              SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: <Widget>[
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _fade,
                      child: ScaleTransition(
                        scale: _scale,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            SizedBox(
                              height: 120,
                              width: 120,
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  AnimatedBuilder(
                                    animation: _glowScale,
                                    builder: (
                                      BuildContext context,
                                      Widget? child,
                                    ) => Transform.scale(
                                      scale: _glowScale.value,
                                      child: child,
                                    ),
                                    child: Container(
                                      height: 120,
                                      width: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: colors.primary.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 84,
                                    width: 84,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: <Color>[
                                          colors.primary,
                                          colors.primaryContainer,
                                        ],
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: colors.primary.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 24,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.account_balance_wallet_rounded,
                                      size: 40,
                                      color: colors.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              strings.appName,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              strings.splashTagline,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    switch (authentication) {
                      AsyncError<AuthSession?>() => Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: AppErrorState(
                          title: strings.unexpectedError,
                          message: strings.sessionRestoreError,
                          retryLabel: strings.retry,
                          onRetry: () => ref
                              .read(authenticationControllerProvider.notifier)
                              .retryRestore(),
                        ),
                      ),
                      _ => AppLoadingIndicator(label: strings.checkingSession),
                    },
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
