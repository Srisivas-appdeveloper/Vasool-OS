import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/features/settings/domain/entities/user_profile.dart';
import 'package:vasool_os/features/settings/presentation/controllers/profile_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _roleController;
  late TextEditingController _companyController;
  late TextEditingController _branchController;
  late TextEditingController _empIdController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileControllerProvider).value ??
        UserProfile.defaultProfile;
    _nameController = TextEditingController(text: profile.displayName);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
    _roleController = TextEditingController(text: profile.role);
    _companyController = TextEditingController(text: profile.companyName);
    _branchController = TextEditingController(text: profile.branch);
    _empIdController = TextEditingController(text: profile.employeeId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    _companyController.dispose();
    _branchController.dispose();
    _empIdController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() ?? false) {
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      final strings = AppLocalizations.of(context);

      final currentProfile = ref.read(profileControllerProvider).value ??
          UserProfile.defaultProfile;

      final updated = currentProfile.copyWith(
        displayName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        role: _roleController.text.trim(),
        companyName: _companyController.text.trim(),
        branch: _branchController.text.trim(),
        employeeId: _empIdController.text.trim(),
      );

      await ref.read(profileControllerProvider.notifier).updateProfile(updated);

      messenger.showSnackBar(
        SnackBar(content: Text(strings.profileUpdated)),
      );
      router.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.editProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _save,
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: strings.fullName,
                  prefixIcon: const Icon(Icons.person_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: strings.email,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: strings.mobileNumber,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roleController,
                decoration: InputDecoration(
                  labelText: strings.role,
                  prefixIcon: const Icon(Icons.badge_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _empIdController,
                decoration: InputDecoration(
                  labelText: strings.employeeId,
                  prefixIcon: const Icon(Icons.numbers_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _companyController,
                decoration: InputDecoration(
                  labelText: strings.companyName,
                  prefixIcon: const Icon(Icons.business_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _branchController,
                decoration: InputDecoration(
                  labelText: strings.branch,
                  prefixIcon: const Icon(Icons.location_city_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(strings.saveChanges),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
