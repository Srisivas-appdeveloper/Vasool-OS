import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/validation/customer_validation.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_form_controller.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/features/customer/presentation/widgets/photo_picker_bottom_sheet.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerFormPage extends ConsumerStatefulWidget {
  const CustomerFormPage({this.customer, super.key});

  final Customer? customer;

  @override
  ConsumerState<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends ConsumerState<CustomerFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) {
        ref
            .read(customerFormControllerProvider.notifier)
            .initialize(widget.customer);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final CustomerFormState state = ref.watch(customerFormControllerProvider);
    final CustomerFormController controller = ref.read(
      customerFormControllerProvider.notifier,
    );
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: VasoolAppBar(
        title: widget.customer == null ? l10n.addCustomer : l10n.editCustomer,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.expandedBreakpoint,
              ),
              child: ListView(
                key: ValueKey<String>(
                  state.original?.id ?? 'new-customer-form',
                ),
                padding: const EdgeInsets.all(AppSpacing.md),
                children: <Widget>[
                  _PhotoPlaceholder(
                    name: state.fullName,
                    photoPath: state.photoPath.isNotEmpty ? state.photoPath : widget.customer?.photoPath,
                    onPhotoSelected: (path) {
                      controller.update(
                        (form) => form.copyWith(photoPath: path),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSectionHeader(title: l10n.personalInformation),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFields(
                    children: <Widget>[
                      AppTextField(
                        label: l10n.fullName,
                        textInputAction: TextInputAction.next,
                        validator: CustomerValidation.fullName,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(fullName: value),
                        ),
                        initialValue: state.fullName,
                      ),
                      AppTextField(
                        label: l10n.mobileNumber,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: CustomerValidation.phone,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(mobileNumber: value),
                        ),
                        initialValue: state.mobileNumber,
                      ),
                      AppTextField(
                        label: l10n.alternateNumber,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) =>
                            CustomerValidation.phone(value, required: false),
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(alternateNumber: value),
                        ),
                        initialValue: state.alternateNumber,
                      ),
                      AppTextField(
                        label: l10n.email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: CustomerValidation.email,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(email: value),
                        ),
                        initialValue: state.email,
                      ),
                      DropdownButtonFormField<CustomerStatus>(
                        initialValue: state.status,
                        decoration: InputDecoration(labelText: l10n.status),
                        items: CustomerStatus.values
                            .map(
                              (CustomerStatus value) => DropdownMenuItem(
                                value: value,
                                child: Text(
                                  value == CustomerStatus.active
                                      ? l10n.active
                                      : l10n.inactive,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (CustomerStatus? value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(status: value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSectionHeader(title: l10n.address),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: l10n.streetAddress,
                    maxLines: 2,
                    validator: (v) => _required(v, l10n),
                    onChanged: (String value) => controller.update(
                      (CustomerFormState form) => form.copyWith(address: value),
                    ),
                    initialValue: state.address,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFields(
                    children: <Widget>[
                      AppTextField(
                        label: l10n.city,
                        validator: (v) => _required(v, l10n),
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(city: value),
                        ),
                        initialValue: state.city,
                      ),
                      AppTextField(
                        label: l10n.state,
                        validator: (v) => _required(v, l10n),
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(region: value),
                        ),
                        initialValue: state.region,
                      ),
                      AppTextField(
                        label: l10n.pinCode,
                        keyboardType: TextInputType.number,
                        validator: CustomerValidation.pinCode,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(pinCode: value),
                        ),
                        initialValue: state.pinCode,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSectionHeader(title: l10n.identityOptional),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFields(
                    children: <Widget>[
                      AppTextField(
                        label: l10n.aadhaarNumber,
                        keyboardType: TextInputType.number,
                        validator: CustomerValidation.aadhaar,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(aadhaarNumber: value),
                        ),
                        initialValue: state.aadhaarNumber,
                      ),
                      AppTextField(
                        label: l10n.panNumber,
                        validator: CustomerValidation.pan,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(panNumber: value),
                        ),
                        initialValue: state.panNumber,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSectionHeader(title: l10n.loanInformation),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFields(
                    children: <Widget>[
                      AppTextField(
                        label: l10n.loanAmount,
                        prefixIcon: const Icon(Icons.currency_rupee),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (String? value) =>
                            CustomerValidation.positiveAmount(
                              value,
                              label: l10n.loanAmount,
                            ),
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(loanAmount: value),
                        ),
                        initialValue: state.loanAmount,
                      ),
                      DropdownButtonFormField<InterestType>(
                        initialValue: state.interestType,
                        decoration: InputDecoration(
                          labelText: l10n.interestType,
                        ),
                        items: InterestType.values
                            .map(
                              (InterestType value) => DropdownMenuItem(
                                value: value,
                                child: Text(_interestLabel(l10n, value)),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (InterestType? value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(interestType: value),
                        ),
                      ),
                      AppTextField(
                        label: l10n.interestRate,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: CustomerValidation.interestRate,
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(interestRate: value),
                        ),
                        initialValue: state.interestRate,
                      ),
                      DropdownButtonFormField<CollectionType>(
                        initialValue: state.collectionType,
                        decoration: InputDecoration(
                          labelText: l10n.collectionType,
                        ),
                        items: CollectionType.values
                            .map(
                              (CollectionType value) => DropdownMenuItem(
                                value: value,
                                child: Text(_collectionLabel(l10n, value)),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (CollectionType? value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(collectionType: value),
                        ),
                      ),
                      AppTextField(
                        label: l10n.collectionAmount,
                        prefixIcon: const Icon(Icons.currency_rupee),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (String? value) =>
                            CustomerValidation.positiveAmount(
                              value,
                              label: l10n.collectionAmount,
                            ),
                        onChanged: (String value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(collectionAmount: value),
                        ),
                        initialValue: state.collectionAmount,
                      ),
                      DropdownButtonFormField<LoanDuration>(
                        initialValue: state.loanDuration,
                        decoration: const InputDecoration(
                          labelText: 'Loan Duration',
                        ),
                        items: LoanDuration.values
                            .map(
                              (LoanDuration value) => DropdownMenuItem(
                                value: value,
                                child: Text(value.label),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (LoanDuration? value) => controller.update(
                          (CustomerFormState form) => form.copyWith(
                            loanDuration: value ?? LoanDuration.oneMonth,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ResponsiveFields(
                    children: <Widget>[
                      _DateField(
                        label: l10n.startDate,
                        value: state.startDate,
                        onChanged: (DateTime value) => controller.update(
                          (CustomerFormState form) =>
                              form.copyWith(startDate: value),
                        ),
                      ),
                      if (state.loanDuration == LoanDuration.custom)
                        _DateField(
                          label: l10n.endDate,
                          value: state.endDate,
                          firstDate: state.startDate,
                          onChanged: (DateTime value) => controller.update(
                            (CustomerFormState form) =>
                                form.copyWith(endDate: value),
                          ),
                        ),
                    ],
                  ),
                  if (state.startDate != null && state.endDate != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Loan Calculation Summary',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'End Date:',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  MaterialLocalizations.of(context)
                                      .formatMediumDate(state.endDate!),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Total Collection Days:',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  '${state.totalCollectionDays} Days',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  'Expected Installments:',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  '${state.expectedInstallments}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Builder(
                      builder: (BuildContext context) {
                        final String? error = CustomerValidation.dateRange(
                          state.startDate!,
                          state.endDate!,
                        );
                        return error == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.xs,
                                ),
                                child: Text(
                                  error,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              );
                      },
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: l10n.notes,
                    maxLines: 4,
                    onChanged: (String value) => controller.update(
                      (CustomerFormState form) => form.copyWith(notes: value),
                    ),
                    initialValue: state.notes,
                  ),
                  if (state.errorMessage != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      state.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppSecondaryButton(
                          label: l10n.cancel,
                          onPressed: state.isSaving
                              ? null
                              : () => context.pop(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppPrimaryButton(
                          label: l10n.saveCustomer,
                          isLoading: state.isSaving,
                          onPressed: state.isSaving
                              ? null
                              : () => _save(state, controller),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save(
    CustomerFormState state,
    CustomerFormController controller,
  ) async {
    final bool fieldsValid = _formKey.currentState?.validate() ?? false;
    final bool datesValid =
        state.startDate != null &&
        state.endDate != null &&
        CustomerValidation.dateRange(state.startDate!, state.endDate!) == null;
    if (!fieldsValid || !datesValid) {
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).checkFields,
        isError: true,
      );
      return;
    }
    final Customer? saved = await controller.save();
    if (saved != null && mounted) {
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).customerSaved,
      );
      context.go(AppRoutes.customerDetails(saved.id));
    }
  }

  static String? _required(String? value, AppLocalizations l10n) =>
      value == null || value.trim().isEmpty ? l10n.requiredField : null;

  static String _interestLabel(AppLocalizations l10n, InterestType value) =>
      switch (value) {
        InterestType.flat => l10n.flat,
        InterestType.reducingBalance => l10n.reducingBalance,
        InterestType.none => l10n.none,
      };

  static String _collectionLabel(AppLocalizations l10n, CollectionType value) =>
      switch (value) {
        CollectionType.daily => l10n.daily,
        CollectionType.weekly => l10n.weekly,
        CollectionType.monthly => l10n.monthly,
        CollectionType.custom => l10n.custom,
      };
}

class _ResponsiveFields extends StatelessWidget {
  const _ResponsiveFields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final int columns = constraints.maxWidth >= 640 ? 2 : 1;
      final double width =
          (constraints.maxWidth - (columns - 1) * AppSpacing.md) / columns;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: children
            .map((Widget child) => SizedBox(width: width, child: child))
            .toList(growable: false),
      );
    },
  );
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.firstDate,
  });

  final DateTime? firstDate;
  final String label;
  final ValueChanged<DateTime> onChanged;
  final DateTime? value;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () async {
      final DateTime today = DateUtils.dateOnly(DateTime.now());
      final DateTime minimum = firstDate ?? DateTime(today.year - 10);
      final DateTime? selected = await showDatePicker(
        context: context,
        initialDate: value ?? (minimum.isAfter(today) ? minimum : today),
        firstDate: minimum,
        lastDate: DateTime(today.year + 30),
      );
      if (selected != null) {
        onChanged(selected);
      }
    },
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: value == null
            ? AppLocalizations.of(context).selectDate
            : null,
        suffixIcon: const Icon(Icons.calendar_today_outlined),
      ),
      child: Text(
        value == null
            ? AppLocalizations.of(context).selectDate
            : MaterialLocalizations.of(context).formatMediumDate(value!),
      ),
    ),
  );
}

class _PhotoPlaceholder extends ConsumerWidget {
  const _PhotoPlaceholder({
    required this.name,
    required this.photoPath,
    required this.onPhotoSelected,
  });

  final String name;
  final String? photoPath;
  final ValueChanged<String?> onPhotoSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasPhoto = photoPath != null && photoPath!.isNotEmpty;

    return Center(
      child: Column(
        children: <Widget>[
          CustomerAvatar(
            name: name.isEmpty ? 'Customer' : name,
            photoPath: photoPath,
            radius: 48,
            showEditBadge: true,
            onTap: () async {
              final String? result = await PhotoPickerBottomSheet.show(
                context,
                currentPhotoPath: photoPath,
              );
              if (result != null) {
                onPhotoSelected(result.isEmpty ? null : result);
              }
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextButton.icon(
                icon: const Icon(Icons.camera_alt, size: 18),
                label: Text(hasPhoto ? l10n.retakePhoto : l10n.takePhoto),
                onPressed: () async {
                  final String? result = await PhotoPickerBottomSheet.show(
                    context,
                    currentPhotoPath: photoPath,
                  );
                  if (result != null) {
                    onPhotoSelected(result.isEmpty ? null : result);
                  }
                },
              ),
              if (hasPhoto)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  tooltip: l10n.removePhoto,
                  onPressed: () => onPhotoSelected(null),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
