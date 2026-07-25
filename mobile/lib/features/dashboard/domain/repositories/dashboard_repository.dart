import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> getDashboardData({bool forceRefresh = false});
}
