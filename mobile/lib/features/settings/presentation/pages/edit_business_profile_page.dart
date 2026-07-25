import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/features/settings/domain/entities/business_profile.dart';
import 'package:vasool_os/features/settings/presentation/controllers/business_profile_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class EditBusinessProfilePage extends ConsumerStatefulWidget {
  const EditBusinessProfilePage({super.key});

  @override
  ConsumerState<EditBusinessProfilePage> createState() =>
      _EditBusinessProfilePageState();
}

class _EditBusinessProfilePageState
    extends ConsumerState<EditBusinessProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _businessNameController;
  late TextEditingController _gstController;
  late TextEditingController _addressController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late String _selectedCurrency;
  late String _selectedTimeZone;
  late String _selectedDateFormat;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(businessProfileControllerProvider).value ??
        BusinessProfile.defaultProfile;
    _businessNameController =
        TextEditingController(text: profile.businessName);
    _gstController = TextEditingController(text: profile.gstNumber);
    _addressController = TextEditingController(text: profile.address);
    _phoneController = TextEditingController(text: profile.phone);
    _emailController = TextEditingController(text: profile.email);
    _selectedCurrency = profile.currency;
    _selectedTimeZone = profile.timeZone;
    _selectedDateFormat = profile.dateFormat;
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _gstController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() ?? false) {
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      final strings = AppLocalizations.of(context);

      final currentProfile =
          ref.read(businessProfileControllerProvider).value ??
              BusinessProfile.defaultProfile;

      final updated = currentProfile.copyWith(
        businessName: _businessNameController.text.trim(),
        gstNumber: _gstController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        currency: _selectedCurrency,
        timeZone: _selectedTimeZone,
        dateFormat: _selectedDateFormat,
      );

      await ref
          .read(businessProfileControllerProvider.notifier)
          .updateBusinessProfile(updated);

      messenger.showSnackBar(
        SnackBar(content: Text(strings.businessProfileUpdated)),
      );
      router.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.editBusinessProfile),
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
                controller: _businessNameController,
                decoration: InputDecoration(
                  labelText: strings.businessName,
                  prefixIcon: const Icon(Icons.store_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _gstController,
                decoration: InputDecoration(
                  labelText: strings.gstNumber,
                  prefixIcon: const Icon(Icons.receipt_long_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? strings.requiredField : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: strings.address,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                maxLines: 2,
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
              DropdownButtonFormField<String>(
                initialValue: _selectedCurrency,
                decoration: InputDecoration(
                  labelText: strings.currency,
                  prefixIcon: const Icon(Icons.currency_exchange_rounded),
                ),
                items: [
                  DropdownMenuItem(value: 'INR (₹)', child: Text(strings.currencyInr)),
                  DropdownMenuItem(value: 'USD (\$)', child: Text(strings.currencyUsd)),
                  DropdownMenuItem(value: 'EUR (€)', child: Text(strings.currencyEur)),
                  DropdownMenuItem(value: 'AED (د.إ)', child: Text(strings.currencyAed)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCurrency = v);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedTimeZone,
                decoration: InputDecoration(
                  labelText: strings.timeZone,
                  prefixIcon: const Icon(Icons.schedule_rounded),
                ),
                items: [
                  DropdownMenuItem(
                      value: 'Asia/Kolkata (IST)',
                      child: Text(strings.tzKolkata)),
                  DropdownMenuItem(
                      value: 'UTC (+00:00)', child: Text(strings.tzUtc)),
                  DropdownMenuItem(
                      value: 'Asia/Dubai (GST)', child: Text(strings.tzDubai)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedTimeZone = v);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedDateFormat,
                decoration: InputDecoration(
                  labelText: strings.dateFormat,
                  prefixIcon: const Icon(Icons.calendar_today_rounded),
                ),
                items: [
                  DropdownMenuItem(
                      value: 'DD/MM/YYYY', child: Text(strings.dateFormatDdmmyyyy)),
                  DropdownMenuItem(
                      value: 'MM/DD/YYYY', child: Text(strings.dateFormatMmddyyyy)),
                  DropdownMenuItem(
                      value: 'YYYY-MM-DD', child: Text(strings.dateFormatYyyymmdd)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedDateFormat = v);
                },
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
