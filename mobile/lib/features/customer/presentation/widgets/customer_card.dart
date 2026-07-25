import 'package:flutter/material.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_avatar.dart';
import 'package:vasool_os/features/customer/presentation/widgets/customer_badge.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerCard extends StatelessWidget {
  const CustomerCard({
    required this.customer,
    required this.formattedOutstanding,
    required this.onTap,
    super.key,
  });

  final Customer customer;
  final String formattedOutstanding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label:
          '${customer.fullName}, ${customer.customerCode}, '
          '${l10n.outstanding} $formattedOutstanding',
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: <Widget>[
            CustomerAvatar(
              name: customer.fullName,
              photoPath: customer.photoPath,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          customer.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      CustomerBadge(status: customer.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(l10n.codeAndPhone(customer.customerCode, customer.mobileNumber)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${l10n.outstanding} $formattedOutstanding',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
