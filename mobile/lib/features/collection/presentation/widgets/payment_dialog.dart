import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

Future<String?> showCollectionNoteDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) => showBlurredDialog<String>(
  context: context,
  builder: (BuildContext context) => _CollectionNoteDialog(
    title: title,
    message: message,
    confirmLabel: confirmLabel,
    destructive: destructive,
  ),
);

class _CollectionNoteDialog extends StatefulWidget {
  const _CollectionNoteDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.destructive,
  });

  final String confirmLabel;
  final bool destructive;
  final String message;
  final String title;

  @override
  State<_CollectionNoteDialog> createState() => _CollectionNoteDialogState();
}

class _CollectionNoteDialogState extends State<_CollectionNoteDialog> {
  final TextEditingController _notes = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = AppLocalizations.of(context);
    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.xlarge),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(widget.message),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: strings.notes,
            controller: _notes,
            errorText: _error,
            maxLines: 3,
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(
          style: widget.destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                )
              : null,
          onPressed: () {
            if (_notes.text.trim().isEmpty) {
              setState(() => _error = strings.requiredField);
              return;
            }
            Navigator.of(context).pop(_notes.text.trim());
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
