import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/collection/presentation/providers/collection_providers.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';
import 'package:vasool_os/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:vasool_os/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:vasool_os/features/reports/presentation/providers/report_providers.dart';

final Provider<DashboardRepository> dashboardRepositoryProvider =
    Provider<DashboardRepository>((Ref ref) {
  return DashboardRepositoryImpl(
    customerRepository: ref.watch(customerRepositoryProvider),
    collectionRepository: ref.watch(collectionRepositoryProvider),
    reportRepository: ref.watch(reportRepositoryProvider),
    dashboardApiService: ref.watch(dashboardApiServiceProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
    appConfig: ref.watch(appConfigProvider),
  );
});
