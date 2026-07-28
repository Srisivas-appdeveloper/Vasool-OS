import 'package:flutter/material.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class LoanSummaryCard extends StatelessWidget {
  const LoanSummaryCard({
    required this.loan,
    required this.loanAmount,
    required this.collectionAmount,
    required this.startDate,
    required this.endDate,
    this.nextCollectionDate,
    super.key,
  });

  final String collectionAmount;
  final String endDate;
  final LoanInformation loan;
  final String loanAmount;
  final String? nextCollectionDate;
  final String startDate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      child: Column(
        children: <Widget>[
          _row(context, l10n.loanAmount, loanAmount),
          _row(
            context,
            l10n.interest,
            '${_words(loan.interestType.name)} · '
            '${loan.interestRatePercent.toStringAsFixed(2)}%',
          ),
          _row(
            context,
            l10n.collection,
            '${_words(loan.collectionType.name)} · $collectionAmount',
          ),
          _row(context, l10n.startDate, startDate),
          _row(context, l10n.endDate, endDate),
          _row(context, 'Loan Duration', loan.durationText),
          _row(context, 'Total Installments', '${loan.totalInstallments}'),
          _row(context, 'Completed Installments', '${loan.completedInstallments}'),
          _row(context, 'Pending Installments', '${loan.pendingInstallments}'),
          _row(
            context,
            'Next Collection Date',
            nextCollectionDate ?? 'Loan Completed',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool isLast = false,
  }) => Padding(
    padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 110,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ],
    ),
  );

  String _words(String value) =>
      value.replaceAllMapped(RegExp(r'([A-Z])'), (Match m) => ' ${m[1]}');
}
