abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String authentication = '/authentication';
  static const String dashboard = '/dashboard';
  static const String customers = '/customers';
  static const String customerAdd = '/customers/new';
  static const String customerSearch = '/customers/search';
  static const String collections = '/collections';
  static const String pendingCollections = '/collections/pending';
  static const String collectionHistory = '/collections/history';
  static const String collectionCalendar = '/collections/calendar';
  static const String collectionOfflineQueue = '/collections/offline';
  static const String reports = '/reports';
  static const String settings = '/settings';

  static String customerDetails(String customerId) => '/customers/$customerId';

  static String customerEdit(String customerId) =>
      '/customers/$customerId/edit';

  static String collectionDetails(String collectionId) =>
      '/collections/$collectionId';

  static String collectionPayment(String collectionId) =>
      '/collections/$collectionId/payment';
}

abstract final class AppRouteNames {
  static const String splash = 'splash';
  static const String authentication = 'authentication';
  static const String dashboard = 'dashboard';
  static const String customers = 'customers';
  static const String customerAdd = 'customer-add';
  static const String customerDetails = 'customer-details';
  static const String customerEdit = 'customer-edit';
  static const String customerSearch = 'customer-search';
  static const String collections = 'collections';
  static const String pendingCollections = 'pending-collections';
  static const String collectionHistory = 'collection-history';
  static const String collectionCalendar = 'collection-calendar';
  static const String collectionOfflineQueue = 'collection-offline-queue';
  static const String collectionDetails = 'collection-details';
  static const String collectionPayment = 'collection-payment';
  static const String reports = 'reports';
  static const String settings = 'settings';
}
