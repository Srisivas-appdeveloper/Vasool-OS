import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/edit_collection_input.dart';
import 'package:vasool_os/features/collection/domain/validation/collection_validation.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_action_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Preset reason choices for collection edits.
enum EditReasonOption {
  wrongAmount,
  dataEntryMistake,
  incorrectMethod,
  customerRequested,
  other,
}

extension EditReasonOptionX on EditReasonOption {
  String label(AppLocalizations strings) => switch (this) {
        EditReasonOption.wrongAmount => 'Wrong amount entered',
        EditReasonOption.dataEntryMistake => 'Data entry mistake',
        EditReasonOption.incorrectMethod => 'Incorrect payment method',
        EditReasonOption.customerRequested => 'Customer requested correction',
        EditReasonOption.other => 'Other (Specify below)',
      };
}

/// Displays the Edit Collection sheet. Returns the updated [Collection] if successful.
Future<Collection?> showEditCollectionSheet({
  required BuildContext context,
  required Collection collection,
}) =>
    showAppBottomSheet<Collection>(
      context: context,
      child: _EditCollectionSheet(collection: collection),
    );

class _EditCollectionSheet extends ConsumerStatefulWidget {
  const _EditCollectionSheet({required this.collection});

  final Collection collection;

  @override
  ConsumerState<_EditCollectionSheet> createState() =>
      _EditCollectionSheetState();
}

