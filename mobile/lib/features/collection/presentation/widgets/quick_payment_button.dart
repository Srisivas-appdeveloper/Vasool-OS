import 'package:flutter/material.dart';

class QuickPaymentButton extends StatelessWidget {
  const QuickPaymentButton({
    required this.onPressed,
    this.enabled = true,
    super.key,
  });

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: 'Mark fully paid',
    onPressed: enabled ? onPressed : null,
    icon: const Icon(Icons.done_all),
  );
}
