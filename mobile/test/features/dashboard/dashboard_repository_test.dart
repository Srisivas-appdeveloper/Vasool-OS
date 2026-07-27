import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/config/app_config.dart';
import 'package:vasool_os/core/services/api/dashboard_api_service.dart';
import 'package:vasool_os/core/services/connectivity_service.dart';
import 'package:vasool_os/features/collection/domain/entities/collection.dart';
import 'package:vasool_os/features/customer/domain/entities/customer.dart';
import 'package:vasool_os/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:vasool_os/features/dashboard/domain/entities/dashboard_data.dart';

import '../reports/report_test_fakes.dart';

final class _FakeDashboardApiService implements DashboardApiService {
  _FakeDashboardApiService({this.recentActivity = const <Map<String, Object?>>[]});

  List<Map<String, Object?>> recentActivity;
  int getRecentActivityCalls = 0;

  @override
  Future<List<Map<String, Object?>>> getRecentActivity() async {
    getRecentActivityCalls += 1;
    return recentActivity;
  }

  @override
  Future<Map<String, Object?>> getSummary() async => const <String, Object?>{};
}

void main() {
  final DateTime now = DateTime.utc(2026, 7, 24, 12);

  late FakeCustomerRepository customers;
  late FakeCollectionRepository collections;

  final AppConfig configuredBackend = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: Uri.parse('https://api.vasool.example.com'),
    enableCertificatePinning: false,
    enableBackendSync: true,
  );
  final AppConfig placeholderBackend = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: Uri.parse('https://api.invalid'),
    enableCertificatePinning: false,
  );
  final AppConfig syncDisabled = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: Uri.parse('https://api.vasool.example.com'),
    enableCertificatePinning: false,
  );

  setUp(() {
    customers = FakeCustomerRepository(<Customer>[
      buildCustomer(id: 'c1'),
    ]);
    collections = FakeCollectionRepository(<Collection>[
      buildCollection(
        id: 'k1',
        customerId: 'c1',
        paidMinor: 5000,
        status: PaymentStatus.paid,
      ),
    ]);
  });

  DashboardRepositoryImpl buildWith({
    required AppConfig appConfig,
    required NetworkStatus network,
    required _FakeDashboardApiService api,
  }) => DashboardRepositoryImpl(
    customerRepository: customers,
    collectionRepository: collections,
    reportRepository: StubReportRepository(),
    dashboardApiService: api,
    connectivityService: FakeConnectivityService(network),
    appConfig: appConfig,
  );

  group('getDashboardData recent-activity online gating', () {
    test(
      'never calls the API when the backend is unconfigured, even if the device is online',
      () async {
        final _FakeDashboardApiService api = _FakeDashboardApiService();
        final DashboardRepositoryImpl repo = buildWith(
          appConfig: placeholderBackend,
          network: NetworkStatus.online,
          api: api,
        );

        final DashboardData data = await repo.getDashboardData();

        expect(api.getRecentActivityCalls, 0);
        // Falls back to local generation from today's paid collections.
        expect(data.recentActivities, isNotEmpty);
      },
    );

    test(
      'never calls the API when enableBackendSync is off, even if a real URL '
      'is configured and the device is online',
      () async {
        final _FakeDashboardApiService api = _FakeDashboardApiService();
        final DashboardRepositoryImpl repo = buildWith(
          appConfig: syncDisabled,
          network: NetworkStatus.online,
          api: api,
        );

        await repo.getDashboardData();

        expect(api.getRecentActivityCalls, 0);
      },
    );

    test(
      'never calls the API when the device is offline, even if a backend is configured',
      () async {
        final _FakeDashboardApiService api = _FakeDashboardApiService();
        final DashboardRepositoryImpl repo = buildWith(
          appConfig: configuredBackend,
          network: NetworkStatus.offline,
          api: api,
        );

        await repo.getDashboardData();

        expect(api.getRecentActivityCalls, 0);
      },
    );

    test('calls the API and uses its data when online and configured', () async {
      final _FakeDashboardApiService api = _FakeDashboardApiService(
        recentActivity: <Map<String, Object?>>[
          <String, Object?>{
            'id': 'a1',
            'title': 'Remote Activity',
            'description': 'from API',
            'timestamp': now.toIso8601String(),
            'type': 'collectionRecorded',
          },
        ],
      );
      final DashboardRepositoryImpl repo = buildWith(
        appConfig: configuredBackend,
        network: NetworkStatus.online,
        api: api,
      );

      final DashboardData data = await repo.getDashboardData();

      expect(api.getRecentActivityCalls, 1);
      expect(data.recentActivities.single.title, 'Remote Activity');
    });
  });
}
