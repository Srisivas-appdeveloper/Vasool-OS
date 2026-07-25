import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/collection/domain/entities/collection_failure.dart';
import 'package:vasool_os/features/collection/domain/entities/payment_input.dart';
import 'package:vasool_os/features/collection/domain/validation/collection_validation.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_action_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_details_controller.dart';
import 'package:vasool_os/features/collection/presentation/widgets/outstanding_amount_card.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class PaymentEntryPage extends ConsumerWidget {
  const PaymentEntryPage({required this.collectionId, super.key});

  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final value = ref.watch(collectionDetailsProvider(collectionId));
    return Scaffold(
      appBar: VasoolAppBar(title: strings.recordPayment),
      body: value.when(
        loading: () => AppLoadingIndicator(label: strings.recordPayment),
        error: (Object error, StackTrace stack) => AppErrorState(
          title: strings.unexpectedError,
          message: error.toString(),
          retryLabel: strings.retry,
          onRetry: () =>
              ref.invalidate(collectionDetailsProvider(collectionId)),
        ),
        data: (Collection? collection) => collection == null
            ? AppEmptyState(
                icon: Icons.money_off,
                title: strings.noCollectionsYet,
                message: strings.noCollectionsMessage,
              )
            : _PaymentForm(collection: collection),
      ),
    );
  }
}

class _PaymentForm extends ConsumerStatefulWidget {
  const _PaymentForm({required this.collection});

  final Collection collection;

  @override
  ConsumerState<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends ConsumerState<_PaymentForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  final TextEditingController _notes = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  DateTime _date = DateTime.now();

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
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final action = ref.watch(collectionActionControllerProvider);
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          OutstandingAmountCard(
            due: money(widget.collection.dueAmountMinor),
            paid: money(widget.collection.paidAmountMinor),
            remaining: money(widget.collection.remainingAmountMinor),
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
            decoration: InputDecoration(labelText: strings.paymentMode),
            items: PaymentMethod.values
                .map(
                  (PaymentMethod method) => DropdownMenuItem<PaymentMethod>(
                    value: method,
                    child: Text(_methodLabel(method, strings)),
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
            ),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _pickDate,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: strings.notes,
            controller: _notes,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(
            label: strings.recordPayment,
            icon: Icons.check,
            isLoading: action.isLoading,
            onPressed: action.isLoading ? null : _submit,
          ),
        ],
      ),
    );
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
    final strings = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String? dateError = CollectionValidation.paymentDate(_date);
    if (dateError != null) {
      showAppSnackBar(context, message: dateError, isError: true);
      return;
    }
    TextInput.finishAutofillContext();
    try {
      final Collection? result = await ref
          .read(collectionActionControllerProvider.notifier)
          .record(
            widget.collection.id,
            PaymentInput(
              amountMinor: CollectionValidation.amountToMinor(_amount.text)!,
              paymentMethod: _method,
              paymentDate: _date,
              notes: _notes.text.trim(),
            ),
          );
      if (!mounted) return;
      if (result == null) {
        final Object? error = ref
            .read(collectionActionControllerProvider)
            .error;
        showAppSnackBar(
          context,
          message: error is CollectionFailure
              ? error.userMessage
              : strings.unexpectedError,
          isError: true,
        );
        return;
      }
      showAppSnackBar(context, message: strings.paymentRecorded);
      context.pop();
    } on Object {
      if (mounted) {
        showAppSnackBar(
          context,
          message: strings.unexpectedError,
          isError: true,
        );
      }
    }
  }

  String _methodLabel(PaymentMethod method, AppLocalizations strings) => switch (method) {
    PaymentMethod.cash => strings.cash,
    PaymentMethod.upi => strings.upi,
    PaymentMethod.bankTransfer => strings.bankTransfer,
    PaymentMethod.card => strings.cheque,
    PaymentMethod.other => strings.none,
  };
}
