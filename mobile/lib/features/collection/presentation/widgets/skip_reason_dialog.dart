import 'package:flutter/material.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

Future<(CollectionSkipReason, String)?> showSkipReasonDialog({
  required BuildContext context,
}) => showBlurredDialog<(CollectionSkipReason, String)>(
  context: context,
  builder: (BuildContext context) => const _SkipReasonDialog(),
);

class _SkipReasonDialog extends StatefulWidget {
  const _SkipReasonDialog();

  @override
  State<_SkipReasonDialog> createState() => _SkipReasonDialogState();
}

class _SkipReasonDialogState extends State<_SkipReasonDialog> {
  final TextEditingController _notes = TextEditingController();
  CollectionSkipReason _reason = CollectionSkipReason.shopClosed;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(strings.skipCollection),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              strings.skipReasonLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            ...CollectionSkipReason.values.map(
              (CollectionSkipReason reason) =>
                  RadioListTile<CollectionSkipReason>(
                    contentPadding: EdgeInsets.zero,
                    value: reason,
                    // ignore: deprecated_member_use
                    groupValue: _reason,
                    title: Text(_label(reason, strings)),
                    // ignore: deprecated_member_use
                    onChanged: (CollectionSkipReason? value) {
                      if (value != null) {
                        setState(() => _reason = value);
                      }
                    },
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: strings.notes,
              controller: _notes,
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop((_reason, _notes.text.trim())),
          child: Text(strings.skipCollection),
        ),
      ],
    );
  }

  String _label(CollectionSkipReason reason, AppLocalizations strings) =>
      switch (reason) {
        CollectionSkipReason.shopClosed => strings.skipReasonShopClosed,
        CollectionSkipReason.customerNotAvailable =>
          strings.skipReasonCustomerNotAvailable,
        CollectionSkipReason.willPayLater => strings.skipReasonWillPayLater,
        CollectionSkipReason.phoneSwitchedOff =>
          strings.skipReasonPhoneSwitchedOff,
        CollectionSkipReason.requestedEveningVisit =>
          strings.skipReasonRequestedEveningVisit,
      };
}
