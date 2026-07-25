import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/router/app_routes.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_badge.dart';
import 'package:vasool_os/features/reports/domain/entities/customer_ledger.dart';
import 'package:vasool_os/features/reports/presentation/controllers/customer_ledger_providers.dart';
import 'package:vasool_os/features/reports/presentation/widgets/customer_ledger_card.dart';
import 'package:vasool_os/features/reports/presentation/widgets/empty_report_state.dart';
import 'package:vasool_os/features/reports/presentation/widgets/export_button.dart';
import 'package:vasool_os/features/reports/presentation/widgets/report_skeleton.dart';
import 'package:vasool_os/features/reports/presentation/widgets/summary_tile.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerLedgerPage extends StatelessWidget {
  const CustomerLedgerPage({this.customerId, super.key});

  final String? customerId;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final String? id = customerId;
    return Scaffold(
      appBar: VasoolAppBar(
        title: strings.customerLedger,
        actions: const <Widget>[ExportButton()],
      ),
      body: id == null ? const _CustomerPicker() : _LedgerBody(customerId: id),
    );
  }
}

class _CustomerPicker extends ConsumerStatefulWidget {
  const _CustomerPicker();

  @override
  ConsumerState<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends ConsumerState<_CustomerPicker> {
  final TextEditingController _search = TextEditingController();
  String _term = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final String term = _term.trim();
    final AsyncValue<CustomerPage>? results = term.isEmpty
        ? null
        : ref.watch(ledgerCustomerSearchProvider(term));
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppSearchBar(
            controller: _search,
            hintText: strings.customerSearchHint,
            onChanged: (String value) => setState(() => _term = value),
            onClear: _search.text.isEmpty
                ? null
                : () {
                    _search.clear();
                    setState(() => _term = '');
                  },
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: term.isEmpty
                ? EmptyReportState(
                    title: strings.findCustomer,
                    message: strings.findCustomerMessage,
                    icon: Icons.person_search_outlined,
                  )
                : results!.when(
                    loading: () => const AppLoadingIndicator(),
                    error: (Object error, StackTrace stack) => EmptyReportState(
                      title: strings.searchUnavailable,
                      message: strings.localSearchError,
                    ),
                    data: (CustomerPage page) => page.items.isEmpty
                        ? EmptyReportState(
                            title: strings.noMatchingCustomers,
                            message: strings.noMatchingCustomersMessage,
                            icon: Icons.search_off,
                          )
                        : ListView.separated(
                            itemCount: page.items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (BuildContext context, int index) {
                              final Customer customer = page.items[index];
                              return AppCustomerCard(
                                name: customer.fullName,
                                subtitle: customer.customerCode,
                                onTap: () => context.push(
                                  AppRoutes.reportsCustomerLedgerFor(
                                    customer.id,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LedgerBody extends ConsumerWidget {
  const _LedgerBody({required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final AsyncValue<CustomerLedger?> value = ref.watch(
      customerLedgerProvider(customerId),
    );
    return value.when(
      loading: () => const ReportSkeleton(),
      error: (Object error, StackTrace stack) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(customerLedgerProvider(customerId)),
          child: Text(strings.retry),
        ),
      ),
      data: (CustomerLedger? ledger) => ledger == null
          ? EmptyReportState(
              title: strings.customerNotFound,
              message: strings.customerRemovedMessage,
              icon: Icons.person_off_outlined,
            )
          : _Ledger(ledger: ledger),
    );
  }
}

class _Ledger extends ConsumerWidget {
  const _Ledger({required this.ledger});

  final CustomerLedger ledger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final Customer customer = ledger.customer;
    final currency = ref.watch(currencyFormatterProvider);
    final dates = ref.watch(dateFormatterProvider);
    final String locale = Localizations.localeOf(context).toLanguageTag();
    String money(int minor) => currency.format(minor / 100, locale: locale);
    final bool wide = MediaQuery.sizeOf(context).width >= 600;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        AppCard(
          child: Row(
            children: <Widget>[
              CustomerAvatar(
                name: customer.fullName,
                photoPath: customer.photoPath,
                radius: 28,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      customer.fullName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(AppLocalizations.of(context).codeAndPhone(customer.customerCode, customer.mobileNumber)),
                    const SizedBox(height: AppSpacing.xs),
                    CustomerBadge(status: customer.status),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          crossAxisCount: wide ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: wide ? 1.4 : 1.1,
          children: <Widget>[
            SummaryTile(
              label: strings.loanAmount,
              value: money(customer.loan.loanAmountMinor),
              icon: Icons.account_balance_outlined,
            ),
            SummaryTile(
              label: strings.totalPaid,
              value: money(customer.loan.totalPaidMinor),
              icon: Icons.check_circle_outline,
            ),
            SummaryTile(
              label: strings.outstanding,
              value: money(customer.loan.outstandingAmountMinor),
              icon: Icons.hourglass_bottom_outlined,
            ),
            SummaryTile(
              label: strings.balance,
              value: money(customer.loan.balanceMinor),
              icon: Icons.balance_outlined,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppSectionHeader(title: strings.paymentHistory),
        const SizedBox(height: AppSpacing.sm),
        if (ledger.entries.isEmpty)
          EmptyReportState(
            title: strings.noPaymentHistory,
            message: strings.paymentHistoryPlaceholder,
          )
        else
          for (final CustomerLedgerEntry entry in ledger.entries) ...<Widget>[
            CustomerLedgerCard(
              entry: entry,
              dateLabel: dates.date(entry.scheduledDate, locale),
              dueLabel: money(entry.dueAmountMinor),
              paidLabel: money(entry.paidAmountMinor),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        const SizedBox(height: AppSpacing.lg),
        AppSectionHeader(title: strings.notes),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Text(customer.notes.isEmpty ? strings.noNotes : customer.notes),
        ),
      ],
    );
  }
}
