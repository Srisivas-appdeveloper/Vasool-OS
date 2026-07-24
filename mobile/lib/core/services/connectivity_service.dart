import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkStatus { offline, online }

abstract interface class ConnectivityService {
  Stream<NetworkStatus> get changes;

  Future<NetworkStatus> currentStatus();
}

final class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Stream<NetworkStatus> get changes =>
      _connectivity.onConnectivityChanged.map(_mapResults).distinct();

  @override
  Future<NetworkStatus> currentStatus() async =>
      _mapResults(await _connectivity.checkConnectivity());

  NetworkStatus _mapResults(List<ConnectivityResult> results) {
    final bool isOffline =
        results.isEmpty ||
        results.every(
          (ConnectivityResult item) => item == ConnectivityResult.none,
        );
    return isOffline ? NetworkStatus.offline : NetworkStatus.online;
  }
}
