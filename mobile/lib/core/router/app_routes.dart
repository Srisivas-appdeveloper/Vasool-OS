abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String authentication = '/authentication';
  static const String dashboard = '/dashboard';
  static const String customers = '/customers';
  static const String customerAdd = '/customers/new';
  static const String customerSearch = '/customers/search';
  static const String collections = '/collections';
  static const String reports = '/reports';
  static const String settings = '/settings';

  static String customerDetails(String customerId) => '/customers/$customerId';

  static String customerEdit(String customerId) =>
      '/customers/$customerId/edit';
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
  static const String reports = 'reports';
  static const String settings = 'settings';
}
