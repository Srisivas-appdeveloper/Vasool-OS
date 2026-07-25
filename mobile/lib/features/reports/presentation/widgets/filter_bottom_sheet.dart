import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/domain/entities/customer_query.dart';
import 'package:vasool_os/features/reports/domain/entities/report_filter.dart';
import 'package:vasool_os/features/reports/presentation/controllers/customer_ledger_providers.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

/// Narrows a report beyond its date range: a specific customer, "my
/// collections only", collection status, and payment method. The period
/// itself is chosen on the page via [ReportDateRangePicker], not here.
class ReportFilterSheet extends ConsumerStatefulWidget {
  const ReportFilterSheet({
    required this.initialFilter,
    required this.initialSort,
    required this.myCollectorId,
    this.customerFilterEnabled = true,
    super.key,
  });

  final bool customerFilterEnabled;
  final ReportFilter initialFilter;
  final ReportSort initialSort;
  final String myCollectorId;

  @override
  ConsumerState<ReportFilterSheet> createState() => _ReportFilterSheetState();
}

class _ReportFilterSheetState extends ConsumerState<ReportFilterSheet> {
  final TextEditingController _customerSearch = TextEditingController();
  Timer? _debounce;
  String? _customerId;
  String? _customerLabel;
  late Set<PaymentMethod> _paymentMethods;
  late ReportSort _sort;
  late Set<PaymentStatus> _statuses;
  String _term = '';
  bool _myCollectionsOnly = false;

  @override
  void initState() {
    super.initState();
    _statuses = <PaymentStatus>{...widget.initialFilter.statuses};
    _paymentMethods = <PaymentMethod>{...widget.initialFilter.paymentMethods};
    _sort = widget.initialSort;
    _customerId = widget.initialFilter.customerId;
    _myCollectionsOnly =
        widget.initialFilter.collectorId == widget.myCollectorId &&
        widget.initialFilter.collectorId != null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _customerSearch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    return SafeArea(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              strings.filterCollections,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            if (widget.customerFilterEnabled) ...<Widget>[
              Text(strings.customerFilterLabel, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              if (_customerId != null && _customerLabel != null)
                Chip(
                  label: Text(_customerLabel!),
                  onDeleted: () => setState(() {
                    _customerId = null;
                    _customerLabel = null;
                    _customerSearch.clear();
                    _term = '';
                  }),
                )
              else ...<Widget>[
                AppTextField(
                  label: strings.searchCustomers,
                  controller: _customerSearch,
                  onChanged: _onSearchChanged,
                ),
                if (_term.trim().isNotEmpty) _customerResults(),
              ],
              const SizedBox(height: AppSpacing.md),
            ],
            Text(strings.collectorFilterLabel, style: Theme.of(context).textTheme.titleSmall),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(strings.myCollectionsOnly),
              value: _myCollectionsOnly,
              onChanged: (bool value) =>
                  setState(() => _myCollectionsOnly = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(strings.status, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: PaymentStatus.values
                  .map(
                    (PaymentStatus status) => FilterChip(
                      label: Text(_capitalize(status.name)),
                      selected: _statuses.contains(status),
                      onSelected: (bool selected) => setState(() {
                        selected
                            ? _statuses.add(status)
                            : _statuses.remove(status);
                      }),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              strings.paymentMode,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: PaymentMethod.values
                  .map(
                    (PaymentMethod method) => FilterChip(
                      label: Text(_capitalize(method.name)),
                      selected: _paymentMethods.contains(method),
                      onSelected: (bool selected) => setState(() {
                        selected
                            ? _paymentMethods.add(method)
                            : _paymentMethods.remove(method);
                      }),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ReportSort>(
              initialValue: _sort,
              decoration: const InputDecoration(labelText: 'Sort by'),
              items: ReportSort.values
                  .map(
                    (ReportSort sort) => DropdownMenuItem<ReportSort>(
                      value: sort,
                      child: Text(switch (sort) {
                        ReportSort.dateDescending => 'Newest first',
                        ReportSort.dateAscending => 'Oldest first',
                        ReportSort.amountHighest => 'Highest amount',
                        ReportSort.amountLowest => 'Lowest amount',
                      }),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (ReportSort? value) {
                if (value != null) {
                  setState(() => _sort = value);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).pop((const ReportFilter(), ReportSort.dateDescending)),
                  child: Text(strings.resetFilter),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop((
                    ReportFilter(
                      customerId: _customerId,
                      collectorId: _myCollectionsOnly
                          ? widget.myCollectorId
                          : null,
                      statuses: _statuses,
                      paymentMethods: _paymentMethods,
                    ),
                    _sort,
                  )),
                  child: Text(strings.applyFilter),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _customerResults() {
    final AppLocalizations strings = AppLocalizations.of(context);
    final AsyncValue<CustomerPage> results = ref.watch(
      ledgerCustomerSearchProvider(_term),
    );
    return results.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: LinearProgressIndicator(),
      ),
      error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
      data: (CustomerPage page) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final Customer customer in page.items.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(customer.fullName),
              subtitle: Text(customer.customerCode),
              onTap: () => setState(() {
                _customerId = customer.id;
                _customerLabel = customer.fullName;
              }),
            ),
          if (page.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Text(strings.noMatchingCustomers),
            ),
        ],
      ),
    );
  }

  String _capitalize(String value) =>
      '${value[0].toUpperCase()}${value.substring(1)}';

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => setState(() => _term = value),
    );
  }
}
