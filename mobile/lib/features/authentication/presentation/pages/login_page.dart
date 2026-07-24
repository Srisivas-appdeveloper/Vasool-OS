import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_failure.dart';
import 'package:vasool_os/features/authentication/domain/entities/auth_session.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<AuthSession?> authentication = ref.watch(
      authenticationControllerProvider,
    );
    final bool passwordVisible = ref.watch(passwordVisibilityProvider);
    final bool isLoading = authentication.isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 52,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          strings.welcomeBack,
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          strings.loginSubtitle,
                          style: Theme.of(context).textTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppTextField(
                          controller: _identifierController,
                          label: strings.phoneOrEmail,
                          hintText: strings.phoneOrEmailHint,
                          enabled: !isLoading,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[
                            AutofillHints.username,
                            AutofillHints.telephoneNumber,
                            AutofillHints.email,
                          ],
                          prefixIcon: const Icon(Icons.person_outline),
                          validator: (String? value) =>
                              value == null || value.trim().isEmpty
                              ? strings.requiredField
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: _passwordController,
                          label: strings.password,
                          enabled: !isLoading,
                          obscureText: !passwordVisible,
                          textInputAction: TextInputAction.done,
                          autofillHints: const <String>[AutofillHints.password],
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: passwordVisible
                                ? strings.hidePassword
                                : strings.showPassword,
                            onPressed: isLoading
                                ? null
                                : ref
                                      .read(passwordVisibilityProvider.notifier)
                                      .toggle,
                            icon: Icon(
                              passwordVisible
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                          validator: (String? value) =>
                              value == null || value.isEmpty
                              ? strings.requiredField
                              : null,
                          onSubmitted: (_) async => _submit(isLoading),
                        ),
                        if (authentication case AsyncError<AuthSession?>(
                          :final error,
                        )) ...<Widget>[
                          const SizedBox(height: AppSpacing.md),
                          _InlineAuthenticationError(
                            message: _localizedFailure(strings, error),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        AppPrimaryButton(
                          label: isLoading ? strings.signingIn : strings.signIn,
                          isLoading: isLoading,
                          onPressed: isLoading
                              ? null
                              : () async => _submit(false),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(bool isLoading) async {
    if (isLoading || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    TextInput.finishAutofillContext();
    await ref
        .read(authenticationControllerProvider.notifier)
        .login(
          identifier: _identifierController.text,
          password: _passwordController.text,
        );
  }
}

class _InlineAuthenticationError extends StatelessWidget {
  const _InlineAuthenticationError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: AppRadii.small,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _localizedFailure(AppLocalizations strings, Object error) {
  if (error is! AuthFailure) {
    return strings.authenticationUnknownError;
  }
  return switch (error.type) {
    AuthFailureType.invalidCredentials => strings.invalidCredentials,
    AuthFailureType.sessionExpired => strings.sessionExpired,
    AuthFailureType.network => strings.authenticationNetworkError,
    AuthFailureType.server => strings.authenticationServerError,
    AuthFailureType.malformedResponse ||
    AuthFailureType.storage ||
    AuthFailureType.unknown => strings.authenticationUnknownError,
  };
}
