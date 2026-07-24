import 'package:flutter/material.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';

class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({required this.status, super.key});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final (Color, IconData) appearance = switch (status) {
      PaymentStatus.paid => (colors.primary, Icons.check_circle_outline),
      PaymentStatus.partial => (colors.tertiary, Icons.timelapse),
      PaymentStatus.missed => (colors.error, Icons.event_busy_outlined),
      PaymentStatus.cancelled => (colors.outline, Icons.cancel_outlined),
      PaymentStatus.pending => (colors.secondary, Icons.schedule),
    };
    final String label =
        '${status.name[0].toUpperCase()}${status.name.substring(1)}';
    return Semantics(
      label: 'Payment status: $label',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: appearance.$1.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(appearance.$2, size: 16, color: appearance.$1),
              const SizedBox(width: 5),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: appearance.$1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
