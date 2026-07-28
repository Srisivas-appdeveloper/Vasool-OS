import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/dashboard/presentation/pages/failed_sync_items_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets('FailedSyncItemsPage renders empty state when no failed jobs exist',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          failedSyncJobsProvider.overrideWith((ref) async => <SyncJob>[]),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: FailedSyncItemsPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No Failed Sync Items'), findsOneWidget);
    expect(
      find.text('All local data is synced successfully with the server.'),
      findsOneWidget,
    );
  });

  testWidgets('FailedSyncItemsPage renders failed job cards when failed jobs exist',
      (WidgetTester tester) async {
    final job = SyncJob(
      jobId: 'job-001',
      entityType: 'customer',
      entityId: 'cus-123',
      operation: SyncOperation.create,
      payload: const {},
      priority: SyncPriority.medium,
      createdAt: DateTime.utc(2026, 7, 28, 10, 0),
      retryCount: 3,
      errorMessage: 'Network timeout',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          failedSyncJobsProvider.overrideWith((ref) async => <SyncJob>[job]),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: FailedSyncItemsPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('CUSTOMER'), findsOneWidget);
    expect(find.text('CREATE'), findsOneWidget);
    expect(find.text('Retries: 3'), findsOneWidget);
    expect(find.text('CUSTOMER - cus-123'), findsOneWidget);
    expect(find.text('Network timeout'), findsOneWidget);
  });
}
