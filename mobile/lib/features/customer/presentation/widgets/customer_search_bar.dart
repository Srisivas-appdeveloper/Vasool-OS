import 'package:flutter/material.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class CustomerSearchBar extends StatelessWidget {
  const CustomerSearchBar({
    required this.onChanged,
    this.controller,
    this.onClear,
    super.key,
  });

  final TextEditingController? controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => AppSearchBar(
    controller: controller,
    hintText: AppLocalizations.of(context).customerSearchHint,
    onChanged: onChanged,
    onClear: onClear,
  );
}
