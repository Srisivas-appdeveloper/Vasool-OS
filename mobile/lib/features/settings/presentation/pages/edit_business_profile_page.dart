import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/security/security_providers.dart';
import 'package:vasool_os/features/customer/domain/validation/customer_validation.dart';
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
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _countryController;
  late TextEditingController _pinCodeController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late String _selectedCurrency;
  late String _selectedTimeZone;
  late String _selectedDateFormat;
  late Set<int> _workingDays;
  String? _logoPath;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(businessProfileControllerProvider).value ??
        BusinessProfile.defaultProfile;
    _businessNameController =
        TextEditingController(text: profile.businessName);
    _gstController = TextEditingController(text: profile.gstNumber);
    _addressController = TextEditingController(text: profile.address);
    _cityController = TextEditingController(text: profile.city);
    _stateController = TextEditingController(text: profile.state);
    _countryController = TextEditingController(text: profile.country);
    _pinCodeController = TextEditingController(text: profile.pinCode);
    _phoneController = TextEditingController(text: profile.phone);
    _emailController = TextEditingController(text: profile.email);
    _selectedCurrency = profile.currency;
    _selectedTimeZone = profile.timeZone;
    _selectedDateFormat = profile.dateFormat;
    _workingDays = <int>{...profile.workingDays};
    _logoPath = profile.logoPath;
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _gstController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _pinCodeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final String? path = await ref.read(photoServiceProvider).pickFromGallery();
    if (path != null && mounted) {
      setState(() => _logoPath = path);
    }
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
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        country: _countryController.text.trim(),
        pinCode: _pinCodeController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        currency: _selectedCurrency,
        timeZone: _selectedTimeZone,
        dateFormat: _selectedDateFormat,
        workingDays: _workingDays,
        logoPath: _logoPath,
        updatedAt: DateTime.now().toUtc(),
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
                controller: _cityController,
                decoration: InputDecoration(labelText: strings.city),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stateController,
                decoration: InputDecoration(labelText: strings.state),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _countryController,
                decoration: InputDecoration(labelText: strings.country),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pinCodeController,
                decoration: InputDecoration(labelText: strings.pinCode),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: strings.mobileNumber,
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                keyboardType: TextInputType.phone,
                validator: CustomerValidation.phone,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: _logoPath == null
                        ? null
                        : FileImage(File(_logoPath!)),
                    child: _logoPath == null
                        ? const Icon(Icons.store_outlined)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _pickLogo,
                    child: Text(
                      _logoPath == null
                          ? strings.addLogo
                          : strings.changeLogo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                strings.workingDaysLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <int>[
                  DateTime.monday,
                  DateTime.tuesday,
                  DateTime.wednesday,
                  DateTime.thursday,
                  DateTime.friday,
                  DateTime.saturday,
                  DateTime.sunday,
                ].map((int day) {
                  final bool selected = _workingDays.contains(day);
                  return FilterChip(
                    label: Text(_weekdayLabel(day, strings)),
                    selected: selected,
                    onSelected: (bool value) => setState(() {
                      if (value) {
                        _workingDays = <int>{..._workingDays, day};
                      } else {
                        _workingDays =
                            _workingDays.where((int d) => d != day).toSet();
                      }
                    }),
                  );
                }).toList(growable: false),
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
                    v == null || v.trim().isEmpty ? null : CustomerValidation.email(v),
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

  String _weekdayLabel(int day, AppLocalizations strings) => switch (day) {
    DateTime.monday => strings.weekdayMon,
    DateTime.tuesday => strings.weekdayTue,
    DateTime.wednesday => strings.weekdayWed,
    DateTime.thursday => strings.weekdayThu,
    DateTime.friday => strings.weekdayFri,
    DateTime.saturday => strings.weekdaySat,
    _ => strings.weekdaySun,
  };
}
