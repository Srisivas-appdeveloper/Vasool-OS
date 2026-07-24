// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Vasool OS';

  @override
  String get authenticationRequired => 'Authentication required';

  @override
  String get authenticationFoundationMessage =>
      'Secure authentication UI will be added as a feature without changing this foundation.';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get customers => 'Customers';

  @override
  String get collections => 'Collections';

  @override
  String get reports => 'Reports';

  @override
  String get settings => 'Settings';

  @override
  String get foundationReady => 'Foundation ready';

  @override
  String get featureBoundaryMessage =>
      'This module is ready for its feature implementation.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get search => 'Search';

  @override
  String get noData => 'No data yet';

  @override
  String get unexpectedError => 'Something went wrong';
}
