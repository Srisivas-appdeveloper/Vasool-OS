abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String businessRegistration = '/business-registration';
  static const String businessRegistrationSuccess =
      '/business-registration/success';
  static const String authentication = '/authentication';
  static const String appLock = '/app-lock';
  static const String dashboard = '/dashboard';
  static const String failedSync = '/dashboard/failed-sync';
  static const String failedSyncDetail = '/dashboard/failed-sync/details';
  static const String notificationsCenter = '/notifications';
  static const String customers = '/customers';
  static const String customerAdd = '/customers/new';
  static const String customerSearch = '/customers/search';
  static const String archivedCustomers = '/customers/archived';
  static const String collections = '/collections';
  static const String pendingCollections = '/collections/pending';
  static const String collectionHistory = '/collections/history';
  static const String collectionCalendar = '/collections/calendar';
  static const String collectionOfflineQueue = '/collections/offline';
  static const String reports = '/reports';
  static const String reportsDaily = '/reports/daily';
  static const String reportsWeekly = '/reports/weekly';
  static const String reportsMonthly = '/reports/monthly';
  static const String reportsMissed = '/reports/missed';
  static const String reportsPaymentHistory = '/reports/payment-history';
  static const String reportsOutstanding = '/reports/outstanding';
  static const String reportsCashSummary = '/reports/cash-summary';
  static const String reportsCollectorPerformance =
      '/reports/collector-performance';
  static const String reportsCustomerLedger = '/reports/customer-ledger';
  static const String settings = '/settings';
  static const String settingsProfile = '/settings/profile';
  static const String settingsProfileEdit = '/settings/profile/edit';
  static const String settingsBusiness = '/settings/business';
  static const String settingsBusinessEdit = '/settings/business/edit';
  static const String settingsPreferences = '/settings/preferences';
  static const String settingsTheme = '/settings/theme';
  static const String settingsLanguage = '/settings/language';
  static const String settingsNotifications = '/settings/notifications';
  static const String settingsSecurity = '/settings/security';
  static const String settingsUsers = '/settings/users';
  static const String settingsUserAdd = '/settings/users/new';
  static const String settingsBackup = '/settings/backup';
  static const String settingsAbout = '/settings/about';
  static const String settingsPrivacy = '/settings/privacy';
  static const String settingsTerms = '/settings/terms';
  static const String settingsLicenses = '/settings/licenses';
  static const String settingsHelp = '/settings/help';

  static String customerDetails(String customerId) => '/customers/$customerId';

  static String customerEdit(String customerId) =>
      '/customers/$customerId/edit';

  static String collectionDetails(String collectionId) =>
      '/collections/$collectionId';

  static String collectionPayment(String collectionId) =>
      '/collections/$collectionId/payment';

  static String reportsCustomerLedgerFor(String customerId) =>
      '/reports/customer-ledger/$customerId';

  static String settingsUserEdit(String userId) => '/settings/users/$userId/edit';
}

abstract final class AppRouteNames {
  static const String splash = 'splash';
  static const String onboarding = 'onboarding';
  static const String welcome = 'welcome';
  static const String businessRegistration = 'business-registration';
  static const String businessRegistrationSuccess =
      'business-registration-success';
  static const String authentication = 'authentication';
  static const String appLock = 'app-lock';
  static const String dashboard = 'dashboard';
  static const String failedSync = 'failed-sync';
  static const String failedSyncDetail = 'failed-sync-detail';
  static const String notificationsCenter = 'notifications-center';
  static const String customers = 'customers';
  static const String customerAdd = 'customer-add';
  static const String customerDetails = 'customer-details';
  static const String customerEdit = 'customer-edit';
  static const String customerSearch = 'customer-search';
  static const String archivedCustomers = 'archived-customers';
  static const String collections = 'collections';
  static const String pendingCollections = 'pending-collections';
  static const String collectionHistory = 'collection-history';
  static const String collectionCalendar = 'collection-calendar';
  static const String collectionOfflineQueue = 'collection-offline-queue';
  static const String collectionDetails = 'collection-details';
  static const String collectionPayment = 'collection-payment';
  static const String reports = 'reports';
  static const String reportsDaily = 'reports-daily';
  static const String reportsWeekly = 'reports-weekly';
  static const String reportsMonthly = 'reports-monthly';
  static const String reportsMissed = 'reports-missed';
  static const String reportsPaymentHistory = 'reports-payment-history';
  static const String reportsOutstanding = 'reports-outstanding';
  static const String reportsCashSummary = 'reports-cash-summary';
  static const String reportsCollectorPerformance =
      'reports-collector-performance';
  static const String reportsCustomerLedger = 'reports-customer-ledger';
  static const String reportsCustomerLedgerDetails =
      'reports-customer-ledger-details';
  static const String settings = 'settings';
  static const String settingsProfile = 'settings-profile';
  static const String settingsProfileEdit = 'settings-profile-edit';
  static const String settingsBusiness = 'settings-business';
  static const String settingsBusinessEdit = 'settings-business-edit';
  static const String settingsPreferences = 'settings-preferences';
  static const String settingsTheme = 'settings-theme';
  static const String settingsLanguage = 'settings-language';
  static const String settingsNotifications = 'settings-notifications';
  static const String settingsSecurity = 'settings-security';
  static const String settingsUsers = 'settings-users';
  static const String settingsUserAdd = 'settings-user-add';
  static const String settingsUserEdit = 'settings-user-edit';
  static const String settingsBackup = 'settings-backup';
  static const String settingsAbout = 'settings-about';
  static const String settingsPrivacy = 'settings-privacy';
  static const String settingsTerms = 'settings-terms';
  static const String settingsLicenses = 'settings-licenses';
  static const String settingsHelp = 'settings-help';
}
