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
  String get authenticationFoundationMessage => 'Sign in to continue.';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to manage collections securely.';

  @override
  String get phoneOrEmail => 'Phone or email';

  @override
  String get phoneOrEmailHint => 'Enter your registered phone or email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidCredentials =>
      'The phone, email, or password is incorrect.';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get authenticationNetworkError =>
      'Unable to connect. Check your internet connection and try again.';

  @override
  String get authenticationServerError =>
      'The service is temporarily unavailable. Please try again.';

  @override
  String get authenticationUnknownError =>
      'We could not sign you in. Please try again.';

  @override
  String get checkingSession => 'Checking your secure session…';

  @override
  String get sessionRestoreError =>
      'Your session could not be restored safely.';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmation =>
      'Are you sure you want to log out on this device?';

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
