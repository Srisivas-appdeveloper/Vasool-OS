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
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Reached with a customer already chosen (from the Outstanding Report or a
/// deep link), or bare from the reports hub — in which case it shows a
/// customer picker before rendering the ledger itself.
class CustomerLedgerPage extends StatelessWidget {
  const CustomerLedgerPage({this.customerId, super.key});

  final String? customerId;

  @override
  Widget build(BuildContext context) {
    final String? id = customerId;
    return Scaffold(
      appBar: const VasoolAppBar(
        title: 'Customer ledger',
        actions: <Widget>[ExportButton()],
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
    final String term = _term.trim();
    // Only watch the search provider once there is a term: an empty query
    // would otherwise fetch the whole customer list on every picker open.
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
            hintText: 'Search customer name or code',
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
                ? const EmptyReportState(
                    title: 'Find a customer',
                    message: 'Search by name or customer code to open a ledger.',
                    icon: Icons.person_search_outlined,
                  )
                : results!.when(
                    loading: () => const AppLoadingIndicator(),
                    error: (Object error, StackTrace stack) => const EmptyReportState(
                      title: 'Search unavailable',
                      message: 'Try again in a moment.',
                    ),
                    data: (CustomerPage page) => page.items.isEmpty
                        ? const EmptyReportState(
                            title: 'No matching customers',
                            message: 'Try another name or customer code.',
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
    final AsyncValue<CustomerLedger?> value = ref.watch(
      customerLedgerProvider(customerId),
    );
    return value.when(
      loading: () => const ReportSkeleton(),
      error: (Object error, StackTrace stack) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(customerLedgerProvider(customerId)),
          child: const Text('Ledger unavailable. Tap to retry.'),
        ),
      ),
      data: (CustomerLedger? ledger) => ledger == null
          ? const EmptyReportState(
              title: 'Customer not found',
              message: 'This customer may have been removed.',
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
                    Text('${customer.customerCode} · ${customer.mobileNumber}'),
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
              label: 'Loan amount',
              value: money(customer.loan.loanAmountMinor),
              icon: Icons.account_balance_outlined,
            ),
            SummaryTile(
              label: 'Total paid',
              value: money(customer.loan.totalPaidMinor),
              icon: Icons.check_circle_outline,
            ),
            SummaryTile(
              label: 'Outstanding balance',
              value: money(customer.loan.outstandingAmountMinor),
              icon: Icons.hourglass_bottom_outlined,
            ),
            SummaryTile(
              label: 'Balance',
              value: money(customer.loan.balanceMinor),
              icon: Icons.balance_outlined,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppSectionHeader(title: 'Collection history · Payment timeline'),
        const SizedBox(height: AppSpacing.sm),
        if (ledger.entries.isEmpty)
          const EmptyReportState(
            title: 'No collections yet',
            message: 'Collections for this customer will appear here.',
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
        AppSectionHeader(title: 'Notes'),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Text(customer.notes.isEmpty ? 'No notes recorded.' : customer.notes),
        ),
      ],
    );
  }
}
