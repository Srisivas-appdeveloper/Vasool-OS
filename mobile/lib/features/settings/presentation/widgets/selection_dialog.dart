import 'package:flutter/material.dart';

class SelectionOption<T> {
  const SelectionOption({
    required this.value,
    required this.label,
    this.description,
  });

  final T value;
  final String label;
  final String? description;
}

class SelectionDialog<T> extends StatelessWidget {
  const SelectionDialog({
    required this.title,
    required this.options,
    required this.selectedValue,
    super.key,
  });

  final String title;
  final List<SelectionOption<T>> options;
  final T selectedValue;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<SelectionOption<T>> options,
    required T selectedValue,
  }) {
    return showDialog<T>(
      context: context,
      builder: (context) => SelectionDialog<T>(
        title: title,
        options: options,
        selectedValue: selectedValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(title),
      contentPadding: const EdgeInsets.only(top: 12, bottom: 12),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((option) {
            final isSelected = option.value == selectedValue;
            return ListTile(
              leading: Radio<T>(
                value: option.value,
                // ignore: deprecated_member_use
                groupValue: selectedValue,
                // ignore: deprecated_member_use
                onChanged: (val) {
                  if (val != null) {
                    Navigator.of(context).pop(val);
                  }
                },
              ),
              title: Text(option.label, style: theme.textTheme.bodyLarge),
              subtitle: option.description != null
                  ? Text(option.description!, style: theme.textTheme.bodySmall)
                  : null,
              selected: isSelected,
              onTap: () => Navigator.of(context).pop(option.value),
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
