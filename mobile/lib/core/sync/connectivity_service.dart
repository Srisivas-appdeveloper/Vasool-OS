import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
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
  EnhancedSyncConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<NetworkStatus> get changes =>
      _connectivity.onConnectivityChanged.map(mapToStatus).distinct();

  @override
  Stream<ConnectionQuality> get qualityChanges =>
      _connectivity.onConnectivityChanged.map(mapToQuality).distinct();

  @override
  Future<NetworkStatus> currentStatus() async =>
      mapToStatus(await _connectivity.checkConnectivity());

  @override
  Future<ConnectionQuality> currentQuality() async =>
      mapToQuality(await _connectivity.checkConnectivity());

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
