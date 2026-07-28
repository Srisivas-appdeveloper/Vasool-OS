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

  void _setAmount(double val) {
    setState(() {
      _amount.text = val.toStringAsFixed(2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context);
    final action = ref.watch(collectionActionControllerProvider);
    final currency = ref.watch(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);

    final double fullRemaining = widget.collection.remainingAmountMinor / 100;
    final double halfRemaining = (widget.collection.remainingAmountMinor / 200);

    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: <Widget>[
                // Collection Info Banner
                AppCard(
                  child: Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: theme.colorScheme.onPrimaryContainer,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.collection.collectionCode,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              strings.collectedDate,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Outstanding Amount Breakdown Card
                OutstandingAmountCard(
                  due: money(widget.collection.dueAmountMinor),
                  paid: money(widget.collection.paidAmountMinor),
                  remaining: money(widget.collection.remainingAmountMinor),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Quick Preset Amount Chips
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    ActionChip(
                      avatar: const Icon(Icons.check_circle_outline, size: 16),
                      label: Text('Full (${money(widget.collection.remainingAmountMinor)})'),
                      onPressed: () => _setAmount(fullRemaining),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.pie_chart_outline, size: 16),
                      label: Text('50% (${money((widget.collection.remainingAmountMinor / 2).round())})'),
                      onPressed: () => _setAmount(halfRemaining),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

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
                AppTextField(
                  label: strings.notes,
                  controller: _notes,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: AppPrimaryButton(
                label: strings.recordPayment,
                icon: Icons.check_circle_rounded,
                useGradient: true,
                isLoading: action.isLoading,
                onPressed: action.isLoading ? null : _submit,
              ),
            ),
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
      final int amountMinor = CollectionValidation.amountToMinor(_amount.text)!;
      final Collection? result = await ref
          .read(collectionActionControllerProvider.notifier)
          .record(
            widget.collection.id,
            PaymentInput(
              amountMinor: amountMinor,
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

      await _showSuccessDialog(amountMinor);
      if (mounted) {
        context.pop();
      }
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

  Future<void> _showSuccessDialog(int amountMinor) async {
    final strings = AppLocalizations.of(context);
    final currency = ref.read(currencyFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final String formatted = currency.format(amountMinor / 100, locale: locale);

    await showPaymentSuccessDialog(
      context: context,
      title: strings.paymentRecorded,
      amountFormatted: formatted,
      confirmLabel: strings.confirm,
    );
  }

  String _methodLabel(PaymentMethod method, AppLocalizations strings) => switch (method) {
    PaymentMethod.cash => strings.cash,
    PaymentMethod.upi => strings.upi,
    PaymentMethod.bankTransfer => strings.bankTransfer,
    PaymentMethod.card => strings.cheque,
    PaymentMethod.other => strings.none,
  };
}
