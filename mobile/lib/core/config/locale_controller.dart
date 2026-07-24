import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';

final NotifierProvider<LocaleController, Locale?> localeProvider =
    NotifierProvider<LocaleController, Locale?>(LocaleController.new);

final class LocaleController extends Notifier<Locale?> {
  static const Set<String> supportedLanguageCodes = <String>{'en', 'ta'};

  @override
  Locale? build() => ref.watch(appPreferencesProvider).readLocale();

  Future<void> setLocale(Locale? locale) async {
    if (locale != null &&
        !supportedLanguageCodes.contains(locale.languageCode)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }
    state = locale;
    await ref.read(appPreferencesProvider).writeLocale(locale);
  }
}
