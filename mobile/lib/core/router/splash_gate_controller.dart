import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final NotifierProvider<SplashGateController, bool> splashMinimumElapsedProvider =
    NotifierProvider<SplashGateController, bool>(SplashGateController.new);

/// Guarantees the splash screen stays visible for a minimum, premium-feeling
/// duration even when the session-restore check (or the onboarding/local
/// storage reads it depends on) resolves near-instantly, so the fade/scale
/// animation never gets cut off mid-flight. The router redirect treats
/// "still within this window" the same as "still loading".
final class SplashGateController extends Notifier<bool> {
  static const Duration minimumSplashDuration = Duration(milliseconds: 2200);

  Timer? _timer;

  @override
  bool build() {
    ref.onDispose(() => _timer?.cancel());
    _timer = Timer(minimumSplashDuration, () => state = true);
    return false;
  }
}
