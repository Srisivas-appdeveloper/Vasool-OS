import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Vasool OS'**
  String get appName;

  /// No description provided for @authenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication required'**
  String get authenticationRequired;

  /// No description provided for @authenticationFoundationMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue.'**
  String get authenticationFoundationMessage;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Vasool OS'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage customers, collections, and your team from anywhere — securely backed up to the cloud.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get welcomeLogin;

  /// No description provided for @welcomeRegisterBusiness.
  ///
  /// In en, this message translates to:
  /// **'Register Business'**
  String get welcomeRegisterBusiness;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage collections securely.'**
  String get loginSubtitle;

  /// No description provided for @phoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone or email'**
  String get phoneOrEmail;

  /// No description provided for @phoneOrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered phone or email'**
  String get phoneOrEmailHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The phone, email, or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get sessionExpired;

  /// No description provided for @authenticationNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect. Check your internet connection and try again.'**
  String get authenticationNetworkError;

  /// No description provided for @authenticationConnectionRefusedError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. It may be offline, or the app may be pointed at the wrong address.'**
  String get authenticationConnectionRefusedError;

  /// No description provided for @authenticationTimeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection and try again.'**
  String get authenticationTimeoutError;

  /// No description provided for @authenticationServerUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again shortly.'**
  String get authenticationServerUnavailableError;

  /// No description provided for @authenticationForbiddenError.
  ///
  /// In en, this message translates to:
  /// **'Access denied.'**
  String get authenticationForbiddenError;

  /// No description provided for @authenticationNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'The requested resource could not be found.'**
  String get authenticationNotFoundError;

  /// No description provided for @authenticationValidationError.
  ///
  /// In en, this message translates to:
  /// **'Please check your details and try again.'**
  String get authenticationValidationError;

  /// No description provided for @authenticationServerError.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Please try again.'**
  String get authenticationServerError;

  /// No description provided for @authenticationUnknownError.
  ///
  /// In en, this message translates to:
  /// **'We could not sign you in. Please try again.'**
  String get authenticationUnknownError;

  /// No description provided for @checkingSession.
  ///
  /// In en, this message translates to:
  /// **'Checking your secure session…'**
  String get checkingSession;

  /// No description provided for @sessionRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Your session could not be restored safely.'**
  String get sessionRestoreError;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out on this device?'**
  String get logoutConfirmation;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @foundationReady.
  ///
  /// In en, this message translates to:
  /// **'Foundation ready'**
  String get foundationReady;

  /// No description provided for @featureBoundaryMessage.
  ///
  /// In en, this message translates to:
  /// **'This module is ready for its feature implementation.'**
  String get featureBoundaryMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noData;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get unexpectedError;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add customer'**
  String get addCustomer;

  /// No description provided for @editCustomer.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get editCustomer;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetails;

  /// No description provided for @searchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get searchCustomers;

  /// No description provided for @filterCustomers.
  ///
  /// In en, this message translates to:
  /// **'Filter customers'**
  String get filterCustomers;

  /// No description provided for @customerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, code, phone, or city'**
  String get customerSearchHint;

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomersYet;

  /// No description provided for @noCustomersMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer to start managing their account.'**
  String get noCustomersMessage;

  /// No description provided for @noMatchingCustomers.
  ///
  /// In en, this message translates to:
  /// **'No matching customers'**
  String get noMatchingCustomers;

  /// No description provided for @noMatchingCustomersMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another name, code, phone number, city, or filter.'**
  String get noMatchingCustomersMessage;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @loadingCustomers.
  ///
  /// In en, this message translates to:
  /// **'Loading customers'**
  String get loadingCustomers;

  /// No description provided for @customersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Customers could not be loaded from this device.'**
  String get customersLoadError;

  /// No description provided for @searchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search unavailable'**
  String get searchUnavailable;

  /// No description provided for @localSearchError.
  ///
  /// In en, this message translates to:
  /// **'Local customer search could not be completed.'**
  String get localSearchError;

  /// No description provided for @findCustomer.
  ///
  /// In en, this message translates to:
  /// **'Find a customer'**
  String get findCustomer;

  /// No description provided for @findCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'Search by name, customer code, phone number, or city.'**
  String get findCustomerMessage;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @collectionType.
  ///
  /// In en, this message translates to:
  /// **'Collection type'**
  String get collectionType;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @loanAmount.
  ///
  /// In en, this message translates to:
  /// **'Loan amount'**
  String get loanAmount;

  /// No description provided for @interest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get interest;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @period.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get period;

  /// No description provided for @customerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Customer unavailable'**
  String get customerUnavailable;

  /// No description provided for @customerLoadError.
  ///
  /// In en, this message translates to:
  /// **'This customer could not be loaded from this device.'**
  String get customerLoadError;

  /// No description provided for @customerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Customer not found'**
  String get customerNotFound;

  /// No description provided for @customerRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'This customer may have been removed.'**
  String get customerRemovedMessage;

  /// No description provided for @deleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get deleteCustomer;

  /// No description provided for @deleteCustomerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete customer?'**
  String get deleteCustomerQuestion;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @customerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerDeleted;

  /// No description provided for @accountSummary.
  ///
  /// In en, this message translates to:
  /// **'Account summary'**
  String get accountSummary;

  /// No description provided for @loanInformation.
  ///
  /// In en, this message translates to:
  /// **'Loan information'**
  String get loanInformation;

  /// No description provided for @contactAndAddress.
  ///
  /// In en, this message translates to:
  /// **'Contact and address'**
  String get contactAndAddress;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes added.'**
  String get noNotes;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment history'**
  String get paymentHistory;

  /// No description provided for @noPaymentHistory.
  ///
  /// In en, this message translates to:
  /// **'No payment history yet'**
  String get noPaymentHistory;

  /// No description provided for @paymentHistoryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Payment history will appear when collections are recorded.'**
  String get paymentHistoryPlaceholder;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInformation;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @alternateNumber.
  ///
  /// In en, this message translates to:
  /// **'Alternate number'**
  String get alternateNumber;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @streetAddress.
  ///
  /// In en, this message translates to:
  /// **'Street address'**
  String get streetAddress;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @pinCode.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pinCode;

  /// No description provided for @identityOptional.
  ///
  /// In en, this message translates to:
  /// **'Identity (optional)'**
  String get identityOptional;

  /// No description provided for @aadhaarNumber.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar number'**
  String get aadhaarNumber;

  /// No description provided for @panNumber.
  ///
  /// In en, this message translates to:
  /// **'PAN number'**
  String get panNumber;

  /// No description provided for @interestType.
  ///
  /// In en, this message translates to:
  /// **'Interest type'**
  String get interestType;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest rate (%)'**
  String get interestRate;

  /// No description provided for @collectionAmount.
  ///
  /// In en, this message translates to:
  /// **'Collection amount'**
  String get collectionAmount;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @saveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Save customer'**
  String get saveCustomer;

  /// No description provided for @customerSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer saved on this device'**
  String get customerSaved;

  /// No description provided for @checkFields.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields and dates.'**
  String get checkFields;

  /// No description provided for @addPhotoComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Add photo (coming soon)'**
  String get addPhotoComingSoon;

  /// No description provided for @imagePickerFuture.
  ///
  /// In en, this message translates to:
  /// **'Image selection will be connected in a future sprint.'**
  String get imagePickerFuture;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @flat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get flat;

  /// No description provided for @reducingBalance.
  ///
  /// In en, this message translates to:
  /// **'Reducing balance'**
  String get reducingBalance;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @userProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfile;

  /// No description provided for @businessProfile.
  ///
  /// In en, this message translates to:
  /// **'Business Profile'**
  String get businessProfile;

  /// No description provided for @appPreferences.
  ///
  /// In en, this message translates to:
  /// **'App Preferences'**
  String get appPreferences;

  /// No description provided for @themeSettings.
  ///
  /// In en, this message translates to:
  /// **'Theme Settings'**
  String get themeSettings;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettings;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @securitySettings.
  ///
  /// In en, this message translates to:
  /// **'Security Settings'**
  String get securitySettings;

  /// No description provided for @backupAndRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupAndRestore;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsAndConditions.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get termsAndConditions;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get licenses;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpAndSupport;

  /// No description provided for @logoutConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of Vasool OS?'**
  String get logoutConfirmationTitle;

  /// No description provided for @logoutConfirmationMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out? Your local offline data will remain safe on this device.'**
  String get logoutConfirmationMessage;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @employeeId.
  ///
  /// In en, this message translates to:
  /// **'Employee ID'**
  String get employeeId;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessName;

  /// No description provided for @gstNumber.
  ///
  /// In en, this message translates to:
  /// **'GST Number'**
  String get gstNumber;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @timeZone.
  ///
  /// In en, this message translates to:
  /// **'Time Zone'**
  String get timeZone;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormat;

  /// No description provided for @branches.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branches;

  /// No description provided for @multiBranchSupport.
  ///
  /// In en, this message translates to:
  /// **'Multi-Branch Support'**
  String get multiBranchSupport;

  /// No description provided for @editBusinessProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Business Profile'**
  String get editBusinessProfile;

  /// No description provided for @businessProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Business profile updated successfully'**
  String get businessProfileUpdated;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System Theme'**
  String get systemTheme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get tamil;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @collectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Collection Reminders'**
  String get collectionReminders;

  /// No description provided for @paymentAlerts.
  ///
  /// In en, this message translates to:
  /// **'Payment Alerts'**
  String get paymentAlerts;

  /// No description provided for @appUpdates.
  ///
  /// In en, this message translates to:
  /// **'App Updates'**
  String get appUpdates;

  /// No description provided for @marketingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Marketing Notifications'**
  String get marketingNotifications;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @biometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get biometricLogin;

  /// No description provided for @autoLogoutTimer.
  ///
  /// In en, this message translates to:
  /// **'Auto Logout Timer'**
  String get autoLogoutTimer;

  /// No description provided for @sessionInformation.
  ///
  /// In en, this message translates to:
  /// **'Session Information'**
  String get sessionInformation;

  /// No description provided for @trustedDevices.
  ///
  /// In en, this message translates to:
  /// **'Trusted Devices'**
  String get trustedDevices;

  /// No description provided for @currentDevice.
  ///
  /// In en, this message translates to:
  /// **'Current Device'**
  String get currentDevice;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @localBackup.
  ///
  /// In en, this message translates to:
  /// **'Local Backup'**
  String get localBackup;

  /// No description provided for @cloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud Backup'**
  String get cloudBackup;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last Backup'**
  String get lastBackup;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully'**
  String get backupSuccess;

  /// No description provided for @restoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data restored successfully'**
  String get restoreSuccess;

  /// No description provided for @cloudSyncFuture.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup will be available in a future update.'**
  String get cloudSyncFuture;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// No description provided for @buildNumber.
  ///
  /// In en, this message translates to:
  /// **'Build Number'**
  String get buildNumber;

  /// No description provided for @environment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environment;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'Frequently Asked Questions'**
  String get faq;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a Bug'**
  String get reportBug;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get sendFeedback;

  /// No description provided for @appLogs.
  ///
  /// In en, this message translates to:
  /// **'App Logs'**
  String get appLogs;

  /// No description provided for @bugReportSent.
  ///
  /// In en, this message translates to:
  /// **'Bug report submitted successfully'**
  String get bugReportSent;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Feedback sent successfully'**
  String get feedbackSent;

  /// No description provided for @todayCollections.
  ///
  /// In en, this message translates to:
  /// **'Today\'s collections'**
  String get todayCollections;

  /// No description provided for @pendingCollections.
  ///
  /// In en, this message translates to:
  /// **'Pending collections'**
  String get pendingCollections;

  /// No description provided for @collectionCalendar.
  ///
  /// In en, this message translates to:
  /// **'Collection Calendar'**
  String get collectionCalendar;

  /// No description provided for @offlineQueue.
  ///
  /// In en, this message translates to:
  /// **'Offline Queue'**
  String get offlineQueue;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayment;

  /// No description provided for @quickPayment.
  ///
  /// In en, this message translates to:
  /// **'Quick Payment'**
  String get quickPayment;

  /// No description provided for @paymentEntry.
  ///
  /// In en, this message translates to:
  /// **'Payment Entry'**
  String get paymentEntry;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Due Amount'**
  String get dueAmount;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount Paid'**
  String get amountPaid;

  /// No description provided for @paymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get paymentMode;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @upi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get upi;

  /// No description provided for @bankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get bankTransfer;

  /// No description provided for @cheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get cheque;

  /// No description provided for @referenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Reference Number'**
  String get referenceNumber;

  /// No description provided for @collectedDate.
  ///
  /// In en, this message translates to:
  /// **'Collected Date'**
  String get collectedDate;

  /// No description provided for @collectedBy.
  ///
  /// In en, this message translates to:
  /// **'Collected By'**
  String get collectedBy;

  /// No description provided for @collectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Collection Details'**
  String get collectionDetails;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline Mode'**
  String get offlineMode;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Working offline. Transactions will sync automatically when connected.'**
  String get offlineBannerMessage;

  /// No description provided for @searchCustomerOrCollectionId.
  ///
  /// In en, this message translates to:
  /// **'Search customer or collection ID'**
  String get searchCustomerOrCollectionId;

  /// No description provided for @filterCollections.
  ///
  /// In en, this message translates to:
  /// **'Filter collections'**
  String get filterCollections;

  /// No description provided for @noCollectionsYet.
  ///
  /// In en, this message translates to:
  /// **'No collections recorded'**
  String get noCollectionsYet;

  /// No description provided for @noCollectionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Collections will appear here as payments are made.'**
  String get noCollectionsMessage;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded successfully'**
  String get paymentRecorded;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get enterValidAmount;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @shareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Share Receipt'**
  String get shareReceipt;

  /// No description provided for @printReceipt.
  ///
  /// In en, this message translates to:
  /// **'Print Receipt'**
  String get printReceipt;

  /// No description provided for @dailyCollectionReport.
  ///
  /// In en, this message translates to:
  /// **'Daily collection report'**
  String get dailyCollectionReport;

  /// No description provided for @weeklyCollectionReport.
  ///
  /// In en, this message translates to:
  /// **'Weekly collection report'**
  String get weeklyCollectionReport;

  /// No description provided for @monthlyCollectionReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly collection report'**
  String get monthlyCollectionReport;

  /// No description provided for @outstandingReport.
  ///
  /// In en, this message translates to:
  /// **'Outstanding report'**
  String get outstandingReport;

  /// No description provided for @cashSummary.
  ///
  /// In en, this message translates to:
  /// **'Cash summary'**
  String get cashSummary;

  /// No description provided for @customerLedger.
  ///
  /// In en, this message translates to:
  /// **'Customer ledger'**
  String get customerLedger;

  /// No description provided for @collectorPerformance.
  ///
  /// In en, this message translates to:
  /// **'Collector performance'**
  String get collectorPerformance;

  /// No description provided for @missedCollections.
  ///
  /// In en, this message translates to:
  /// **'Missed collections report'**
  String get missedCollections;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 Days'**
  String get last30Days;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom Range'**
  String get customRange;

  /// No description provided for @totalCollected.
  ///
  /// In en, this message translates to:
  /// **'Total Collected'**
  String get totalCollected;

  /// No description provided for @collectionTarget.
  ///
  /// In en, this message translates to:
  /// **'Collection Target'**
  String get collectionTarget;

  /// No description provided for @efficiency.
  ///
  /// In en, this message translates to:
  /// **'Efficiency'**
  String get efficiency;

  /// No description provided for @successRate.
  ///
  /// In en, this message translates to:
  /// **'Success Rate'**
  String get successRate;

  /// No description provided for @showingPerformanceNote.
  ///
  /// In en, this message translates to:
  /// **'Showing your own performance. Team-wide comparison arrives with a future collector directory.'**
  String get showingPerformanceNote;

  /// No description provided for @noReportData.
  ///
  /// In en, this message translates to:
  /// **'No data available for this report period.'**
  String get noReportData;

  /// No description provided for @todaySummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Summary'**
  String get todaySummary;

  /// No description provided for @targetVsCollected.
  ///
  /// In en, this message translates to:
  /// **'Target vs Collected'**
  String get targetVsCollected;

  /// No description provided for @recentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get recentTransactions;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @loanType.
  ///
  /// In en, this message translates to:
  /// **'Loan Type'**
  String get loanType;

  /// No description provided for @principalAmount.
  ///
  /// In en, this message translates to:
  /// **'Principal Amount'**
  String get principalAmount;

  /// No description provided for @tenureMonths.
  ///
  /// In en, this message translates to:
  /// **'Tenure (Months)'**
  String get tenureMonths;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @customerAdded.
  ///
  /// In en, this message translates to:
  /// **'Customer added successfully'**
  String get customerAdded;

  /// No description provided for @customerUpdated.
  ///
  /// In en, this message translates to:
  /// **'Customer updated successfully'**
  String get customerUpdated;

  /// No description provided for @confirmDeleteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this customer? All active loans and records will be archived.'**
  String get confirmDeleteCustomer;

  /// No description provided for @customerHasRelatedDataTitle.
  ///
  /// In en, this message translates to:
  /// **'This customer has related data'**
  String get customerHasRelatedDataTitle;

  /// No description provided for @customerHasRelatedDataMessage.
  ///
  /// In en, this message translates to:
  /// **'This customer has an outstanding balance or collections, so it can\'t be deleted outright. Choose how to proceed.'**
  String get customerHasRelatedDataMessage;

  /// No description provided for @archiveCustomerOption.
  ///
  /// In en, this message translates to:
  /// **'Archive Customer'**
  String get archiveCustomerOption;

  /// No description provided for @archiveCustomerOptionDescription.
  ///
  /// In en, this message translates to:
  /// **'Hides the customer and keeps all financial history. Can be restored later.'**
  String get archiveCustomerOptionDescription;

  /// No description provided for @cascadeDeleteCustomerOption.
  ///
  /// In en, this message translates to:
  /// **'Delete All Related Data'**
  String get cascadeDeleteCustomerOption;

  /// No description provided for @cascadeDeleteCustomerOptionDescription.
  ///
  /// In en, this message translates to:
  /// **'Permanently removes the customer, loans, and collections. Cannot be undone.'**
  String get cascadeDeleteCustomerOptionDescription;

  /// No description provided for @recommendedBadge.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED'**
  String get recommendedBadge;

  /// No description provided for @cascadeDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete everything?'**
  String get cascadeDeleteConfirmTitle;

  /// No description provided for @cascadeDeleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently remove this customer along with all of their loans and collections. This cannot be undone.'**
  String get cascadeDeleteConfirmMessage;

  /// No description provided for @cascadeDeleteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get cascadeDeleteConfirmAction;

  /// No description provided for @customerArchived.
  ///
  /// In en, this message translates to:
  /// **'Customer archived'**
  String get customerArchived;

  /// No description provided for @customerRestored.
  ///
  /// In en, this message translates to:
  /// **'Customer restored'**
  String get customerRestored;

  /// No description provided for @restoreCustomer.
  ///
  /// In en, this message translates to:
  /// **'Restore customer'**
  String get restoreCustomer;

  /// No description provided for @restoreCustomerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Restore this customer?'**
  String get restoreCustomerQuestion;

  /// No description provided for @confirmRestoreCustomer.
  ///
  /// In en, this message translates to:
  /// **'This customer will become active again and reappear in your customer list.'**
  String get confirmRestoreCustomer;

  /// No description provided for @archivedCustomers.
  ///
  /// In en, this message translates to:
  /// **'Archived Customers'**
  String get archivedCustomers;

  /// No description provided for @archivedStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archivedStatusLabel;

  /// No description provided for @noArchivedCustomers.
  ///
  /// In en, this message translates to:
  /// **'No archived customers'**
  String get noArchivedCustomers;

  /// No description provided for @noArchivedCustomersMessage.
  ///
  /// In en, this message translates to:
  /// **'Customers you archive will appear here.'**
  String get noArchivedCustomersMessage;

  /// No description provided for @todayPending.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Pending'**
  String get todayPending;

  /// No description provided for @totalCustomers.
  ///
  /// In en, this message translates to:
  /// **'Total Customers'**
  String get totalCustomers;

  /// No description provided for @collectionsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Collections This Month'**
  String get collectionsThisMonth;

  /// No description provided for @activeLoans.
  ///
  /// In en, this message translates to:
  /// **'Active Loans'**
  String get activeLoans;

  /// No description provided for @completedLoans.
  ///
  /// In en, this message translates to:
  /// **'Completed Loans'**
  String get completedLoans;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @collectionAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Collection Analytics'**
  String get collectionAnalytics;

  /// No description provided for @businessKpis.
  ///
  /// In en, this message translates to:
  /// **'Business KPIs'**
  String get businessKpis;

  /// No description provided for @averageCollection.
  ///
  /// In en, this message translates to:
  /// **'Average Collection'**
  String get averageCollection;

  /// No description provided for @recoveryRate.
  ///
  /// In en, this message translates to:
  /// **'Recovery Rate'**
  String get recoveryRate;

  /// No description provided for @collectionEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Collection Efficiency'**
  String get collectionEfficiency;

  /// No description provided for @averageEmi.
  ///
  /// In en, this message translates to:
  /// **'Average EMI'**
  String get averageEmi;

  /// No description provided for @loanCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Loan Completion Rate'**
  String get loanCompletionRate;

  /// No description provided for @monthlyGrowth.
  ///
  /// In en, this message translates to:
  /// **'Monthly Growth'**
  String get monthlyGrowth;

  /// No description provided for @yearlyGrowth.
  ///
  /// In en, this message translates to:
  /// **'Yearly Growth'**
  String get yearlyGrowth;

  /// No description provided for @viewCustomers.
  ///
  /// In en, this message translates to:
  /// **'View Customers'**
  String get viewCustomers;

  /// No description provided for @viewReports.
  ///
  /// In en, this message translates to:
  /// **'View Reports'**
  String get viewReports;

  /// No description provided for @recordCollection.
  ///
  /// In en, this message translates to:
  /// **'Record Collection'**
  String get recordCollection;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @pendingQueue.
  ///
  /// In en, this message translates to:
  /// **'Pending Queue'**
  String get pendingQueue;

  /// No description provided for @failedQueue.
  ///
  /// In en, this message translates to:
  /// **'Failed Queue'**
  String get failedQueue;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last Synced'**
  String get lastSynced;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @cameraRear.
  ///
  /// In en, this message translates to:
  /// **'Camera (Rear)'**
  String get cameraRear;

  /// No description provided for @cameraFront.
  ///
  /// In en, this message translates to:
  /// **'Camera (Front)'**
  String get cameraFront;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake Photo'**
  String get retakePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @cropPhoto.
  ///
  /// In en, this message translates to:
  /// **'Crop Photo'**
  String get cropPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove Photo'**
  String get removePhoto;

  /// No description provided for @viewPhoto.
  ///
  /// In en, this message translates to:
  /// **'View Photo'**
  String get viewPhoto;

  /// No description provided for @replacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace Photo'**
  String get replacePhoto;

  /// No description provided for @photoPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Photo Permission Required'**
  String get photoPermissionRequired;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera Permission Required'**
  String get cameraPermissionRequired;

  /// No description provided for @permissionRationale.
  ///
  /// In en, this message translates to:
  /// **'Vasool OS requires permission to take or select customer photos for identification.'**
  String get permissionRationale;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image size must be less than 10MB'**
  String get imageTooLarge;

  /// No description provided for @invalidImageFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid image format. Supported formats: JPG, PNG, WEBP'**
  String get invalidImageFormat;

  /// No description provided for @photoError.
  ///
  /// In en, this message translates to:
  /// **'Failed to process photo'**
  String get photoError;

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved successfully'**
  String get photoSaved;

  /// No description provided for @confirmDeletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove this photo?'**
  String get confirmDeletePhoto;

  /// No description provided for @failedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String failedCount(int count);

  /// No description provided for @pendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String pendingCount(int count);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'SYNC NOW'**
  String get syncNow;

  /// No description provided for @noCustomerGrowthData.
  ///
  /// In en, this message translates to:
  /// **'No customer growth data yet'**
  String get noCustomerGrowthData;

  /// No description provided for @customerFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerFilterLabel;

  /// No description provided for @collectorFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get collectorFilterLabel;

  /// No description provided for @myCollectionsOnly.
  ///
  /// In en, this message translates to:
  /// **'My collections only'**
  String get myCollectionsOnly;

  /// No description provided for @resetFilter.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetFilter;

  /// No description provided for @applyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilter;

  /// No description provided for @nothingToShowYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get nothingToShowYet;

  /// No description provided for @noCollectionsInWindow.
  ///
  /// In en, this message translates to:
  /// **'No collections in this window'**
  String get noCollectionsInWindow;

  /// No description provided for @dueAndPaidSummary.
  ///
  /// In en, this message translates to:
  /// **'Due {due} · Paid {paid}'**
  String dueAndPaidSummary(String due, String paid);

  /// No description provided for @codeAndPhone.
  ///
  /// In en, this message translates to:
  /// **'{code} · {phone}'**
  String codeAndPhone(String code, String phone);

  /// No description provided for @clearAllNotifications.
  ///
  /// In en, this message translates to:
  /// **'Clear All Notifications'**
  String get clearAllNotifications;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @business.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get business;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @amountHeader.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountHeader;

  /// No description provided for @dateHeader.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateHeader;

  /// No description provided for @currencyInr.
  ///
  /// In en, this message translates to:
  /// **'INR (₹)'**
  String get currencyInr;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'USD (\$)'**
  String get currencyUsd;

  /// No description provided for @currencyEur.
  ///
  /// In en, this message translates to:
  /// **'EUR (€)'**
  String get currencyEur;

  /// No description provided for @currencyAed.
  ///
  /// In en, this message translates to:
  /// **'AED (د.إ)'**
  String get currencyAed;

  /// No description provided for @tzKolkata.
  ///
  /// In en, this message translates to:
  /// **'Asia/Kolkata (IST)'**
  String get tzKolkata;

  /// No description provided for @tzUtc.
  ///
  /// In en, this message translates to:
  /// **'UTC (+00:00)'**
  String get tzUtc;

  /// No description provided for @tzDubai.
  ///
  /// In en, this message translates to:
  /// **'Asia/Dubai (GST)'**
  String get tzDubai;

  /// No description provided for @dateFormatDdmmyyyy.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get dateFormatDdmmyyyy;

  /// No description provided for @dateFormatMmddyyyy.
  ///
  /// In en, this message translates to:
  /// **'MM/DD/YYYY'**
  String get dateFormatMmddyyyy;

  /// No description provided for @dateFormatYyyymmdd.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get dateFormatYyyymmdd;

  /// No description provided for @describeIssue.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue or error you encountered:'**
  String get describeIssue;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @tellUsImprove.
  ///
  /// In en, this message translates to:
  /// **'We love hearing from you! Tell us how we can improve:'**
  String get tellUsImprove;

  /// No description provided for @openingMailApp.
  ///
  /// In en, this message translates to:
  /// **'Opening mail app for {email}'**
  String openingMailApp(String email);

  /// No description provided for @callingPhone.
  ///
  /// In en, this message translates to:
  /// **'Calling {phone}'**
  String callingPhone(String phone);

  /// No description provided for @openingWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Opening WhatsApp Support chat...'**
  String get openingWhatsapp;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get invalidPhone;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get invalidAmount;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Network error occurred. Please check your connection.'**
  String get networkError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error occurred. Please try again later.'**
  String get serverError;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get permissionDenied;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get backupFailed;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get restoreFailed;

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}'**
  String helloUser(String name);

  /// No description provided for @collectedAmount.
  ///
  /// In en, this message translates to:
  /// **'Collected {amount}'**
  String collectedAmount(String amount);

  /// No description provided for @customerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Customer} other{{count} Customers}}'**
  String customerCount(int count);

  /// No description provided for @pendingCollectionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Pending Collection} other{{count} Pending Collections}}'**
  String pendingCollectionsCount(int count);

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Collections, simplified.'**
  String get splashTagline;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// No description provided for @onboardingSlide1Title.
  ///
  /// In en, this message translates to:
  /// **'Collect Payments Faster'**
  String get onboardingSlide1Title;

  /// No description provided for @onboardingSlide1Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Record every customer payment instantly. No notebooks. No duplicate entries. Everything stays organized automatically.'**
  String get onboardingSlide1Subtitle;

  /// No description provided for @onboardingSlide2Title.
  ///
  /// In en, this message translates to:
  /// **'Track Your Business'**
  String get onboardingSlide2Title;

  /// No description provided for @onboardingSlide2Subtitle.
  ///
  /// In en, this message translates to:
  /// **'View daily collections, pending payments, customer records, reports, and business performance in one place.'**
  String get onboardingSlide2Subtitle;

  /// No description provided for @onboardingSlide3Title.
  ///
  /// In en, this message translates to:
  /// **'Secure. Offline. Reliable.'**
  String get onboardingSlide3Title;

  /// No description provided for @onboardingSlide3Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Work even without internet. Your data stays protected with secure backup and automatic synchronization.'**
  String get onboardingSlide3Subtitle;

  /// No description provided for @onboardingSlideCustomersTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage Customers'**
  String get onboardingSlideCustomersTitle;

  /// No description provided for @onboardingSlideCustomersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track every customer, their loans, and their outstanding balance in one organized place.'**
  String get onboardingSlideCustomersSubtitle;

  /// No description provided for @onboardingSlideReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to Start'**
  String get onboardingSlideReadyTitle;

  /// No description provided for @onboardingSlideReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register your business to set up your account and start managing collections today.'**
  String get onboardingSlideReadySubtitle;

  /// No description provided for @permissionCameraRationale.
  ///
  /// In en, this message translates to:
  /// **'Vasool OS needs camera access to capture customer profile photos.'**
  String get permissionCameraRationale;

  /// No description provided for @permissionGalleryRationale.
  ///
  /// In en, this message translates to:
  /// **'Vasool OS needs photo library access to select a customer photo.'**
  String get permissionGalleryRationale;

  /// No description provided for @permissionNotificationRationale.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications to receive payment reminders and collection alerts.'**
  String get permissionNotificationRationale;

  /// No description provided for @permissionBiometricRationale.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics for fast, secure app unlock.'**
  String get permissionBiometricRationale;

  /// No description provided for @permissionPermanentlyDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'This permission was denied. Open Settings to enable it.'**
  String get permissionPermanentlyDeniedMessage;

  /// No description provided for @permissionSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'You can manage app permissions in your device Settings.'**
  String get permissionSettingsHint;

  /// No description provided for @pendingTab.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingTab;

  /// No description provided for @collectedTab.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collectedTab;

  /// No description provided for @skippedTab.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skippedTab;

  /// No description provided for @todaysProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Progress'**
  String get todaysProgress;

  /// No description provided for @allDoneForToday.
  ///
  /// In en, this message translates to:
  /// **'All done for today!'**
  String get allDoneForToday;

  /// No description provided for @allDoneForTodayMessage.
  ///
  /// In en, this message translates to:
  /// **'Every customer on today\'s route has been collected or skipped.'**
  String get allDoneForTodayMessage;

  /// No description provided for @quickCollect.
  ///
  /// In en, this message translates to:
  /// **'Quick Collect'**
  String get quickCollect;

  /// No description provided for @nextCustomer.
  ///
  /// In en, this message translates to:
  /// **'Next customer'**
  String get nextCustomer;

  /// No description provided for @sortManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get sortManual;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get sortNearest;

  /// No description provided for @sortLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get sortLearned;

  /// No description provided for @sortByLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortByLabel;

  /// No description provided for @distanceAway.
  ///
  /// In en, this message translates to:
  /// **'{distance} away'**
  String distanceAway(String distance);

  /// No description provided for @callCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callCustomer;

  /// No description provided for @whatsappCustomer.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsappCustomer;

  /// No description provided for @navigateToCustomer.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigateToCustomer;

  /// No description provided for @couldNotOpenDialer.
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone dialer.'**
  String get couldNotOpenDialer;

  /// No description provided for @couldNotOpenWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp is not available on this device.'**
  String get couldNotOpenWhatsApp;

  /// No description provided for @couldNotOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Maps.'**
  String get couldNotOpenMaps;

  /// No description provided for @collectionLocationShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get collectionLocationShop;

  /// No description provided for @collectionLocationHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get collectionLocationHome;

  /// No description provided for @collectionLocationOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get collectionLocationOffice;

  /// No description provided for @collectionLocationMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get collectionLocationMarket;

  /// No description provided for @collectionLocationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get collectionLocationOther;

  /// No description provided for @defaultLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Default location'**
  String get defaultLocationLabel;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Location permission required'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Enable location access in Settings to sort by nearest customer.'**
  String get locationPermissionDeniedMessage;

  /// No description provided for @enableLocationForNearestSort.
  ///
  /// In en, this message translates to:
  /// **'Enable location to sort by nearest customer.'**
  String get enableLocationForNearestSort;

  /// No description provided for @overdueFilter.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueFilter;

  /// No description provided for @nearbyFilter.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get nearbyFilter;

  /// No description provided for @skipCollection.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipCollection;

  /// No description provided for @retryCollection.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryCollection;

  /// No description provided for @skipReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for skipping'**
  String get skipReasonLabel;

  /// No description provided for @skipReasonShopClosed.
  ///
  /// In en, this message translates to:
  /// **'Shop Closed'**
  String get skipReasonShopClosed;

  /// No description provided for @skipReasonCustomerNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Customer Not Available'**
  String get skipReasonCustomerNotAvailable;

  /// No description provided for @skipReasonWillPayLater.
  ///
  /// In en, this message translates to:
  /// **'Will Pay Later'**
  String get skipReasonWillPayLater;

  /// No description provided for @skipReasonPhoneSwitchedOff.
  ///
  /// In en, this message translates to:
  /// **'Phone Switched Off'**
  String get skipReasonPhoneSwitchedOff;

  /// No description provided for @skipReasonRequestedEveningVisit.
  ///
  /// In en, this message translates to:
  /// **'Requested Evening Visit'**
  String get skipReasonRequestedEveningVisit;

  /// No description provided for @collectionSkipped.
  ///
  /// In en, this message translates to:
  /// **'Collection skipped'**
  String get collectionSkipped;

  /// No description provided for @registerYourBusiness.
  ///
  /// In en, this message translates to:
  /// **'Register Your Business'**
  String get registerYourBusiness;

  /// No description provided for @registrationStepBusinessInfo.
  ///
  /// In en, this message translates to:
  /// **'Business Information'**
  String get registrationStepBusinessInfo;

  /// No description provided for @registrationStepPrimaryAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Primary Administrator'**
  String get registrationStepPrimaryAdministrator;

  /// No description provided for @registrationStepSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get registrationStepSecurity;

  /// No description provided for @registrationStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review & Confirm'**
  String get registrationStepReview;

  /// No description provided for @registrationStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String registrationStepLabel(int step, int total);

  /// No description provided for @businessMobile.
  ///
  /// In en, this message translates to:
  /// **'Business Mobile'**
  String get businessMobile;

  /// No description provided for @businessEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Business Email (Optional)'**
  String get businessEmailOptional;

  /// No description provided for @businessAddress.
  ///
  /// In en, this message translates to:
  /// **'Business Address'**
  String get businessAddress;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @businessLogoOptional.
  ///
  /// In en, this message translates to:
  /// **'Business Logo (Optional)'**
  String get businessLogoOptional;

  /// No description provided for @addLogo.
  ///
  /// In en, this message translates to:
  /// **'Add Logo'**
  String get addLogo;

  /// No description provided for @changeLogo.
  ///
  /// In en, this message translates to:
  /// **'Change Logo'**
  String get changeLogo;

  /// No description provided for @businessTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Type'**
  String get businessTypeLabel;

  /// No description provided for @businessTypeFinanceCompany.
  ///
  /// In en, this message translates to:
  /// **'Finance Company'**
  String get businessTypeFinanceCompany;

  /// No description provided for @businessTypeMoneyLending.
  ///
  /// In en, this message translates to:
  /// **'Money Lending'**
  String get businessTypeMoneyLending;

  /// No description provided for @businessTypeChitFund.
  ///
  /// In en, this message translates to:
  /// **'Chit Fund'**
  String get businessTypeChitFund;

  /// No description provided for @businessTypeCollectionAgency.
  ///
  /// In en, this message translates to:
  /// **'Collection Agency'**
  String get businessTypeCollectionAgency;

  /// No description provided for @businessTypePartnershipFirm.
  ///
  /// In en, this message translates to:
  /// **'Partnership Firm'**
  String get businessTypePartnershipFirm;

  /// No description provided for @businessTypePrivateLimited.
  ///
  /// In en, this message translates to:
  /// **'Private Limited Company'**
  String get businessTypePrivateLimited;

  /// No description provided for @businessTypeLlp.
  ///
  /// In en, this message translates to:
  /// **'LLP'**
  String get businessTypeLlp;

  /// No description provided for @businessTypeSoleProprietorship.
  ///
  /// In en, this message translates to:
  /// **'Sole Proprietorship'**
  String get businessTypeSoleProprietorship;

  /// No description provided for @businessTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get businessTypeOther;

  /// No description provided for @collectionFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Collection Frequency'**
  String get collectionFrequencyLabel;

  /// No description provided for @collectionFrequencyDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get collectionFrequencyDaily;

  /// No description provided for @collectionFrequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get collectionFrequencyWeekly;

  /// No description provided for @collectionFrequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get collectionFrequencyMonthly;

  /// No description provided for @workingDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Working Days'**
  String get workingDaysLabel;

  /// No description provided for @weekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySun;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @createMpin.
  ///
  /// In en, this message translates to:
  /// **'Create MPIN'**
  String get createMpin;

  /// No description provided for @confirmMpin.
  ///
  /// In en, this message translates to:
  /// **'Confirm MPIN'**
  String get confirmMpin;

  /// No description provided for @mpinHint.
  ///
  /// In en, this message translates to:
  /// **'4-digit PIN'**
  String get mpinHint;

  /// No description provided for @enableBiometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Enable Biometric Unlock'**
  String get enableBiometricUnlock;

  /// No description provided for @securityStepExplanation.
  ///
  /// In en, this message translates to:
  /// **'Protect your business data. Your MPIN unlocks the app quickly, and biometrics add an extra layer of security using your fingerprint or face.'**
  String get securityStepExplanation;

  /// No description provided for @reviewBusinessInformation.
  ///
  /// In en, this message translates to:
  /// **'Business Information'**
  String get reviewBusinessInformation;

  /// No description provided for @reviewPrimaryAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Primary Administrator'**
  String get reviewPrimaryAdministrator;

  /// No description provided for @confirmRegistration.
  ///
  /// In en, this message translates to:
  /// **'Confirm Registration'**
  String get confirmRegistration;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get roleSuperAdmin;

  /// No description provided for @rolePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get rolePartner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleCollector.
  ///
  /// In en, this message translates to:
  /// **'Collector'**
  String get roleCollector;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @userManagementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add partners, managers & collectors'**
  String get userManagementSubtitle;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @editUser.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get editUser;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get searchUsers;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noUsersYet.
  ///
  /// In en, this message translates to:
  /// **'No users added yet'**
  String get noUsersYet;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetMpin.
  ///
  /// In en, this message translates to:
  /// **'Reset MPIN'**
  String get resetMpin;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @newMpin.
  ///
  /// In en, this message translates to:
  /// **'New MPIN'**
  String get newMpin;

  /// No description provided for @confirmNewMpin.
  ///
  /// In en, this message translates to:
  /// **'Confirm New MPIN'**
  String get confirmNewMpin;

  /// No description provided for @deactivateUser.
  ///
  /// In en, this message translates to:
  /// **'Deactivate User'**
  String get deactivateUser;

  /// No description provided for @reactivateUser.
  ///
  /// In en, this message translates to:
  /// **'Reactivate User'**
  String get reactivateUser;

  /// No description provided for @deactivateUserConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This user will no longer be able to log in. You can reactivate them later.'**
  String get deactivateUserConfirmation;

  /// No description provided for @userSaved.
  ///
  /// In en, this message translates to:
  /// **'User saved successfully.'**
  String get userSaved;

  /// No description provided for @usernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is already taken.'**
  String get usernameTaken;

  /// No description provided for @saveUser.
  ///
  /// In en, this message translates to:
  /// **'Save User'**
  String get saveUser;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @registrationSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Vasool OS'**
  String get registrationSuccessTitle;

  /// No description provided for @registrationSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your business has been successfully registered.'**
  String get registrationSuccessMessage;

  /// No description provided for @goToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Go to Dashboard'**
  String get goToDashboard;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