class _EditCollectionSheetState extends ConsumerState<_EditCollectionSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late final TextEditingController _customReasonController;

  late PaymentMethod _method;
  late DateTime _date;
  EditReasonOption _reasonOption = EditReasonOption.wrongAmount;
  bool _isReviewing = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: (widget.collection.paidAmountMinor / 100).toStringAsFixed(2),
    );
    _notesController = TextEditingController(text: widget.collection.notes);
    _customReasonController = TextEditingController();
    _method = widget.collection.paymentMethod;
    _date = widget.collection.paymentDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _customReasonController.dispose();
    super.dispose();
  }

  String get _finalReason {
    if (_reasonOption == EditReasonOption.other) {
      return _customReasonController.text.trim();
    }
    final strings = AppLocalizations.of(context);
    return _reasonOption.label(strings);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);
    final formatter = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => formatter.format(minor / 100, locale: locale);

    final action = ref.watch(collectionActionControllerProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: _isReviewing
          ? _buildReviewView(theme, strings, money, action.isLoading)
          : _buildFormView(theme, strings, money),
    );
  }

  Widget _buildFormView(
    ThemeData theme,
    AppLocalizations strings,
    String Function(int) money,
  ) {
    final double fullRemaining =
        (widget.collection.dueAmountMinor) / 100;
    final double currentPaid = widget.collection.paidAmountMinor / 100;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_note_rounded,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Edit Collection',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Quick preset amount chips
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                ActionChip(
                  avatar: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text('Original (${money(widget.collection.paidAmountMinor)})'),
                  onPressed: () => setState(() {
                    _amountController.text = currentPaid.toStringAsFixed(2);
                  }),
                ),
                ActionChip(
                  avatar: const Icon(Icons.check_circle_outline, size: 16),
                  label: Text('Full (${money(widget.collection.dueAmountMinor)})'),
                  onPressed: () => setState(() {
                    _amountController.text = fullRemaining.toStringAsFixed(2);
                  }),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            AppTextField(
              label: strings.collectionAmount,
              controller: _amountController,
              prefixIcon: const Icon(Icons.currency_rupee),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (String? value) => CollectionValidation.paymentAmount(
                value,
                maximumMinor: widget.collection.dueAmountMinor,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            DropdownButtonFormField<PaymentMethod>(
              initialValue: _method,
              decoration: InputDecoration(
                labelText: strings.paymentMode,
                prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              ),
              items: PaymentMethod.values
                  .map(
                    (PaymentMethod method) => DropdownMenuItem<PaymentMethod>(
                      value: method,
                      child: Text(method.name.toUpperCase()),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (PaymentMethod? value) {
                if (value != null) setState(() => _method = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(strings.collectedDate),
              subtitle: Text(
                MaterialLocalizations.of(context).formatFullDate(_date),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: _pickDate,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Mandatory Reason for Edit Dropdown
            DropdownButtonFormField<EditReasonOption>(
              initialValue: _reasonOption,
              decoration: const InputDecoration(
                labelText: 'Reason for Edit *',
                prefixIcon: Icon(Icons.report_problem_outlined),
              ),
              items: EditReasonOption.values
                  .map(
                    (EditReasonOption option) =>
                        DropdownMenuItem<EditReasonOption>(
                      value: option,
                      child: Text(option.label(strings)),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (EditReasonOption? value) {
                if (value != null) setState(() => _reasonOption = value);
              },
            ),
            if (_reasonOption == EditReasonOption.other) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Specify Reason *',
                controller: _customReasonController,
                validator: (String? val) =>
                    (val == null || val.trim().isEmpty)
                        ? 'Please enter a valid reason'
                        : null,
              ),
            ],
            const SizedBox(height: AppSpacing.md),

            AppTextField(
              label: strings.notes,
              controller: _notesController,
              maxLines: 2,
              textInputAction: TextInputAction.newline,
            ),
            const SizedBox(height: AppSpacing.xl),

            AppPrimaryButton(
              label: 'Review Changes',
              icon: Icons.rate_review_outlined,
              useGradient: true,
              onPressed: _proceedToReview,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewView(
    ThemeData theme,
    AppLocalizations strings,
    String Function(int) money,
    bool isLoading,
  ) {
    final int newAmountMinor =
        CollectionValidation.amountToMinor(_amountController.text) ?? 0;
    final int oldAmountMinor = widget.collection.paidAmountMinor;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _isReviewing = false),
              ),
              Text(
                'Review Edit Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          AppCard(
            child: Column(
              children: <Widget>[
                _ReviewRow(
                  label: 'Amount',
                  oldValue: money(oldAmountMinor),
                  newValue: money(newAmountMinor),
                ),
                const Divider(),
                _ReviewRow(
                  label: 'Payment Method',
                  oldValue: widget.collection.paymentMethod.name.toUpperCase(),
                  newValue: _method.name.toUpperCase(),
                ),
                const Divider(),
                _ReviewRow(
                  label: 'Date',
                  oldValue: MaterialLocalizations.of(context).formatShortDate(
                    widget.collection.paymentDate ?? widget.collection.createdAt,
                  ),
                  newValue: MaterialLocalizations.of(context).formatShortDate(_date),
                ),
                const Divider(),
                _ReviewRow(
                  label: 'Reason',
                  newValue: _finalReason,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          AppPrimaryButton(
            label: 'Confirm & Save',
            icon: Icons.check_circle_rounded,
            useGradient: true,
            isLoading: isLoading,
            onPressed: isLoading ? null : _submit,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  void _proceedToReview() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_reasonOption == EditReasonOption.other &&
        _customReasonController.text.trim().isEmpty) {
      return;
    }
    setState(() => _isReviewing = true);
  }

  Future<void> _pickDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: widget.collection.scheduledDate,
      lastDate: DateTime.now(),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _submit() async {
    final int amountMinor =
        CollectionValidation.amountToMinor(_amountController.text)!;

    final EditCollectionInput input = EditCollectionInput(
      amountMinor: amountMinor,
      paymentMethod: _method,
      paymentDate: _date,
      reason: _finalReason,
      notes: _notesController.text.trim(),
    );

    final Collection? result = await ref
        .read(collectionActionControllerProvider.notifier)
        .edit(widget.collection.id, input);

    if (!mounted) return;

    if (result != null) {
      Navigator.of(context).pop(result);
    }
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.newValue,
    this.oldValue,
  });

  final String label;

  final String? oldValue;
  final String newValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: theme.textTheme.bodyMedium),
          if (oldValue != null)
            Row(
              children: <Widget>[
                Text(
                  oldValue!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: theme.colorScheme.error,
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 14),
                Text(
                  newValue,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            )
          else
            Flexible(
              child: Text(
                newValue,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
