import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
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
  group('AppPreferences.readOnboardingCompleted/writeOnboardingCompleted', () {
    test('defaults to false when nothing has been written yet', () {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      expect(preferences.readOnboardingCompleted(), isFalse);
    });

    test('persists true after being written', () async {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      await preferences.writeOnboardingCompleted(true);
      expect(preferences.readOnboardingCompleted(), isTrue);
    });

    test('can be written back to false', () async {
      final AppPreferences preferences = AppPreferences(_InMemoryBox());
      await preferences.writeOnboardingCompleted(true);
      await preferences.writeOnboardingCompleted(false);
      expect(preferences.readOnboardingCompleted(), isFalse);
    });
  });
}
