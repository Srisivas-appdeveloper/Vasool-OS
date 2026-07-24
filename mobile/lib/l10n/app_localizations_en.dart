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

  @override
  String get addCustomer => 'Add customer';

  @override
  String get editCustomer => 'Edit customer';

  @override
  String get customerDetails => 'Customer details';

  @override
  String get searchCustomers => 'Search customers';

  @override
  String get filterCustomers => 'Filter customers';

  @override
  String get customerSearchHint => 'Search name, code, phone, or city';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get noCustomersMessage =>
      'Add your first customer to start managing their account.';

  @override
  String get noMatchingCustomers => 'No matching customers';

  @override
  String get noMatchingCustomersMessage =>
      'Try another name, code, phone number, city, or filter.';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get loadMore => 'Load more';

  @override
  String get loadingCustomers => 'Loading customers';

  @override
  String get customersLoadError =>
      'Customers could not be loaded from this device.';

  @override
  String get searchUnavailable => 'Search unavailable';

  @override
  String get localSearchError =>
      'Local customer search could not be completed.';

  @override
  String get findCustomer => 'Find a customer';

  @override
  String get findCustomerMessage =>
      'Search by name, customer code, phone number, or city.';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get status => 'Status';

  @override
  String get collectionType => 'Collection type';

  @override
  String get clear => 'Clear';

  @override
  String get apply => 'Apply';

  @override
  String get outstanding => 'Outstanding';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get balance => 'Balance';

  @override
  String get loanAmount => 'Loan amount';

  @override
  String get interest => 'Interest';

  @override
  String get collection => 'Collection';

  @override
  String get period => 'Period';

  @override
  String get customerUnavailable => 'Customer unavailable';

  @override
  String get customerLoadError =>
      'This customer could not be loaded from this device.';

  @override
  String get customerNotFound => 'Customer not found';

  @override
  String get customerRemovedMessage => 'This customer may have been removed.';

  @override
  String get deleteCustomer => 'Delete customer';

  @override
  String get deleteCustomerQuestion => 'Delete customer?';

  @override
  String get delete => 'Delete';

  @override
  String get customerDeleted => 'Customer deleted';

  @override
  String get accountSummary => 'Account summary';

  @override
  String get loanInformation => 'Loan information';

  @override
  String get contactAndAddress => 'Contact and address';

  @override
  String get notes => 'Notes';

  @override
  String get noNotes => 'No notes added.';

  @override
  String get paymentHistory => 'Payment history';

  @override
  String get noPaymentHistory => 'No payment history yet';

  @override
  String get paymentHistoryPlaceholder =>
      'Payment history will appear when Collections is implemented.';

  @override
  String get personalInformation => 'Personal information';

  @override
  String get fullName => 'Full name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get alternateNumber => 'Alternate number';

  @override
  String get email => 'Email';

  @override
  String get address => 'Address';

  @override
  String get streetAddress => 'Street address';

  @override
  String get city => 'City';

  @override
  String get state => 'State';

  @override
  String get pinCode => 'PIN code';

  @override
  String get identityOptional => 'Identity (optional)';

  @override
  String get aadhaarNumber => 'Aadhaar number';

  @override
  String get panNumber => 'PAN number';

  @override
  String get interestType => 'Interest type';

  @override
  String get interestRate => 'Interest rate (%)';

  @override
  String get collectionAmount => 'Collection amount';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get selectDate => 'Select date';

  @override
  String get saveCustomer => 'Save customer';

  @override
  String get customerSaved => 'Customer saved on this device';

  @override
  String get checkFields => 'Check the highlighted fields and dates.';

  @override
  String get addPhotoComingSoon => 'Add photo (coming soon)';

  @override
  String get imagePickerFuture =>
      'Image selection will be connected in a future sprint.';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get custom => 'Custom';

  @override
  String get flat => 'Flat';

  @override
  String get reducingBalance => 'Reducing balance';

  @override
  String get none => 'None';
}
