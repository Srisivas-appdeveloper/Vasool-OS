import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/features/collection/data/datasources/route_order_local_data_source.dart';
import 'package:vasool_os/features/collection/data/repositories/route_order_repository_impl.dart';
import 'package:vasool_os/features/collection/domain/repositories/route_order_repository.dart';
import 'package:vasool_os/features/collection/domain/usecases/rank_customers_for_route.dart';
import 'package:vasool_os/features/customer/presentation/providers/customer_providers.dart';

final Provider<RouteOrderLocalDataSource> routeOrderLocalDataSourceProvider =
    Provider<RouteOrderLocalDataSource>(
      (Ref ref) =>
          HiveRouteOrderLocalDataSource(ref.watch(localDatabaseProvider).routeOrder),
    );

final Provider<RouteOrderRepository> routeOrderRepositoryProvider =
    Provider<RouteOrderRepository>(
      (Ref ref) => RouteOrderRepositoryImpl(
        ref.watch(routeOrderLocalDataSourceProvider),
        businessId: ref.watch(customerBusinessIdProvider),
      ),
    );

final Provider<RankCustomersForRoute> rankCustomersForRouteProvider =
    Provider<RankCustomersForRoute>((Ref ref) => const RankCustomersForRoute());
