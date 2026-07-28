import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// The terminal screen for a device with no active session: it never opens
/// automatically based on local data, only on the absence of a backend
/// session (see `RouterNotifier`'s redirect logic). Registration and login
/// both require the backend — this screen is the entry point to either.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    height: 96,
                    width: 96,
                    decoration: const BoxDecoration(
                      gradient: AppGradients.primaryHeader,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    strings.welcomeTitle,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    strings.welcomeSubtitle,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppPrimaryButton(
                    label: strings.welcomeLogin,
                    onPressed: () => context.push(AppRoutes.authentication),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppSecondaryButton(
                    label: strings.welcomeRegisterBusiness,
                    onPressed: () =>
                        context.push(AppRoutes.businessRegistration),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
