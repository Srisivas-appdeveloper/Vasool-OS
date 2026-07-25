import 'dart:async';

abstract interface class SessionTimeoutService {
  void recordUserActivity();

  void startMonitoring({required void Function() onTimeout});

  void stopMonitoring();

  bool isTimedOut();
}

final class DefaultSessionTimeoutService implements SessionTimeoutService {
  DefaultSessionTimeoutService({
    this.timeoutDuration = const Duration(minutes: 15),
    this.checkInterval = const Duration(seconds: 5),
  });

  final Duration timeoutDuration;
  final Duration checkInterval;
  DateTime _lastActivity = DateTime.now().toUtc();
  Timer? _timer;
  void Function()? _onTimeout;

  @override
  void recordUserActivity() {
    _lastActivity = DateTime.now().toUtc();
  }

  @override
  void startMonitoring({required void Function() onTimeout}) {
    _onTimeout = onTimeout;
    _timer?.cancel();
    _timer = Timer.periodic(checkInterval, (_) {
      if (isTimedOut()) {
        _timer?.cancel();
        _onTimeout?.call();
      }
    });
  }

  @override
  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  bool isTimedOut() {
    return DateTime.now().toUtc().difference(_lastActivity) >= timeoutDuration;
  }
}
