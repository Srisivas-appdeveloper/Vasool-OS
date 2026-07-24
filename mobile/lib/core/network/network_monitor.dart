import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';

final StreamProvider<NetworkStatus> networkMonitorProvider =
    StreamProvider<NetworkStatus>((Ref ref) async* {
      final ConnectivityService service = ref.watch(
        connectivityServiceProvider,
      );
      yield await service.currentStatus();
      yield* service.changes;
    });
