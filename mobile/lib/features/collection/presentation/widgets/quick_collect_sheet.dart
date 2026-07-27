import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/domain/validation/collection_validation.dart';
import 'package:vasool_os/features/collection/presentation/controllers/today_collection_workflow_controller.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Opens the quick-collection sheet for [collection]/[customer]. Returns the
/// updated [Collection] if a payment was recorded, or `null` if cancelled.
Future<Collection?> showQuickCollectSheet({
  required BuildContext context,
  required Collection collection,
  required Customer customer,
}) => showAppBottomSheet<Collection>(
  context: context,
  child: _QuickCollectSheet(collection: collection, customer: customer),
);

class _QuickCollectSheet extends ConsumerStatefulWidget {
  const _QuickCollectSheet({required this.collection, required this.customer});

  final Collection collection;
  final Customer customer;

  @override
  ConsumerState<_QuickCollectSheet> createState() => _QuickCollectSheetState();
}

class _QuickCollectSheetState extends ConsumerState<_QuickCollectSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  PaymentMethod _method = PaymentMethod.cash;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: (widget.collection.remainingAmountMinor / 100).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CustomerAvatar(
                name: widget.customer.fullName,
                photoPath: widget.customer.photoPath,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  widget.customer.fullName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: strings.collectionAmount,
            controller: _amount,
            prefixIcon: const Icon(Icons.currency_rupee),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (String? value) => CollectionValidation.paymentAmount(
              value,
              maximumMinor: widget.collection.remainingAmountMinor,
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
                    child: Text(_methodLabel(method, strings)),
                  ),
                )
                .toList(growable: false),
            onChanged: (PaymentMethod? value) {
              if (value != null) {
                setState(() => _method = value);
              }
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          AppPrimaryButton(
            label: strings.recordPayment,
            icon: Icons.check_circle_rounded,
            useGradient: true,
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _submit,
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final strings = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSaving = true);
    final int amountMinor = CollectionValidation.amountToMinor(_amount.text)!;
    final Collection? result = await ref
        .read(todayCollectionWorkflowControllerProvider.notifier)
        .collectAndAdvance(
          widget.collection.id,
          widget.customer.id,
          PaymentInput(
            amountMinor: amountMinor,
            paymentMethod: _method,
            paymentDate: DateTime.now(),
          ),
        );
    if (!mounted) {
      return;
    }
    if (result == null) {
      setState(() => _isSaving = false);
      showAppSnackBar(context, message: strings.unexpectedError, isError: true);
      return;
    }
    Navigator.of(context).pop(result);
  }

  String _methodLabel(PaymentMethod method, AppLocalizations strings) =>
      switch (method) {
        PaymentMethod.cash => strings.cash,
        PaymentMethod.upi => strings.upi,
        PaymentMethod.bankTransfer => strings.bankTransfer,
        PaymentMethod.card => strings.cheque,
        PaymentMethod.other => strings.none,
      };
}
