import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final currentCode = currentLocale?.languageCode ?? 'en';
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final languages = [
      ('en', strings.english, 'English (United States)', '🇺🇸'),
      ('ta', strings.tamil, 'தமிழ் (Tamil)', '🇮🇳'),
    ];

    return Column(
      children: languages.map((item) {
        final (code, name, subtitle, flag) = item;
        final isSelected = currentCode == code;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          elevation: isSelected ? 2 : 0,
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: isSelected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: ListTile(
            leading: Text(
              flag,
              style: const TextStyle(fontSize: 24),
            ),
            title: Text(
              name,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            subtitle: Text(subtitle),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: colorScheme.primary)
                : null,
            onTap: () async {
              await ref.read(localeProvider.notifier).setLocale(Locale(code));
            },
          ),
        );
      }).toList(),
    );
  }
}
