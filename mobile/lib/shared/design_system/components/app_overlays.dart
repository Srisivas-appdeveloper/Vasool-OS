import 'package:flutter/material.dart';
import 'package:vasool_os/shared/design_system/components/app_buttons.dart';
import 'package:vasool_os/shared/design_system/tokens/app_tokens.dart';

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget> actions = const <Widget>[],
}) => showDialog<T>(
  context: context,
  builder: (BuildContext context) =>
      AlertDialog(title: Text(title), content: content, actions: actions),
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
  builder: (BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: AppSpacing.md,
      top: AppSpacing.sm,
      right: AppSpacing.md,
      bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
    ),
    child: child,
  ),
);

Future<bool> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AppConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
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
    super.key,
  });

  final String cancelLabel;
  final String confirmLabel;
  final bool destructive;
  final String message;
  final String title;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: Text(message),
    actions: <Widget>[
      AppSecondaryButton(
        label: cancelLabel,
        expand: false,
        onPressed: () => Navigator.of(context).pop(false),
      ),
      FilledButton(
        style: destructive
            ? FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              )
            : null,
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(confirmLabel),
      ),
    ],
  );
}
