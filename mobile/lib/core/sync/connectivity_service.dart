import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:vasool_os/core/network/backend_reachability_service.dart';
import 'package:vasool_os/core/network/network_exceptions.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';

enum ConnectionQuality {
  online,
  offline,
  weakNetwork,
  meteredConnection,
}

abstract interface class SyncConnectivityService implements ConnectivityService {
  Stream<ConnectionQuality> get qualityChanges;

  Future<ConnectionQuality> currentQuality();
}

final class EnhancedSyncConnectivityService implements SyncConnectivityService {
  EnhancedSyncConnectivityService({
    Connectivity? connectivity,
    BackendReachabilityService? reachabilityService,
    AppLogger? logger,
    Duration recoveryProbeInterval = const Duration(seconds: 5),
  })  : _connectivity = connectivity ?? Connectivity(),
        _reachabilityService = reachabilityService,
        _logger = logger,
        _recoveryProbeInterval = recoveryProbeInterval;

  final Connectivity _connectivity;
  final BackendReachabilityService? _reachabilityService;
  final AppLogger? _logger;

  /// How often connectivity is re-evaluated even when the hardware reports
  /// no change. Without this, a backend that was briefly unreachable left
  /// the app stuck in the Offline state until the user toggled aeroplane
  /// mode or waited for the 15-minute periodic sync.
  final Duration _recoveryProbeInterval;

  @override
  Stream<NetworkStatus> get changes => _watchedStream(currentStatus);

  @override
  Stream<ConnectionQuality> get qualityChanges =>
      _watchedStream(currentQuality);

  /// Emits the current value immediately, then re-evaluates on (a) hardware
  /// connectivity events and (b) a periodic watchdog, emitting only when the
  /// value actually changes. The watchdog is what lets the app flip back to
  /// Online within seconds once the backend/internet recovers.
  Stream<T> _watchedStream<T>(Future<T> Function() evaluate) {
    StreamController<T>? controller;
    StreamSubscription<List<ConnectivityResult>>? hardwareSub;
    Timer? watchdog;
    T? lastEmitted;

    Future<void> reevaluate(String trigger) async {
      final T current = await evaluate();
      if (current != lastEmitted) {
        _logger?.info('Connectivity state changed', <String, Object?>{
          'from': lastEmitted is Enum ? (lastEmitted! as Enum).name : 'unknown',
          'to': (current as Enum).name,
          'trigger': trigger,
        });
        lastEmitted = current;
        final StreamController<T>? sink = controller;
        if (sink != null && !sink.isClosed) {
          sink.add(current);
        }
      }
    }

    controller = StreamController<T>(
      onListen: () {
        unawaited(reevaluate('initial'));
        hardwareSub = _connectivity.onConnectivityChanged.listen(
          (_) => unawaited(reevaluate('hardware')),
        );
        watchdog = Timer.periodic(
          _recoveryProbeInterval,
          (_) => unawaited(reevaluate('watchdog')),
        );
      },
      onCancel: () async {
        await hardwareSub?.cancel();
        watchdog?.cancel();
        await controller?.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<NetworkStatus> currentStatus() async {
    final List<ConnectivityResult> results =
        await _connectivity.checkConnectivity();
    final bool hardwareOffline = results.isEmpty ||
        results.every(
          (ConnectivityResult item) => item == ConnectivityResult.none,
        );
    if (hardwareOffline) {
      _logger?.debug('Connectivity check: Hardware offline');
      return NetworkStatus.offline;
    }

    final reachability = _reachabilityService;
    if (reachability != null) {
      final NetworkException? err = await reachability.check();
      if (err != null) {
        _logger?.warning(
          'Connectivity check: Connected to network but backend probe failed',
          <String, Object?>{
            'error': err.message,
            'technicalMessage': err.technicalMessage,
          },
        );
        return NetworkStatus.offline;
      }
    }

    _logger?.debug('Connectivity check: Device and backend are ONLINE');
    return NetworkStatus.online;
  }

  @override
  Future<ConnectionQuality> currentQuality() async {
    final NetworkStatus status = await currentStatus();
    if (status == NetworkStatus.offline) {
      return ConnectionQuality.offline;
    }

    final List<ConnectivityResult> results =
        await _connectivity.checkConnectivity();
    if (results.contains(ConnectivityResult.mobile)) {
      return ConnectionQuality.meteredConnection;
    }
    if (results.contains(ConnectivityResult.bluetooth) ||
        results.contains(ConnectivityResult.other)) {
      return ConnectionQuality.weakNetwork;
    }
    return ConnectionQuality.online;
  }

  static NetworkStatus mapToStatus(List<ConnectivityResult> results) {
    final bool isOffline = results.isEmpty ||
        results.every((ConnectivityResult item) => item == ConnectivityResult.none);
    return isOffline ? NetworkStatus.offline : NetworkStatus.online;
  }

  static ConnectionQuality mapToQuality(List<ConnectivityResult> results) {
    if (results.isEmpty ||
        results.every((ConnectivityResult item) => item == ConnectivityResult.none)) {
      return ConnectionQuality.offline;
    }
    if (results.contains(ConnectivityResult.mobile)) {
      return ConnectionQuality.meteredConnection;
    }
    if (results.contains(ConnectivityResult.bluetooth) ||
        results.contains(ConnectivityResult.other)) {
      return ConnectionQuality.weakNetwork;
    }
    return ConnectionQuality.online;
  }
}
