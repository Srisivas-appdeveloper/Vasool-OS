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
  String get welcomeTitle => 'Welcome to Vasool OS';

  @override
  String get welcomeSubtitle =>
      'Manage customers, collections, and your team from anywhere — securely backed up to the cloud.';

  @override
  String get welcomeLogin => 'Login';

  @override
  String get welcomeRegisterBusiness => 'Register Business';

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
  String get authenticationConnectionRefusedError =>
      'Could not reach the server. It may be offline, or the app may be pointed at the wrong address.';

  @override
  String get authenticationTimeoutError =>
      'The request timed out. Check your connection and try again.';

  @override
  String get authenticationServerUnavailableError =>
      'The service is temporarily unavailable. Please try again shortly.';

  @override
  String get authenticationForbiddenError => 'Access denied.';

  @override
  String get authenticationNotFoundError =>
      'The requested resource could not be found.';

  @override
  String get authenticationValidationError =>
      'Please check your details and try again.';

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
      'Payment history will appear when collections are recorded.';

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

  @override
  String get userProfile => 'User Profile';

  @override
  String get businessProfile => 'Business Profile';

  @override
  String get appPreferences => 'App Preferences';

  @override
  String get themeSettings => 'Theme Settings';

  @override
  String get languageSettings => 'Language Settings';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get securitySettings => 'Security Settings';

  @override
  String get backupAndRestore => 'Backup & Restore';

  @override
  String get about => 'About';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get licenses => 'Open Source Licenses';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get logoutConfirmationTitle => 'Log out of Vasool OS?';

  @override
  String get logoutConfirmationMessage =>
      'Are you sure you want to log out? Your local offline data will remain safe on this device.';

  @override
  String get role => 'Role';

  @override
  String get companyName => 'Company Name';

  @override
  String get branch => 'Branch';

  @override
  String get employeeId => 'Employee ID';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get businessName => 'Business Name';

  @override
  String get gstNumber => 'GST Number';

  @override
  String get currency => 'Currency';

  @override
  String get timeZone => 'Time Zone';

  @override
  String get dateFormat => 'Date Format';

  @override
  String get branches => 'Branches';

  @override
  String get multiBranchSupport => 'Multi-Branch Support';

  @override
  String get editBusinessProfile => 'Edit Business Profile';

  @override
  String get businessProfileUpdated => 'Business profile updated successfully';

  @override
  String get theme => 'Theme';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get systemTheme => 'System Theme';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get tamil => 'Tamil';

  @override
  String get notifications => 'Notifications';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get collectionReminders => 'Collection Reminders';

  @override
  String get paymentAlerts => 'Payment Alerts';

  @override
  String get appUpdates => 'App Updates';

  @override
  String get marketingNotifications => 'Marketing Notifications';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get changePin => 'Change PIN';

  @override
  String get biometricLogin => 'Biometric Login';

  @override
  String get autoLogoutTimer => 'Auto Logout Timer';

  @override
  String get sessionInformation => 'Session Information';

  @override
  String get trustedDevices => 'Trusted Devices';

  @override
  String get currentDevice => 'Current Device';

  @override
  String get backup => 'Backup';

  @override
  String get restore => 'Restore';

  @override
  String get localBackup => 'Local Backup';

  @override
  String get cloudBackup => 'Cloud Backup';

  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get lastBackup => 'Last Backup';

  @override
  String get backupSuccess => 'Backup exported successfully';

  @override
  String get restoreSuccess => 'Data restored successfully';

  @override
  String get cloudSyncFuture =>
      'Cloud backup will be available in a future update.';

  @override
  String get appVersion => 'App Version';

  @override
  String get buildNumber => 'Build Number';

  @override
  String get environment => 'Environment';

  @override
  String get faq => 'Frequently Asked Questions';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get reportBug => 'Report a Bug';

  @override
  String get sendFeedback => 'Send Feedback';

  @override
  String get appLogs => 'App Logs';

  @override
  String get bugReportSent => 'Bug report submitted successfully';

  @override
  String get feedbackSent => 'Feedback sent successfully';

  @override
  String get todayCollections => 'Today\'s collections';

  @override
  String get pendingCollections => 'Pending collections';

  @override
  String get collectionCalendar => 'Collection Calendar';

  @override
  String get offlineQueue => 'Offline Queue';

  @override
  String get recordPayment => 'Record Payment';

  @override
  String get quickPayment => 'Quick Payment';

  @override
  String get paymentEntry => 'Payment Entry';

  @override
  String get pending => 'Pending';

  @override
  String get paid => 'Paid';

  @override
  String get partial => 'Partial';

  @override
  String get overdue => 'Overdue';

  @override
  String get remaining => 'Remaining';

  @override
  String get due => 'Due';

  @override
  String get dueAmount => 'Due Amount';

  @override
  String get amountPaid => 'Amount Paid';

  @override
  String get paymentMode => 'Payment Mode';

  @override
  String get cash => 'Cash';

  @override
  String get upi => 'UPI';

  @override
  String get bankTransfer => 'Bank Transfer';

  @override
  String get cheque => 'Cheque';

  @override
  String get referenceNumber => 'Reference Number';

  @override
  String get collectedDate => 'Collected Date';

  @override
  String get collectedBy => 'Collected By';

  @override
  String get collectionDetails => 'Collection Details';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String get offlineBannerMessage =>
      'Working offline. Transactions will sync automatically when connected.';

  @override
  String get searchCustomerOrCollectionId => 'Search customer or collection ID';

  @override
  String get filterCollections => 'Filter collections';

  @override
  String get noCollectionsYet => 'No collections recorded';

  @override
  String get noCollectionsMessage =>
      'Collections will appear here as payments are made.';

  @override
  String get paymentRecorded => 'Payment recorded successfully';

  @override
  String get enterValidAmount => 'Please enter a valid amount';

  @override
  String get timeline => 'Timeline';

  @override
  String get receipt => 'Receipt';

  @override
  String get shareReceipt => 'Share Receipt';

  @override
  String get printReceipt => 'Print Receipt';

  @override
  String get dailyCollectionReport => 'Daily collection report';

  @override
  String get weeklyCollectionReport => 'Weekly collection report';

  @override
  String get monthlyCollectionReport => 'Monthly collection report';

  @override
  String get outstandingReport => 'Outstanding report';

  @override
  String get cashSummary => 'Cash summary';

  @override
  String get customerLedger => 'Customer ledger';

  @override
  String get collectorPerformance => 'Collector performance';

  @override
  String get missedCollections => 'Missed collections report';

  @override
  String get export => 'Export';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportExcel => 'Export Excel';

  @override
  String get dateRange => 'Date Range';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get last30Days => 'Last 30 Days';

  @override
  String get customRange => 'Custom Range';

  @override
  String get totalCollected => 'Total Collected';

  @override
  String get collectionTarget => 'Collection Target';

  @override
  String get efficiency => 'Efficiency';

  @override
  String get successRate => 'Success Rate';

  @override
  String get showingPerformanceNote =>
      'Showing your own performance. Team-wide comparison arrives with a future collector directory.';

  @override
  String get noReportData => 'No data available for this report period.';

  @override
  String get todaySummary => 'Today\'s Summary';

  @override
  String get targetVsCollected => 'Target vs Collected';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get viewAll => 'View All';

  @override
  String get loanType => 'Loan Type';

  @override
  String get principalAmount => 'Principal Amount';

  @override
  String get tenureMonths => 'Tenure (Months)';

  @override
  String get frequency => 'Frequency';

  @override
  String get customerAdded => 'Customer added successfully';

  @override
  String get customerUpdated => 'Customer updated successfully';

  @override
  String get confirmDeleteCustomer =>
      'Are you sure you want to delete this customer? All active loans and records will be archived.';

  @override
  String get customerHasRelatedDataTitle => 'This customer has related data';

  @override
  String get customerHasRelatedDataMessage =>
      'This customer has an outstanding balance or collections, so it can\'t be deleted outright. Choose how to proceed.';

  @override
  String get archiveCustomerOption => 'Archive Customer';

  @override
  String get archiveCustomerOptionDescription =>
      'Hides the customer and keeps all financial history. Can be restored later.';

  @override
  String get cascadeDeleteCustomerOption => 'Delete All Related Data';

  @override
  String get cascadeDeleteCustomerOptionDescription =>
      'Permanently removes the customer, loans, and collections. Cannot be undone.';

  @override
  String get recommendedBadge => 'RECOMMENDED';

  @override
  String get cascadeDeleteConfirmTitle => 'Permanently delete everything?';

  @override
  String get cascadeDeleteConfirmMessage =>
      'This will permanently remove this customer along with all of their loans and collections. This cannot be undone.';

  @override
  String get cascadeDeleteConfirmAction => 'Delete Permanently';

  @override
  String get customerArchived => 'Customer archived';

  @override
  String get customerRestored => 'Customer restored';

  @override
  String get restoreCustomer => 'Restore customer';

  @override
  String get restoreCustomerQuestion => 'Restore this customer?';

  @override
  String get confirmRestoreCustomer =>
      'This customer will become active again and reappear in your customer list.';

  @override
  String get archivedCustomers => 'Archived Customers';

  @override
  String get archivedStatusLabel => 'Archived';

  @override
  String get noArchivedCustomers => 'No archived customers';

  @override
  String get noArchivedCustomersMessage =>
      'Customers you archive will appear here.';

  @override
  String get todayPending => 'Today\'s Pending';

  @override
  String get totalCustomers => 'Total Customers';

  @override
  String get collectionsThisMonth => 'Collections This Month';

  @override
  String get activeLoans => 'Active Loans';

  @override
  String get completedLoans => 'Completed Loans';

  @override
  String get recentActivity => 'Recent Activity';

  @override
  String get collectionAnalytics => 'Collection Analytics';

  @override
  String get businessKpis => 'Business KPIs';

  @override
  String get averageCollection => 'Average Collection';

  @override
  String get recoveryRate => 'Recovery Rate';

  @override
  String get collectionEfficiency => 'Collection Efficiency';

  @override
  String get averageEmi => 'Average EMI';

  @override
  String get loanCompletionRate => 'Loan Completion Rate';

  @override
  String get monthlyGrowth => 'Monthly Growth';

  @override
  String get yearlyGrowth => 'Yearly Growth';

  @override
  String get viewCustomers => 'View Customers';

  @override
  String get viewReports => 'View Reports';

  @override
  String get recordCollection => 'Record Collection';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get syncing => 'Syncing...';

  @override
  String get pendingQueue => 'Pending Queue';

  @override
  String get failedQueue => 'Failed Queue';

  @override
  String get lastSynced => 'Last Synced';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get cameraRear => 'Camera (Rear)';

  @override
  String get cameraFront => 'Camera (Front)';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get retakePhoto => 'Retake Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get cropPhoto => 'Crop Photo';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get viewPhoto => 'View Photo';

  @override
  String get replacePhoto => 'Replace Photo';

  @override
  String get photoPermissionRequired => 'Photo Permission Required';

  @override
  String get cameraPermissionRequired => 'Camera Permission Required';

  @override
  String get permissionRationale =>
      'Vasool OS requires permission to take or select customer photos for identification.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get imageTooLarge => 'Image size must be less than 10MB';

  @override
  String get invalidImageFormat =>
      'Invalid image format. Supported formats: JPG, PNG, WEBP';

  @override
  String get photoError => 'Failed to process photo';

  @override
  String get photoSaved => 'Photo saved successfully';

  @override
  String get confirmDeletePhoto =>
      'Are you sure you want to remove this photo?';

  @override
  String failedCount(int count) {
    return '$count failed';
  }

  @override
  String pendingCount(int count) {
    return '$count pending';
  }

  @override
  String get syncNow => 'SYNC NOW';

  @override
  String get noCustomerGrowthData => 'No customer growth data yet';

  @override
  String get customerFilterLabel => 'Customer';

  @override
  String get collectorFilterLabel => 'Collector';

  @override
  String get myCollectionsOnly => 'My collections only';

  @override
  String get resetFilter => 'Reset';

  @override
  String get applyFilter => 'Apply';

  @override
  String get nothingToShowYet => 'Nothing to show yet';

  @override
  String get noCollectionsInWindow => 'No collections in this window';

  @override
  String dueAndPaidSummary(String due, String paid) {
    return 'Due $due · Paid $paid';
  }

  @override
  String codeAndPhone(String code, String phone) {
    return '$code · $phone';
  }

  @override
  String get clearAllNotifications => 'Clear All Notifications';

  @override
  String get clearAll => 'Clear All';

  @override
  String get all => 'All';

  @override
  String get business => 'Business';

  @override
  String get system => 'System';

  @override
  String get amountHeader => 'Amount';

  @override
  String get dateHeader => 'Date';

  @override
  String get currencyInr => 'INR (₹)';

  @override
  String get currencyUsd => 'USD (\$)';

  @override
  String get currencyEur => 'EUR (€)';

  @override
  String get currencyAed => 'AED (د.إ)';

  @override
  String get tzKolkata => 'Asia/Kolkata (IST)';

  @override
  String get tzUtc => 'UTC (+00:00)';

  @override
  String get tzDubai => 'Asia/Dubai (GST)';

  @override
  String get dateFormatDdmmyyyy => 'DD/MM/YYYY';

  @override
  String get dateFormatMmddyyyy => 'MM/DD/YYYY';

  @override
  String get dateFormatYyyymmdd => 'YYYY-MM-DD';

  @override
  String get describeIssue => 'Describe the issue or error you encountered:';

  @override
  String get submit => 'Submit';

  @override
  String get tellUsImprove =>
      'We love hearing from you! Tell us how we can improve:';

  @override
  String openingMailApp(String email) {
    return 'Opening mail app for $email';
  }

  @override
  String callingPhone(String phone) {
    return 'Calling $phone';
  }

  @override
  String get openingWhatsapp => 'Opening WhatsApp Support chat...';

  @override
  String get invalidPhone => 'Please enter a valid phone number';

  @override
  String get invalidAmount => 'Please enter a valid amount';

  @override
  String get networkError =>
      'Network error occurred. Please check your connection.';

  @override
  String get serverError => 'Server error occurred. Please try again later.';

  @override
  String get permissionDenied => 'Permission denied';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get backupFailed => 'Backup failed';

  @override
  String get restoreFailed => 'Restore failed';

  @override
  String helloUser(String name) {
    return 'Hello $name';
  }

  @override
  String collectedAmount(String amount) {
    return 'Collected $amount';
  }

  @override
  String customerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Customers',
      one: '1 Customer',
    );
    return '$_temp0';
  }

  @override
  String pendingCollectionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pending Collections',
      one: '1 Pending Collection',
    );
    return '$_temp0';
  }

  @override
  String get splashTagline => 'Collections, simplified.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingGetStarted => 'Get Started';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingSlide1Title => 'Collect Payments Faster';

  @override
  String get onboardingSlide1Subtitle =>
      'Record every customer payment instantly. No notebooks. No duplicate entries. Everything stays organized automatically.';

  @override
  String get onboardingSlide2Title => 'Track Your Business';

  @override
  String get onboardingSlide2Subtitle =>
      'View daily collections, pending payments, customer records, reports, and business performance in one place.';

  @override
  String get onboardingSlide3Title => 'Secure. Offline. Reliable.';

  @override
  String get onboardingSlide3Subtitle =>
      'Work even without internet. Your data stays protected with secure backup and automatic synchronization.';

  @override
  String get onboardingSlideCustomersTitle => 'Manage Customers';

  @override
  String get onboardingSlideCustomersSubtitle =>
      'Track every customer, their loans, and their outstanding balance in one organized place.';

  @override
  String get onboardingSlideReadyTitle => 'Ready to Start';

  @override
  String get onboardingSlideReadySubtitle =>
      'Register your business to set up your account and start managing collections today.';

  @override
  String get permissionCameraRationale =>
      'Vasool OS needs camera access to capture customer profile photos.';

  @override
  String get permissionGalleryRationale =>
      'Vasool OS needs photo library access to select a customer photo.';

  @override
  String get permissionNotificationRationale =>
      'Enable notifications to receive payment reminders and collection alerts.';

  @override
  String get permissionBiometricRationale =>
      'Use biometrics for fast, secure app unlock.';

  @override
  String get permissionPermanentlyDeniedMessage =>
      'This permission was denied. Open Settings to enable it.';

  @override
  String get permissionSettingsHint =>
      'You can manage app permissions in your device Settings.';

  @override
  String get pendingTab => 'Pending';

  @override
  String get collectedTab => 'Collected';

  @override
  String get skippedTab => 'Skipped';

  @override
  String get todaysProgress => 'Today\'s Progress';

  @override
  String get allDoneForToday => 'All done for today!';

  @override
  String get allDoneForTodayMessage =>
      'Every customer on today\'s route has been collected or skipped.';

  @override
  String get quickCollect => 'Quick Collect';

  @override
  String get nextCustomer => 'Next customer';

  @override
  String get sortManual => 'Manual';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get sortLearned => 'Learned';

  @override
  String get sortByLabel => 'Sort by';

  @override
  String distanceAway(String distance) {
    return '$distance away';
  }

  @override
  String get callCustomer => 'Call';

  @override
  String get whatsappCustomer => 'WhatsApp';

  @override
  String get navigateToCustomer => 'Navigate';

  @override
  String get couldNotOpenDialer => 'Could not open the phone dialer.';

  @override
  String get couldNotOpenWhatsApp =>
      'WhatsApp is not available on this device.';

  @override
  String get couldNotOpenMaps => 'Could not open Google Maps.';

  @override
  String get collectionLocationShop => 'Shop';

  @override
  String get collectionLocationHome => 'Home';

  @override
  String get collectionLocationOffice => 'Office';

  @override
  String get collectionLocationMarket => 'Market';

  @override
  String get collectionLocationOther => 'Other';

  @override
  String get defaultLocationLabel => 'Default location';

  @override
  String get locationPermissionRequired => 'Location permission required';

  @override
  String get locationPermissionDeniedMessage =>
      'Enable location access in Settings to sort by nearest customer.';

  @override
  String get enableLocationForNearestSort =>
      'Enable location to sort by nearest customer.';

  @override
  String get overdueFilter => 'Overdue';

  @override
  String get nearbyFilter => 'Nearby';

  @override
  String get skipCollection => 'Skip';

  @override
  String get retryCollection => 'Retry';

  @override
  String get skipReasonLabel => 'Reason for skipping';

  @override
  String get skipReasonShopClosed => 'Shop Closed';

  @override
  String get skipReasonCustomerNotAvailable => 'Customer Not Available';

  @override
  String get skipReasonWillPayLater => 'Will Pay Later';

  @override
  String get skipReasonPhoneSwitchedOff => 'Phone Switched Off';

  @override
  String get skipReasonRequestedEveningVisit => 'Requested Evening Visit';

  @override
  String get collectionSkipped => 'Collection skipped';

  @override
  String get registerYourBusiness => 'Register Your Business';

  @override
  String get registrationStepBusinessInfo => 'Business Information';

  @override
  String get registrationStepPrimaryAdministrator => 'Primary Administrator';

  @override
  String get registrationStepSecurity => 'Security';

  @override
  String get registrationStepReview => 'Review & Confirm';

  @override
  String registrationStepLabel(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get businessMobile => 'Business Mobile';

  @override
  String get businessEmailOptional => 'Business Email (Optional)';

  @override
  String get businessAddress => 'Business Address';

  @override
  String get country => 'Country';

  @override
  String get businessLogoOptional => 'Business Logo (Optional)';

  @override
  String get addLogo => 'Add Logo';

  @override
  String get changeLogo => 'Change Logo';

  @override
  String get businessTypeLabel => 'Business Type';

  @override
  String get businessTypeFinanceCompany => 'Finance Company';

  @override
  String get businessTypeMoneyLending => 'Money Lending';

  @override
  String get businessTypeChitFund => 'Chit Fund';

  @override
  String get businessTypeCollectionAgency => 'Collection Agency';

  @override
  String get businessTypePartnershipFirm => 'Partnership Firm';

  @override
  String get businessTypePrivateLimited => 'Private Limited Company';

  @override
  String get businessTypeLlp => 'LLP';

  @override
  String get businessTypeSoleProprietorship => 'Sole Proprietorship';

  @override
  String get businessTypeOther => 'Other';

  @override
  String get collectionFrequencyLabel => 'Collection Frequency';

  @override
  String get collectionFrequencyDaily => 'Daily';

  @override
  String get collectionFrequencyWeekly => 'Weekly';

  @override
  String get collectionFrequencyMonthly => 'Monthly';

  @override
  String get workingDaysLabel => 'Working Days';

  @override
  String get weekdayMon => 'Mon';

  @override
  String get weekdayTue => 'Tue';

  @override
  String get weekdayWed => 'Wed';

  @override
  String get weekdayThu => 'Thu';

  @override
  String get weekdayFri => 'Fri';

  @override
  String get weekdaySat => 'Sat';

  @override
  String get weekdaySun => 'Sun';

  @override
  String get username => 'Username';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get createMpin => 'Create MPIN';

  @override
  String get confirmMpin => 'Confirm MPIN';

  @override
  String get mpinHint => '4-digit PIN';

  @override
  String get enableBiometricUnlock => 'Enable Biometric Unlock';

  @override
  String get securityStepExplanation =>
      'Protect your business data. Your MPIN unlocks the app quickly, and biometrics add an extra layer of security using your fingerprint or face.';

  @override
  String get reviewBusinessInformation => 'Business Information';

  @override
  String get reviewPrimaryAdministrator => 'Primary Administrator';

  @override
  String get confirmRegistration => 'Confirm Registration';

  @override
  String get roleLabel => 'Role';

  @override
  String get roleSuperAdmin => 'Super Admin';

  @override
  String get rolePartner => 'Partner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleCollector => 'Collector';

  @override
  String get userManagement => 'User Management';

  @override
  String get userManagementSubtitle => 'Add partners, managers & collectors';

  @override
  String get addUser => 'Add User';

  @override
  String get editUser => 'Edit User';

  @override
  String get searchUsers => 'Search users';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get noUsersYet => 'No users added yet';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetMpin => 'Reset MPIN';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmNewPassword => 'Confirm New Password';

  @override
  String get newMpin => 'New MPIN';

  @override
  String get confirmNewMpin => 'Confirm New MPIN';

  @override
  String get deactivateUser => 'Deactivate User';

  @override
  String get reactivateUser => 'Reactivate User';

  @override
  String get deactivateUserConfirmation =>
      'This user will no longer be able to log in. You can reactivate them later.';

  @override
  String get userSaved => 'User saved successfully.';

  @override
  String get usernameTaken => 'This username is already taken.';

  @override
  String get saveUser => 'Save User';

  @override
  String get back => 'Back';

  @override
  String get continueLabel => 'Continue';

  @override
  String get createAccount => 'Create Account';

  @override
  String get registrationSuccessTitle => 'Welcome to Vasool OS';

  @override
  String get registrationSuccessMessage =>
      'Your business has been successfully registered.';

  @override
  String get goToDashboard => 'Go to Dashboard';
}
