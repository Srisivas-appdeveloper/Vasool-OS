import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/authentication/presentation/utils/auth_failure_message.dart';
import 'package:vasool_os/features/customer/domain/validation/customer_validation.dart';
import 'package:vasool_os/features/onboarding/domain/usecases/register_business.dart';
import 'package:vasool_os/features/onboarding/domain/validation/registration_validation.dart';
import 'package:vasool_os/features/onboarding/presentation/controllers/business_registration_controller.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

const int _stepCount = 4;

class BusinessRegistrationPage extends ConsumerStatefulWidget {
  const BusinessRegistrationPage({super.key});

  @override
  ConsumerState<BusinessRegistrationPage> createState() =>
      _BusinessRegistrationPageState();
}

class _BusinessRegistrationPageState
    extends ConsumerState<BusinessRegistrationPage> {
  final PageController _pageController = PageController();
  final List<GlobalKey<FormState>> _formKeys =
      List<GlobalKey<FormState>>.generate(
        _stepCount,
        (int _) => GlobalKey<FormState>(),
      );
  int _step = 0;

  // Step 1 — Business Information.
  final TextEditingController _businessNameController =
      TextEditingController();
  final TextEditingController _businessMobileController =
      TextEditingController();
  final TextEditingController _businessEmailController =
      TextEditingController();
  final TextEditingController _gstNumberController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController(
    text: 'India',
  );
  final TextEditingController _pinCodeController = TextEditingController();
  String? _logoPath;
  BusinessType _businessType = BusinessType.financeCompany;

  // Step 2 — Primary Administrator.
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _adminMobileController =
      TextEditingController();
  final TextEditingController _adminEmailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Step 3 — Security.
  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _confirmMpinController = TextEditingController();
  bool _enableBiometrics = false;

  @override
  void dispose() {
    _pageController.dispose();
    for (final TextEditingController controller in <TextEditingController>[
      _businessNameController,
      _businessMobileController,
      _businessEmailController,
      _gstNumberController,
      _addressController,
      _cityController,
      _stateController,
      _countryController,
      _pinCodeController,
      _fullNameController,
      _adminMobileController,
      _adminEmailController,
      _usernameController,
      _passwordController,
      _confirmPasswordController,
      _mpinController,
      _confirmMpinController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    if (!(_formKeys[_step].currentState?.validate() ?? false)) {
      return;
    }
    if (_step == _stepCount - 1) {
      await _submit();
      return;
    }
    setState(() => _step += 1);
    await _pageController.nextPage(
      duration: AppDurations.standard,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _back() async {
    if (_step == 0) {
      return;
    }
    setState(() => _step -= 1);
    await _pageController.previousPage(
      duration: AppDurations.standard,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _pickLogo() async {
    final String? path = await ref
        .read(photoServiceProvider)
        .pickFromGallery();
    if (path != null && mounted) {
      setState(() => _logoPath = path);
    }
  }

  /// No Primary Administrator account exists yet at this point in the
  /// wizard, so this verifies against a throwaway id
  /// ([onboardingPendingBiometricUserId]) rather than a real user — the
  /// confirmed preference is transferred onto the real administrator id
  /// (and this slot cleared) once the account is actually created in
  /// [BusinessRegistrationSubmitController.submit].
  Future<void> _onBiometricsToggled(bool value) async {
    final biometricService = ref.read(biometricServiceProvider);
    if (!value) {
      await biometricService.setBiometricsEnabled(
        onboardingPendingBiometricUserId,
        false,
      );
      if (mounted) {
        setState(() => _enableBiometrics = false);
      }
      return;
    }

    final bool available = await biometricService.isBiometricsAvailable();
    if (!available) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: 'Biometrics are not available on this device.',
          isError: true,
        );
      }
      return;
    }

    // Turning this on must itself prove the administrator can pass a real
    // biometric challenge, not just flip a preference flag — otherwise no
    // OS fingerprint/Face ID prompt ever appears.
    await biometricService.setBiometricsEnabled(
      onboardingPendingBiometricUserId,
      true,
    );
    final bool verified = await biometricService.authenticateWithBiometrics(
      userId: onboardingPendingBiometricUserId,
      reason: 'Verify your identity to enable biometric unlock',
    );
    if (!verified) {
      await biometricService.setBiometricsEnabled(
        onboardingPendingBiometricUserId,
        false,
      );
      if (mounted) {
        showAppSnackBar(
          context,
          message: 'Biometric verification failed.',
          isError: true,
        );
      }
      return;
    }
    if (mounted) {
      setState(() => _enableBiometrics = true);
    }
  }

  RegisterBusinessInput _buildInput() => RegisterBusinessInput(
    businessName: _businessNameController.text.trim(),
    businessType: _businessType,
    businessMobile: _businessMobileController.text.trim(),
    businessEmail: _businessEmailController.text.trim(),
    gstNumber: _gstNumberController.text.trim(),
    address: _addressController.text.trim(),
    city: _cityController.text.trim(),
    state: _stateController.text.trim(),
    country: _countryController.text.trim(),
    pinCode: _pinCodeController.text.trim(),
    logoPath: _logoPath,
    fullName: _fullNameController.text.trim(),
    adminMobile: _adminMobileController.text.trim(),
    adminEmail: _adminEmailController.text.trim().isEmpty
        ? null
        : _adminEmailController.text.trim(),
    username: _usernameController.text.trim(),
    password: _passwordController.text,
    mpin: _mpinController.text,
  );

  Future<void> _submit() async {
    final AppLocalizations strings = AppLocalizations.of(context);
    final bool success = await ref
        .read(businessRegistrationSubmitControllerProvider.notifier)
        .submit(business: _buildInput(), enableBiometrics: _enableBiometrics);
    if (!mounted) {
      return;
    }
    if (success) {
      context.pushReplacement(AppRoutes.businessRegistrationSuccess);
      return;
    }
    final Object? error = ref
        .read(businessRegistrationSubmitControllerProvider)
        .error;
    showAppSnackBar(
      context,
      message: error == null
          ? strings.unexpectedError
          : authFailureMessage(strings, error),
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<void> submitState = ref.watch(
      businessRegistrationSubmitControllerProvider,
    );
    final List<String> stepTitles = <String>[
      strings.registrationStepBusinessInfo,
      strings.registrationStepPrimaryAdministrator,
      strings.registrationStepSecurity,
      strings.registrationStepReview,
    ];

    return Scaffold(
      appBar: VasoolAppBar(title: stepTitles[_step]),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    strings.registrationStepLabel(_step + 1, _stepCount),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: (_step + 1) / _stepCount,
                    ),
                    duration: AppDurations.slow,
                    curve: AppCurves.decelerate,
                    builder: (BuildContext context, double value, Widget? _) =>
                        ClipRRect(
                          borderRadius: AppRadii.pill,
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 6,
                          ),
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: <Widget>[
                  _businessInfoStep(strings),
                  _primaryAdministratorStep(strings),
                  _securityStep(strings),
                  _reviewStep(strings),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: <Widget>[
                  if (_step > 0) ...<Widget>[
                    Expanded(
                      child: AppSecondaryButton(
                        label: strings.back,
                        onPressed: submitState.isLoading ? null : _back,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    flex: 2,
                    child: AppPrimaryButton(
                      label: _step == _stepCount - 1
                          ? strings.confirmRegistration
                          : strings.continueLabel,
                      useGradient: true,
                      isLoading: submitState.isLoading,
                      onPressed: submitState.isLoading ? null : _next,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _businessInfoStep(AppLocalizations strings) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: Form(
      key: _formKeys[0],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: GestureDetector(
              onTap: _pickLogo,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.primaryContainer,
                backgroundImage: _logoPath == null
                    ? null
                    : FileImage(File(_logoPath!)),
                child: _logoPath == null
                    ? const Icon(Icons.add_a_photo_outlined, size: 28)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: TextButton(
              onPressed: _pickLogo,
              child: Text(
                _logoPath == null ? strings.addLogo : strings.changeLogo,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.businessName,
            controller: _businessNameController,
            prefixIcon: const Icon(Icons.store_outlined),
            validator: RegistrationValidation.businessName,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            strings.businessTypeLabel,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: BusinessType.values
                .map(
                  (BusinessType type) => ChoiceChip(
                    label: Text(_businessTypeLabel(type, strings)),
                    selected: _businessType == type,
                    onSelected: (bool _) =>
                        setState(() => _businessType = type),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.businessMobile,
            controller: _businessMobileController,
            prefixIcon: const Icon(Icons.phone_outlined),
            keyboardType: TextInputType.phone,
            validator: CustomerValidation.phone,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.businessEmailOptional,
            controller: _businessEmailController,
            prefixIcon: const Icon(Icons.email_outlined),
            keyboardType: TextInputType.emailAddress,
            validator: (String? value) =>
                value == null || value.trim().isEmpty
                ? null
                : CustomerValidation.email(value),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.gstNumber,
            controller: _gstNumberController,
            prefixIcon: const Icon(Icons.receipt_long_outlined),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.businessAddress,
            controller: _addressController,
            prefixIcon: const Icon(Icons.location_on_outlined),
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  label: strings.city,
                  controller: _cityController,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: strings.state,
                  controller: _stateController,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  label: strings.country,
                  controller: _countryController,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  label: strings.pinCode,
                  controller: _pinCodeController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    ),
  );

  Widget _primaryAdministratorStep(AppLocalizations strings) =>
      SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Form(
          key: _formKeys[1],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.fullName,
                controller: _fullNameController,
                prefixIcon: const Icon(Icons.person_outline),
                validator: RegistrationValidation.fullName,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.mobileNumber,
                controller: _adminMobileController,
                prefixIcon: const Icon(Icons.phone_outlined),
                keyboardType: TextInputType.phone,
                validator: CustomerValidation.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.email,
                controller: _adminEmailController,
                prefixIcon: const Icon(Icons.email_outlined),
                keyboardType: TextInputType.emailAddress,
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? null
                    : CustomerValidation.email(value),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.username,
                controller: _usernameController,
                prefixIcon: const Icon(Icons.account_circle_outlined),
                validator: RegistrationValidation.username,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.password,
                controller: _passwordController,
                prefixIcon: const Icon(Icons.lock_outline),
                obscureText: true,
                validator: RegistrationValidation.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.confirmPassword,
                controller: _confirmPasswordController,
                prefixIcon: const Icon(Icons.lock_outline),
                obscureText: true,
                validator: (String? value) => RegistrationValidation
                    .confirmPassword(_passwordController.text, value),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      );

  Widget _securityStep(AppLocalizations strings) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: Form(
      key: _formKeys[2],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            strings.securityStepExplanation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: strings.createMpin,
            controller: _mpinController,
            prefixIcon: const Icon(Icons.pin_outlined),
            keyboardType: TextInputType.number,
            obscureText: true,
            hintText: strings.mpinHint,
            validator: RegistrationValidation.mpin,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.confirmMpin,
            controller: _confirmMpinController,
            prefixIcon: const Icon(Icons.pin_outlined),
            keyboardType: TextInputType.number,
            obscureText: true,
            validator: (String? value) => RegistrationValidation.confirmMpin(
              _mpinController.text,
              value,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.enableBiometricUnlock),
            secondary: const Icon(Icons.fingerprint_rounded),
            value: _enableBiometrics,
            onChanged: (bool value) => unawaited(_onBiometricsToggled(value)),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    ),
  );

  Widget _reviewStep(AppLocalizations strings) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    child: Form(
      key: _formKeys[3],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: AppSpacing.md),
          _reviewSection(
            title: strings.reviewBusinessInformation,
            rows: <MapEntry<String, String>>[
              MapEntry<String, String>(
                strings.businessName,
                _businessNameController.text.trim(),
              ),
              MapEntry<String, String>(
                strings.businessTypeLabel,
                _businessTypeLabel(_businessType, strings),
              ),
              MapEntry<String, String>(
                strings.businessMobile,
                _businessMobileController.text.trim(),
              ),
              if (_businessEmailController.text.trim().isNotEmpty)
                MapEntry<String, String>(
                  strings.email,
                  _businessEmailController.text.trim(),
                ),
              if (_gstNumberController.text.trim().isNotEmpty)
                MapEntry<String, String>(
                  strings.gstNumber,
                  _gstNumberController.text.trim(),
                ),
              MapEntry<String, String>(
                strings.businessAddress,
                <String>[
                  _addressController.text.trim(),
                  _cityController.text.trim(),
                  _stateController.text.trim(),
                  _countryController.text.trim(),
                  _pinCodeController.text.trim(),
                ].where((String value) => value.isNotEmpty).join(', '),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _reviewSection(
            title: strings.reviewPrimaryAdministrator,
            rows: <MapEntry<String, String>>[
              MapEntry<String, String>(
                strings.fullName,
                _fullNameController.text.trim(),
              ),
              MapEntry<String, String>(
                strings.mobileNumber,
                _adminMobileController.text.trim(),
              ),
              if (_adminEmailController.text.trim().isNotEmpty)
                MapEntry<String, String>(
                  strings.email,
                  _adminEmailController.text.trim(),
                ),
              MapEntry<String, String>(
                strings.username,
                _usernameController.text.trim(),
              ),
              MapEntry<String, String>(
                strings.roleLabel,
                _roleLabel(UserRole.superAdmin, strings),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    ),
  );

  Widget _reviewSection({
    required String title,
    required List<MapEntry<String, String>> rows,
  }) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadii.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final MapEntry<String, String> row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 120,
                    child: Text(
                      row.key,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value.isEmpty ? '-' : row.value,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _businessTypeLabel(BusinessType type, AppLocalizations strings) =>
      switch (type) {
        BusinessType.financeCompany => strings.businessTypeFinanceCompany,
        BusinessType.moneyLending => strings.businessTypeMoneyLending,
        BusinessType.chitFund => strings.businessTypeChitFund,
        BusinessType.collectionAgency => strings.businessTypeCollectionAgency,
        BusinessType.partnershipFirm => strings.businessTypePartnershipFirm,
        BusinessType.privateLimited => strings.businessTypePrivateLimited,
        BusinessType.llp => strings.businessTypeLlp,
        BusinessType.soleProprietorship =>
          strings.businessTypeSoleProprietorship,
        BusinessType.other => strings.businessTypeOther,
      };

  String _roleLabel(UserRole role, AppLocalizations strings) => switch (role) {
    UserRole.superAdmin => strings.roleSuperAdmin,
    UserRole.partner => strings.rolePartner,
    UserRole.manager => strings.roleManager,
    UserRole.collector => strings.roleCollector,
  };
}
