import 'package:flutter/material.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CollectionTimeline extends StatelessWidget {
  const CollectionTimeline({required this.collection, super.key});

  final Collection collection;

  @override
  Widget build(BuildContext context) {
    final List<(String, DateTime, IconData)> entries =
        <(String, DateTime, IconData)>[
          ('Scheduled', collection.scheduledDate, Icons.event_outlined),
          ('Created offline', collection.createdAt, Icons.save_outlined),
          if (collection.paymentDate != null)
            (
              collection.status == PaymentStatus.paid
                  ? 'Payment completed'
                  : 'Payment recorded',
              collection.paymentDate!,
              Icons.payments_outlined,
            ),
          ('Last updated', collection.updatedAt, Icons.update),
        ];
    return AppCard(
      child: Column(
        children: entries
            .map(
              ((String, DateTime, IconData) entry) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(entry.$3),
                title: Text(entry.$1),
                subtitle: Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatFullDate(entry.$2.toLocal()),
                ),
              ),
            )
            .toList(growable: false),
      ),
    );
  }
}
