import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/theme/theme_mode_controller.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

class ThemeSelector extends ConsumerWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(themeModeProvider);
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final modes = [
      (ThemeMode.light, strings.lightTheme, Icons.light_mode_outlined),
      (ThemeMode.dark, strings.darkTheme, Icons.dark_mode_outlined),
      (ThemeMode.system, strings.systemTheme, Icons.brightness_auto_outlined),
    ];

    return Column(
      children: modes.map((item) {
        final (mode, title, icon) = item;
        final isSelected = currentMode == mode;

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
            leading: Icon(
              icon,
              color: isSelected ? colorScheme.primary : colorScheme.onSurface,
            ),
            title: Text(
              title,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: colorScheme.primary)
                : null,
            onTap: () async {
              await ref.read(themeModeProvider.notifier).setMode(mode);
            },
          ),
        );
      }).toList(),
    );
  }
}
