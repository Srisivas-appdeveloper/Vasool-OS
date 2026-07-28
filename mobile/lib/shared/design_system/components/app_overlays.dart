import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/components/app_buttons.dart';
import 'package:vasool_os/shared/design_system/tokens/app_tokens.dart';

/// Shows [child] with a soft blurred scrim and a fade + scale entrance,
/// matching the app's premium dialog motion. Shared by [showAppDialog] and
/// [showConfirmationDialog] so every dialog opens the same way.
Future<T?> showBlurredDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.4),
  transitionDuration: AppDurations.standard,
  pageBuilder: (BuildContext context, _, _) => builder(context),
  transitionBuilder:
      (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) => BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 4 * animation.value,
          sigmaY: 4 * animation.value,
        ),
        child: FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: AppCurves.decelerate),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(
              CurvedAnimation(parent: animation, curve: AppCurves.emphasize),
            ),
            child: child,
          ),
        ),
      ),
);

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget> actions = const <Widget>[],
  IconData? icon,
}) => showBlurredDialog<T>(
  context: context,
  builder: (BuildContext context) => AlertDialog(
    shape: const RoundedRectangleBorder(borderRadius: AppRadii.xlarge),
    title: icon == null
        ? Text(title)
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
    content: content,
    actions: actions,
  ),
);

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required Widget child,
  bool isScrollControlled = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: isScrollControlled,
  showDragHandle: true,
  useSafeArea: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        top: AppSpacing.xs,
        right: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: child,
    ),
  ),
);

Future<bool> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
  IconData? icon,
}) async =>
    await showBlurredDialog<bool>(
      context: context,
      builder: (BuildContext context) => AppConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
        icon: icon,
      ),
    ) ??
    false;

class AppConfirmationDialog extends StatelessWidget {
  const AppConfirmationDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.destructive = false,
    this.icon,
    super.key,
  });

  final String cancelLabel;
  final String confirmLabel;
  final bool destructive;
  final IconData? icon;
  final String message;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIcon = icon ?? (destructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded);
    final iconColor = destructive ? AppColors.overdue : theme.colorScheme.primary;

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.xlarge),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      title: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(effectiveIcon, size: 36, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      content: Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      actions: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: AppSecondaryButton(
                label: cancelLabel,
                expand: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: FilledButton(
                style: destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: AppColors.overdue,
                        foregroundColor: theme.colorScheme.onError,
                      )
                    : null,
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmLabel),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
