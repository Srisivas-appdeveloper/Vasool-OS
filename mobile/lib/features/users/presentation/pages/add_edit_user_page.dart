import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_invalidator.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/customer/domain/validation/customer_validation.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/onboarding/domain/validation/registration_validation.dart';
import 'package:vasool_os/features/users/domain/entities/business_user.dart';
import 'package:vasool_os/features/users/domain/entities/business_user_failure.dart';
import 'package:vasool_os/features/users/domain/entities/user_role.dart';
import 'package:vasool_os/features/users/domain/usecases/create_user.dart';
import 'package:vasool_os/features/users/domain/usecases/update_user.dart';
import 'package:vasool_os/features/users/presentation/controllers/business_user_list_controller.dart';
import 'package:vasool_os/features/users/presentation/providers/business_user_providers.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class AddEditUserPage extends ConsumerStatefulWidget {
  const AddEditUserPage({this.userId, super.key});

  final String? userId;

  bool get isEditing => userId != null;

  @override
  ConsumerState<AddEditUserPage> createState() => _AddEditUserPageState();
}

class _AddEditUserPageState extends ConsumerState<AddEditUserPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _confirmMpinController = TextEditingController();

  UserRole _role = UserRole.collector;
  bool _active = true;
  bool _initialLoadDone = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) => _load());
    } else {
      _initialLoadDone = true;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _mpinController.dispose();
    _confirmMpinController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final BusinessUser? user = await ref
        .read(businessUserRepositoryProvider)
        .getUser(widget.userId!);
    if (!mounted) return;
    setState(() {
      if (user != null) {
        _fullNameController.text = user.fullName;
        _phoneController.text = user.phone;
        _emailController.text = user.email ?? '';
        _usernameController.text = user.username;
        _role = user.role;
        _active = user.isActive;
      }
      _initialLoadDone = true;
    });
  }

  String get _actorId =>
      ref.read(authenticationControllerProvider).value!.user.id;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    if (!_initialLoadDone) {
      return Scaffold(
        appBar: VasoolAppBar(title: strings.editUser),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: VasoolAppBar(
        title: widget.isEditing ? strings.editUser : strings.addUser,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: <Widget>[
              AppTextField(
                label: strings.fullName,
                controller: _fullNameController,
                prefixIcon: const Icon(Icons.person_outline),
                validator: RegistrationValidation.fullName,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.mobileNumber,
                controller: _phoneController,
                prefixIcon: const Icon(Icons.phone_outlined),
                keyboardType: TextInputType.phone,
                validator: CustomerValidation.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.email,
                controller: _emailController,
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
                enabled: !widget.isEditing,
                validator: RegistrationValidation.username,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(strings.roleLabel, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: UserRole.values
                    .map(
                      (UserRole role) => ChoiceChip(
                        label: Text(_roleLabel(role, strings)),
                        selected: _role == role,
                        onSelected: (bool _) => widget.isEditing
                            ? _changeRole(role)
                            : setState(() => _role = role),
                      ),
                    )
                    .toList(growable: false),
              ),
              if (widget.isEditing) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(_active ? strings.active : strings.inactive),
                  value: _active,
                  onChanged: _toggleActive,
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _showResetPasswordDialog,
                  icon: const Icon(Icons.lock_reset_rounded),
                  label: Text(strings.resetPassword),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _showResetMpinDialog,
                  icon: const Icon(Icons.pin_outlined),
                  label: Text(strings.resetMpin),
                ),
              ] else ...<Widget>[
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
                const SizedBox(height: AppSpacing.md),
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
                  validator: (String? value) => RegistrationValidation
                      .confirmMpin(_mpinController.text, value),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: strings.saveUser,
                useGradient: true,
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final AppLocalizations strings = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      if (widget.isEditing) {
        await ref.read(updateUserProvider).call(
          UpdateUserInput(
            userId: widget.userId!,
            fullName: _fullNameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
          ),
          actorId: _actorId,
        );
      } else {
        await ref.read(createUserProvider).call(
          CreateUserInput(
            businessId: ref.read(customerBusinessIdProvider),
            fullName: _fullNameController.text.trim(),
            username: _usernameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim().isEmpty
                ? null
                : _emailController.text.trim(),
            password: _passwordController.text,
            mpin: _mpinController.text,
            role: _role,
          ),
          actorId: _actorId,
        );
      }
      ref
          .read(appInvalidatorProvider)
          .invalidateUsers(userId: widget.userId);
      if (!mounted) return;
      showAppSnackBar(context, message: strings.userSaved);
      context.pop();
    } on BusinessUserFailure catch (failure) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: failure.type == BusinessUserFailureType.usernameTaken
            ? strings.usernameTaken
            : failure.userMessage,
        isError: true,
      );
    } on Object {
      if (!mounted) return;
      showAppSnackBar(context, message: strings.unexpectedError, isError: true);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _changeRole(UserRole role) async {
    if (role == _role) return;
    final AppLocalizations strings = AppLocalizations.of(context);
    final bool confirmed = await showConfirmationDialog(
      context: context,
      title: strings.roleLabel,
      message: _roleLabel(role, strings),
      confirmLabel: strings.continueLabel,
      cancelLabel: strings.cancel,
    );
    if (!confirmed || !mounted) return;
    await ref
        .read(changeUserRoleProvider)
        .call(widget.userId!, newRole: role, actorId: _actorId);
    ref.invalidate(businessUserListControllerProvider);
    if (mounted) {
      setState(() => _role = role);
    }
  }

  Future<void> _toggleActive(bool value) async {
    final AppLocalizations strings = AppLocalizations.of(context);
    if (!value) {
      final bool confirmed = await showConfirmationDialog(
        context: context,
        title: strings.deactivateUser,
        message: strings.deactivateUserConfirmation,
        confirmLabel: strings.deactivateUser,
        cancelLabel: strings.cancel,
        destructive: true,
      );
      if (!confirmed) return;
    }
    await ref
        .read(deactivateUserProvider)
        .call(widget.userId!, active: value, actorId: _actorId);
    ref.invalidate(businessUserListControllerProvider);
    if (mounted) {
      setState(() => _active = value);
    }
  }

  Future<void> _showResetPasswordDialog() async {
    final AppLocalizations strings = AppLocalizations.of(context);
    final TextEditingController newPassword = TextEditingController();
    final TextEditingController confirmPassword = TextEditingController();
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(strings.resetPassword),
        content: Form(
          key: dialogFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(
                label: strings.newPassword,
                controller: newPassword,
                obscureText: true,
                validator: RegistrationValidation.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.confirmNewPassword,
                controller: confirmPassword,
                obscureText: true,
                validator: (String? value) => RegistrationValidation
                    .confirmPassword(newPassword.text, value),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!(dialogFormKey.currentState?.validate() ?? false)) return;
              await ref.read(resetUserPasswordProvider).call(
                widget.userId!,
                newPassword: newPassword.text,
                actorId: _actorId,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (mounted) {
                showAppSnackBar(context, message: strings.userSaved);
              }
            },
            child: Text(strings.resetPassword),
          ),
        ],
      ),
    );
  }

  Future<void> _showResetMpinDialog() async {
    final AppLocalizations strings = AppLocalizations.of(context);
    final TextEditingController newMpin = TextEditingController();
    final TextEditingController confirmMpin = TextEditingController();
    final GlobalKey<FormState> dialogFormKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(strings.resetMpin),
        content: Form(
          key: dialogFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(
                label: strings.newMpin,
                controller: newMpin,
                keyboardType: TextInputType.number,
                obscureText: true,
                validator: RegistrationValidation.mpin,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: strings.confirmNewMpin,
                controller: confirmMpin,
                keyboardType: TextInputType.number,
                obscureText: true,
                validator: (String? value) =>
                    RegistrationValidation.confirmMpin(newMpin.text, value),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!(dialogFormKey.currentState?.validate() ?? false)) return;
              await ref.read(resetUserMpinProvider).call(
                widget.userId!,
                newPin: newMpin.text,
                actorId: _actorId,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (mounted) {
                showAppSnackBar(context, message: strings.userSaved);
              }
            },
            child: Text(strings.resetMpin),
          ),
        ],
      ),
    );
  }

  String _roleLabel(UserRole role, AppLocalizations strings) => switch (role) {
    UserRole.superAdmin => strings.roleSuperAdmin,
    UserRole.partner => strings.rolePartner,
    UserRole.manager => strings.roleManager,
    UserRole.collector => strings.roleCollector,
  };
}
