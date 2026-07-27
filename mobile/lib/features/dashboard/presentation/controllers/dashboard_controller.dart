import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';
import 'package:vasool_os/features/dashboard/presentation/providers/dashboard_providers.dart';

final dashboardControllerProvider =
    AsyncNotifierProvider<DashboardController, DashboardData>(
  DashboardController.new,
);

class DashboardController extends AsyncNotifier<DashboardData> {
  StreamSubscription<void>? _connectivitySub;

  @override
  Future<DashboardData> build() async {
    final connectivity = ref.read(connectivityServiceProvider);
    _connectivitySub?.cancel();
    // Listen to connectivity changes: auto-refresh when coming online
    _connectivitySub = connectivity.changes.listen((status) {
      if (status.name == 'online') {
        Future.microtask(() => refreshDashboard(silent: true));
      }
    });

    ref.onDispose(() {
      _connectivitySub?.cancel();
    });

    final repository = ref.watch(dashboardRepositoryProvider);
    return repository.getDashboardData();
  }

  Future<void> refreshDashboard({bool silent = false}) async {
    if (!silent) {
      state = const AsyncValue.loading();
    }
    try {
      final repository = ref.read(dashboardRepositoryProvider);
      final newData = await repository.getDashboardData(forceRefresh: true);
      state = AsyncValue.data(newData);
    } catch (e, st) {
      if (!silent) {
        state = AsyncValue.error(e, st);
      }
    }
  }
}
