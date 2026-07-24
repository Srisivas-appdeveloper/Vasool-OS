import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vasool_os/app.dart';
import 'package:vasool_os/bootstrap.dart';
import 'package:vasool_os/core/providers/app_providers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('foundation starts at the authentication boundary', (
    WidgetTester tester,
  ) async {
    final AppDependencies dependencies = await AppBootstrap.initialize();
    addTearDown(dependencies.localDatabase.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appConfigProvider.overrideWithValue(dependencies.config),
          appLoggerProvider.overrideWithValue(dependencies.logger),
          apiClientProvider.overrideWithValue(dependencies.apiClient),
          tokenRefreshHandlerProvider.overrideWithValue(
            dependencies.tokenRefreshHandler,
          ),
          sessionInvalidationHandlerProvider.overrideWithValue(
            dependencies.sessionInvalidationHandler,
          ),
          appPreferencesProvider.overrideWithValue(dependencies.preferences),
          localDatabaseProvider.overrideWithValue(dependencies.localDatabase),
          pendingChangesQueueProvider.overrideWithValue(
            dependencies.pendingChangesQueue,
          ),
          secureStorageProvider.overrideWithValue(dependencies.secureStorage),
          sessionManagerProvider.overrideWithValue(dependencies.sessionManager),
        ],
        child: const VasoolApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
