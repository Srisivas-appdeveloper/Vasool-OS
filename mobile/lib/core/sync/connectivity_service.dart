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
  })  : _connectivity = connectivity ?? Connectivity(),
        _reachabilityService = reachabilityService,
        _logger = logger;

  final Connectivity _connectivity;
  final BackendReachabilityService? _reachabilityService;
  final AppLogger? _logger;

  @override
  Stream<NetworkStatus> get changes async* {
    yield await currentStatus();
    await for (final _ in _connectivity.onConnectivityChanged) {
      yield await currentStatus();
    }
  }

  @override
  Stream<ConnectionQuality> get qualityChanges async* {
    yield await currentQuality();
    await for (final _ in _connectivity.onConnectivityChanged) {
      yield await currentQuality();
    }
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
