import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/network/backend_reachability_service.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/sync/connectivity_service.dart';

final class _FakeConnectivity implements Connectivity {
  final StreamController<List<ConnectivityResult>> _controller =
      StreamController<List<ConnectivityResult>>.broadcast();
  List<ConnectivityResult> current = <ConnectivityResult>[
    ConnectivityResult.wifi,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _controller.stream;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  void emit(List<ConnectivityResult> results) {
    current = results;
    _controller.add(results);
  }

  void dispose() => unawaited(_controller.close());
}

final class _FakeReachability implements BackendReachabilityService {
  NetworkException? result;
  int checks = 0;

  @override
  Future<NetworkException?> check() async {
    checks += 1;
    return result;
  }
}

void main() {
  group('EnhancedSyncConnectivityService watchdog', () {
    late _FakeConnectivity connectivity;
    late _FakeReachability reachability;
    late EnhancedSyncConnectivityService service;

    setUp(() {
      connectivity = _FakeConnectivity();
      reachability = _FakeReachability();
      service = EnhancedSyncConnectivityService(
        connectivity: connectivity,
        reachabilityService: reachability,
        recoveryProbeInterval: const Duration(milliseconds: 40),
      );
    });

    tearDown(() => connectivity.dispose());

    test('recovers to online within seconds when the backend comes back, '
        'without any hardware change', () async {
      // Device has wifi, but the backend probe fails -> reported offline.
      reachability.result = const NoInternetException();

      final List<ConnectionQuality> events = <ConnectionQuality>[];
      final StreamSubscription<ConnectionQuality> sub = service.qualityChanges
          .listen(events.add);
      addTearDown(sub.cancel);

      await pumpEventQueue();
      expect(events, <ConnectionQuality>[ConnectionQuality.offline]);

      // Backend recovers — no hardware event fires. Only the watchdog can
      // notice and flip the app back online.
      reachability.result = null;

      await _waitFor(() => events.contains(ConnectionQuality.online));
      expect(events.last, ConnectionQuality.online);
      // Several probes happened thanks to the watchdog timer.
      expect(reachability.checks, greaterThan(1));
    });

    test('emits hardware-driven changes immediately', () async {
      final List<ConnectionQuality> events = <ConnectionQuality>[];
      final StreamSubscription<ConnectionQuality> sub = service.qualityChanges
          .listen(events.add);
      addTearDown(sub.cancel);

      await pumpEventQueue();
      expect(events, <ConnectionQuality>[ConnectionQuality.online]);

      connectivity.emit(<ConnectivityResult>[ConnectivityResult.none]);

      await _waitFor(() => events.contains(ConnectionQuality.offline));
      expect(events.last, ConnectionQuality.offline);
    });

    test('does not re-emit while the state stays the same', () async {
      reachability.result = null;
      final List<ConnectionQuality> events = <ConnectionQuality>[];
      final StreamSubscription<ConnectionQuality> sub = service.qualityChanges
          .listen(events.add);
      addTearDown(sub.cancel);

      await pumpEventQueue();
      // Let several watchdog ticks pass.
      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(events, <ConnectionQuality>[ConnectionQuality.online]);
      expect(reachability.checks, greaterThan(1));
    });
  });
}

Future<void> _waitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  final Stopwatch stopwatch = Stopwatch()..start();
  while (!condition()) {
    if (stopwatch.elapsed > timeout) {
      fail('Condition not met within $timeout');
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}
