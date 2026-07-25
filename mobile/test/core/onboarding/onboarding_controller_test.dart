import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:vasool_os/core/onboarding/onboarding_controller.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/storage/app_preferences.dart';

final class _InMemoryBox implements Box<Object?> {
  final Map<dynamic, dynamic> _data = <dynamic, dynamic>{};

  @override
  Object? get(dynamic key, {Object? defaultValue}) =>
      _data[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, Object? value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(dynamic key) async {
    _data.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('OnboardingController', () {
    test('defaults to not completed, then persists completion', () async {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      final ProviderContainer container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(onboardingCompletedProvider), isFalse);

      await container.read(onboardingCompletedProvider.notifier).complete();

      expect(container.read(onboardingCompletedProvider), isTrue);
      expect(preferences.readOnboardingCompleted(), isTrue);
    });

    test('a fresh controller reads a previously persisted completion', () {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      unawaited(preferences.writeOnboardingCompleted(true));
      final ProviderContainer container = ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(onboardingCompletedProvider), isTrue);
    });
  });
}
