import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_os/core/config/locale_controller.dart';
import 'package:vasool_os/core/providers/app_providers.dart';
import 'package:vasool_os/core/services/app_logger.dart';
import 'package:vasool_os/core/sync/sync_providers.dart';
import 'package:vasool_os/core/theme/theme_mode_controller.dart';
import 'package:vasool_os/features/authentication/presentation/controllers/authentication_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_calendar_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_details_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/collection_list_controller.dart';
import 'package:vasool_os/features/collection/presentation/controllers/today_collection_workflow_controller.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_details_controller.dart';
import 'package:vasool_os/features/customer/presentation/controllers/customer_list_controller.dart';
import 'package:vasool_os/features/customer/presentation/pages/archived_customers_page.dart';
import 'package:vasool_os/features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'package:vasool_os/features/notifications/presentation/providers/notification_providers.dart';
import 'package:vasool_os/features/reports/presentation/controllers/collection_report_controller.dart';
import 'package:vasool_os/features/reports/presentation/controllers/customer_ledger_providers.dart';
import 'package:vasool_os/features/reports/presentation/controllers/outstanding_report_controller.dart';
import 'package:vasool_os/features/reports/presentation/controllers/report_chart_providers.dart';
import 'package:vasool_os/features/settings/presentation/controllers/business_profile_controller.dart';
import 'package:vasool_os/features/settings/presentation/controllers/notification_settings_controller.dart';
import 'package:vasool_os/features/settings/presentation/controllers/profile_controller.dart';
import 'package:vasool_os/features/settings/presentation/controllers/security_settings_controller.dart';
import 'package:vasool_os/features/users/presentation/controllers/business_user_list_controller.dart';

final Provider<AppInvalidator> appInvalidatorProvider = Provider<AppInvalidator>(
  (Ref ref) => AppInvalidator(ref, logger: ref.watch(appLoggerProvider)),
);

/// Centralized reactive invalidation manager across Vasool OS.
///
/// Ensures that whenever any entity is mutated (create, update, delete, sync, restore),
/// all dependent lists, details, dashboards, counters, charts, reports, and sync indicators
/// refresh automatically without requiring manual page reloads or tab switches.
final class AppInvalidator {
  const AppInvalidator(this._ref, {AppLogger? logger}) : _logger = logger;

  final AppLogger? _logger;

  final Ref _ref;

  void _logInvalidation(String group, {String? entityId}) {
    _logger?.debug('Riverpod providers invalidated', <String, Object?>{
      'group': group,
      if (entityId != null) 'entityId': entityId,
    });
  }

  /// Call whenever customers, loans, or customer statuses are added, edited, deleted, or restored.
  void invalidateCustomers({String? customerId}) {
    _ref.invalidate(customerListControllerProvider);
    _ref.invalidate(archivedCustomersProvider);
    if (customerId != null) {
      _ref.invalidate(customerDetailsProvider(customerId));
      _ref.invalidate(customerLedgerProvider(customerId));
    }
    _ref.invalidate(dashboardControllerProvider);
    _ref.invalidate(todayCollectionWorkflowControllerProvider);
    _ref.invalidate(outstandingReportControllerProvider);
    _ref.invalidate(outstandingBreakdownProvider);
    _ref.invalidate(customerGrowthProvider);
    _ref.invalidate(reportSummaryProvider);
    _ref.invalidate(collectionReportControllerProvider);
    _ref.invalidate(cashSummaryProvider);
    _ref.invalidate(paymentStatusBreakdownProvider);
    _logInvalidation('customers', entityId: customerId);
  }

  /// Call whenever payments, cancellations, skips, missed statuses, or retries are recorded.
  void invalidateCollections({String? collectionId, String? customerId}) {
    _ref.invalidate(collectionListControllerProvider);
    _ref.invalidate(todayCollectionWorkflowControllerProvider);
    _ref.invalidate(collectionCalendarDateProvider);
    if (collectionId != null) {
      _ref.invalidate(collectionDetailsProvider(collectionId));
    }
    if (customerId != null) {
      _ref.invalidate(customerDetailsProvider(customerId));
      _ref.invalidate(customerLedgerProvider(customerId));
    }
    _ref.invalidate(customerListControllerProvider);
    _ref.invalidate(dashboardControllerProvider);
    _ref.invalidate(collectionReportControllerProvider);
    _ref.invalidate(outstandingReportControllerProvider);
    _ref.invalidate(collectionTrendProvider);
    _ref.invalidate(cashSummaryProvider);
    _ref.invalidate(collectorPerformanceProvider);
    _ref.invalidate(paymentStatusBreakdownProvider);
    _ref.invalidate(outstandingBreakdownProvider);
    _ref.invalidate(pendingSyncCountProvider);
    _ref.invalidate(failedSyncCountProvider);
    _ref.invalidate(syncStatusProvider);
    _logInvalidation(
      'collections',
      entityId: collectionId ?? customerId,
    );
  }

  /// Call whenever user accounts, roles, or collector permissions change.
  void invalidateUsers({String? userId}) {
    _ref.invalidate(businessUserListControllerProvider);
    _ref.invalidate(collectorPerformanceProvider);
    _logInvalidation('users', entityId: userId);
  }

  /// Call whenever business profile or user profile updates.
  ///
  /// Deliberately does NOT invalidate [authenticationControllerProvider]:
  /// that provider owns session restoration, token-refresh scheduling, and
  /// — transitively, via `customerBusinessIdProvider` — every business-id
  /// -scoped local data source (customers, collections, ...). Forcing it to
  /// rebuild here re-runs `RestoreAuthentication` as a side effect of an
  /// unrelated profile/user refresh, which can momentarily drop `.value`
  /// while the session reloads and cascade into every downstream provider
  /// that watches it. None of that is needed just to reflect a profile
  /// edit; the profile/dashboard controllers below cover it.
  void invalidateBusinessProfile() {
    _ref.invalidate(businessProfileControllerProvider);
    _ref.invalidate(profileControllerProvider);
    _ref.invalidate(dashboardControllerProvider);
    _logInvalidation('business_profile');
  }

  /// Call whenever notification preferences or notifications change.
  void invalidateNotifications() {
    _ref.invalidate(unreadNotificationCountProvider);
    _logInvalidation('notifications');
  }

  /// Call whenever sync engine completes sync operations or queue changes.
  void invalidateSyncQueue() {
    _ref.invalidate(pendingSyncCountProvider);
    _ref.invalidate(failedSyncCountProvider);
    _ref.invalidate(syncStatusProvider);
    _logInvalidation('sync_queue');
  }

  /// Call whenever settings, theme, or language change.
  void invalidateSettings() {
    _ref.invalidate(themeModeProvider);
    _ref.invalidate(localeProvider);
    _ref.invalidate(notificationSettingsControllerProvider);
    _ref.invalidate(securitySettingsControllerProvider);
    _logInvalidation('settings');
  }

  /// Invalidate everything across the app (used after full sync, restore, or bulk operations).
  void invalidateAll() {
    invalidateCustomers();
    invalidateCollections();
    invalidateUsers();
    invalidateBusinessProfile();
    invalidateNotifications();
    invalidateSyncQueue();
    invalidateSettings();
  }
}
