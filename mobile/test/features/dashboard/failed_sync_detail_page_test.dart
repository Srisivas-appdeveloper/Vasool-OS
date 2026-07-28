import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_os/core/sync/sync_queue.dart';
import 'package:vasool_os/core/sync/sync_status.dart';
import 'package:vasool_os/features/dashboard/presentation/pages/failed_sync_detail_page.dart';
import 'package:vasool_os/l10n/app_localizations.dart';

void main() {
  testWidgets('FailedSyncDetailPage displays complete diagnostic details',
      (WidgetTester tester) async {
    final job = SyncJob(
      jobId: 'job-999',
      entityType: 'customer',
      entityId: 'cus-888',
      operation: SyncOperation.delete,
      payload: const {'fullName': 'Ravi Kumar', 'mobileNumber': '9876543210'},
      priority: SyncPriority.medium,
      createdAt: DateTime.utc(2026, 7, 28, 11, 45),
      lastAttempt: DateTime.utc(2026, 7, 28, 11, 46),
      retryCount: 3,
      errorMessage: 'Customer cannot be deleted because collections exist.',
      requestUrl: '/api/v1/customers/cus-888',
      responseCode: 400,
      responseBody:
          '{"success": false, "error_code": "CUSTOMER_HAS_COLLECTIONS", "message": "Customer cannot be deleted because collections exist."}',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          failedJobDetailProvider('job-999').overrideWith((ref) async => job),
        ],
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          home: FailedSyncDetailPage(jobId: 'job-999'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Failed Sync Details'), findsOneWidget);
    expect(find.text('CUSTOMER'), findsOneWidget);
    expect(find.text('DELETE'), findsOneWidget);
    expect(find.text('Entity ID'), findsOneWidget);
    expect(find.text('cus-888'), findsOneWidget);
    expect(find.text('Customer cannot be deleted because collections exist.'),
        findsWidgets);
    expect(find.text('/api/v1/customers/cus-888'), findsOneWidget);
    expect(find.text('400'), findsOneWidget);
    expect(find.text('Delete Queue Item'), findsOneWidget);
  });
}
