import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.initialValue,
    this.errorText,
    this.helperText,
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.obscureText = false,
    this.autofillHints,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.readOnly = false,
    this.suffixIcon,
    this.textInputAction,
    this.validator,
    super.key,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? errorText;
  final String? helperText;
  final String? hintText;
  final TextInputType? keyboardType;
  final String label;
  final int maxLines;
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;
  final bool readOnly;
  final Widget? suffixIcon;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: controller == null ? initialValue : null,
    autofillHints: autofillHints,
    enabled: enabled,
    readOnly: readOnly,
    obscureText: obscureText,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    maxLines: obscureText ? 1 : maxLines,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    ),
  );
}

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onClear,
    super.key,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => SearchBar(
    controller: controller,
    hintText: hintText,
    leading: const Icon(Icons.search),
    onChanged: onChanged,
    trailing: onClear == null
        ? null
        : <Widget>[
            IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: onClear,
              icon: const Icon(Icons.close),
            ),
          ],
  );
}
