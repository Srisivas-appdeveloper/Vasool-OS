import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

final class AppPreferences {
  AppPreferences(this._box);

  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';
  static const String _onboardingCompletedKey = 'onboarding_completed';

  final Box<Object?> _box;

  Locale? readLocale() {
    final Object? value = _box.get(_localeKey);
    return value is String && value.isNotEmpty ? Locale(value) : null;
  }

  ThemeMode readThemeMode() {
    final Object? value = _box.get(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (ThemeMode mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> writeLocale(Locale? locale) async {
    if (locale == null) {
      await _box.delete(_localeKey);
      return;
    }
    await _box.put(_localeKey, locale.languageCode);
  }

  Future<void> writeThemeMode(ThemeMode mode) =>
      _box.put(_themeModeKey, mode.name);

  bool readOnboardingCompleted() =>
      _box.get(_onboardingCompletedKey) as bool? ?? false;

  Future<void> writeOnboardingCompleted(bool completed) =>
      _box.put(_onboardingCompletedKey, completed);
}
