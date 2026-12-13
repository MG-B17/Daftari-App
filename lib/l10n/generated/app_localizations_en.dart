// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get securityTitle => 'Security';

  @override
  String get securityBrandCaption => 'Daftari • Ledger protection';

  @override
  String get securityPinHelper => 'Enter 4 digits to continue';

  @override
  String get securityClearAll => 'Clear all';

  @override
  String get securityPreview =>
      'UI preview only — your app is not locked. Demo PIN: 1234.';

  @override
  String get securityPin => 'App PIN';

  @override
  String get securityPinDescription => 'Protect your ledger with a 4-digit PIN';

  @override
  String get securityChangePin => 'Change PIN';

  @override
  String get securityBiometrics => 'Biometric unlock';

  @override
  String get securityBiometricsDescription =>
      'Use fingerprint or face recognition';

  @override
  String get securityAutoLock => 'Auto-lock';

  @override
  String get securityImmediate => 'Immediately';

  @override
  String get securityOneMinute => 'After 1 minute';

  @override
  String get securityFiveMinutes => 'After 5 minutes';

  @override
  String get securityUnlockTitle => 'Enter your PIN';

  @override
  String get securityUnlockSubtitle => 'Keep your customers and ledger private';

  @override
  String get securitySetupTitle => 'Create your PIN';

  @override
  String get securitySetupSubtitle => 'Choose a 4-digit PIN for your ledger';

  @override
  String get securityConfirmTitle => 'Confirm your PIN';

  @override
  String get securityConfirmSubtitle => 'Enter the same PIN again';

  @override
  String get securityChangeTitle => 'Change your PIN';

  @override
  String get securityDisableTitle => 'Turn off PIN';

  @override
  String get securityCurrentPin => 'Enter your current PIN to continue';

  @override
  String get securityResetTitle => 'Reset your PIN';

  @override
  String get securityPinError => 'PIN did not match. Please try again.';

  @override
  String get securityForgotPin => 'Forgot PIN?';

  @override
  String get securityBiometricAction => 'Unlock with biometrics';

  @override
  String get securityRecoveryTitle => 'Recover access';

  @override
  String get securityRecoveryGuidance =>
      'Recovery requires a device screen lock. Without one, reinstalling the app is the only way to reset access and may permanently remove your local ledger. No data has been changed.';

  @override
  String get securityRecoveryPreview =>
      'Preview device-credential recovery? No OS authentication will run and no real PIN will be reset.';

  @override
  String get securityBiometricPreview =>
      'Preview biometric unlock? No OS authentication will run.';

  @override
  String get securityComplete => 'PIN updated';

  @override
  String get securityCompleteDescription =>
      'Your security settings have been saved.';

  @override
  String get securityPinSetupSuccessTitle => 'PIN enabled';

  @override
  String get securityPinSetupSuccessMessage =>
      'Your ledger is now protected with a 4-digit PIN.';

  @override
  String get securityPinChangedMessage => 'Your app PIN has been updated.';

  @override
  String get securityPinDisabledTitle => 'PIN turned off';

  @override
  String get securityPinDisabledMessage =>
      'App PIN protection has been removed.';

  @override
  String get securityBiometricEnabledTitle => 'Biometric unlock enabled';

  @override
  String get securityBiometricEnabledMessage =>
      'You can now unlock Daftari with biometrics.';

  @override
  String get securityStorageError =>
      'Security data could not be read or saved safely. Access is locked. Restart the app and try again. Your ledger has not been deleted.';

  @override
  String get securityAuthUnavailable =>
      'Authentication was cancelled or unavailable. Please try again or use your app PIN.';

  @override
  String securityCooldown(int seconds) {
    return 'Too many attempts. Try again in $seconds seconds.';
  }

  @override
  String get securityDone => 'Done';

  @override
  String get securityDeleteDigit => 'Delete last digit';

  @override
  String securityPinProgress(int count) {
    return '$count of 4 PIN digits entered';
  }

  @override
  String get appTitle => 'Daftari';

  @override
  String get splashTagline => 'Your shop’s credit ledger';

  @override
  String get foundationReady => 'Your ledger starts here';

  @override
  String get foundationDescription =>
      'The foundation is ready. Your customers and transactions will appear here in a later phase.';

  @override
  String get loading => 'Loading';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String get emptyMessage => 'New items will appear here.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorMessage => 'Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get ok => 'OK';

  @override
  String get feedbackSuccessLabel => 'Success';

  @override
  String get feedbackErrorLabel => 'Error';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get optional => 'Optional';

  @override
  String get requiredField => 'Required';

  @override
  String get onboardingTitle1 => 'Record credit in seconds';

  @override
  String get onboardingDescription1 =>
      'Log any customer balance with one tap—no complexity, no lost paper.';

  @override
  String get onboardingTitle2 => 'Know every customer';

  @override
  String get onboardingDescription2 =>
      'Track customer balances, total credit, and payments clearly anytime.';

  @override
  String get onboardingTitle3 => 'Your data is safe';

  @override
  String get onboardingDescription3 =>
      'Works completely offline, with optional cloud backup whenever you choose.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get Started';

  @override
  String onboardingPageLabel(int page, int total, String title) {
    return 'Page $page of $total: $title';
  }

  @override
  String get onboardingQuickEntry => 'Quick entry';

  @override
  String get onboardingInstantPayment => 'Instant payment';

  @override
  String get onboardingSaved => 'Saved instantly';

  @override
  String get onboardingSeconds => 'In just 3 seconds';

  @override
  String get onboardingSampleCustomer => 'Customer: Emad Taha';

  @override
  String get onboardingSampleAmount => 'EGP 250';

  @override
  String get onboardingQuickAmount50 => '+50';

  @override
  String get onboardingQuickAmount100 => '+100';

  @override
  String get onboardingQuickAmount200 => '+200';

  @override
  String get onboardingQuickAmount500 => '+500';

  @override
  String get onboardingQuickSaveAction => 'Save to ledger';

  @override
  String get onboardingSummaryCreditLabel => 'Credit';

  @override
  String get onboardingSummaryCreditAmount => 'EGP 1,200';

  @override
  String get onboardingSummaryPaidLabel => 'Paid';

  @override
  String get onboardingSummaryPaidAmount => 'EGP 750';

  @override
  String get onboardingSummaryRemainingLabel => 'Remaining';

  @override
  String get onboardingSummaryRemainingAmount => 'EGP 450';

  @override
  String get onboardingDemoCustomer1Initial => 'M';

  @override
  String get onboardingDemoCustomer1Name => 'Mahmoud Salem';

  @override
  String get onboardingDemoCustomer1Balance => 'EGP 300';

  @override
  String get onboardingDemoCustomer2Initial => 'N';

  @override
  String get onboardingDemoCustomer2Name => 'Nadia Hassan';

  @override
  String get onboardingDemoCustomer2Status => 'Paid';

  @override
  String get onboardingDemoCustomer3Initial => 'K';

  @override
  String get onboardingDemoCustomer3Name => 'Karim Adel';

  @override
  String get onboardingDemoCustomer3Balance => 'EGP 150';

  @override
  String get onboardingOfflineBadge => 'Works offline';

  @override
  String get onboardingSecurityTitle => 'PIN & fingerprint lock';

  @override
  String get onboardingOptionalCloudBackup => 'Optional cloud backup';

  @override
  String get onboardingStorageError =>
      'Couldn\'t save your preference. Please try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsAppearanceCaption =>
      'The light paper theme is designed to suit traditional ledgers in sunlight.';

  @override
  String get settingsSeasonalIconTitle => 'Seasonal app icon';

  @override
  String get settingsSeasonalIconDescription =>
      'Use the Ramadan icon during the Ramadan season and return to the standard icon automatically.';

  @override
  String get settingsLanguageTitle => 'App language';

  @override
  String get settingsLanguageArabic => 'Arabic';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChange => 'Tap to change the language';

  @override
  String get settingsLanguagePickerTitle => 'Choose language';

  @override
  String get settingsLanguagePickerSubtitle =>
      'Choose the interface display language';

  @override
  String get settingsLanguageArabicDescription => 'Complete Arabic interface';

  @override
  String get settingsLanguageEnglishDescription => 'English user interface';

  @override
  String get settingsLanguageHint =>
      'You can always change the language later from Settings.';

  @override
  String get settingsLanguageBadgeArabic => 'ع';

  @override
  String get settingsLanguageBadgeEnglish => 'En';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsVersionLabel => 'App version';

  @override
  String get settingsVersionStable => 'Stable';

  @override
  String get settingsStorageError =>
      'Couldn\'t save your preference. Please try again.';

  @override
  String get customersTitle => 'Customers';

  @override
  String get customersHome => 'Home';

  @override
  String get customerNewTitle => 'New customer';

  @override
  String get customerEditTitle => 'Edit customer';

  @override
  String get customerDetailsTitle => 'Customer details';

  @override
  String get customerFormHeading => 'A new page in your ledger';

  @override
  String get customerFormDescription =>
      'Record customer details to keep their account organized.';

  @override
  String get customerImport => 'Import from contacts';

  @override
  String get customerImportDescription => 'Choose a contact to save time';

  @override
  String get customerName => 'Customer name';

  @override
  String get customerNameHint => 'Enter the customer name';

  @override
  String get customerPhone => 'Mobile number';

  @override
  String get customerPhoneHint => 'Enter the mobile number';

  @override
  String get customerNotes => 'Note or address';

  @override
  String get customerNotesHint => 'Add a note or address';

  @override
  String get customerSave => 'Save customer';

  @override
  String get customerBalance => 'Current outstanding balance';

  @override
  String get customerCall => 'Call';

  @override
  String get customerCallError => 'Could not open the phone app.';

  @override
  String get customerEdit => 'Edit customer';

  @override
  String get customerNotFound => 'Customer not found';

  @override
  String get customersSearch => 'Search by name or phone...';

  @override
  String get customersAll => 'All';

  @override
  String get customersOwes => 'Owes';

  @override
  String get customersSettled => 'Settled';

  @override
  String get customersAdd => 'New customer';

  @override
  String get customersAddFirst => 'Add first customer';

  @override
  String get customersEmptyBadge => 'Your notebook is still new';

  @override
  String get customersEmptyTitle => 'No customers yet';

  @override
  String get customersEmptyMessage =>
      'Add your first customer and start recording credit and payments easily.';

  @override
  String get customersNoResults => 'No customers match your search.';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchEmptyTitle => 'Search customers';

  @override
  String get searchEmptyMessage =>
      'Type a customer name or phone number to find their account.';

  @override
  String get searchNoResultsHint =>
      'Check the name or phone number and try again.';

  @override
  String get searchIllustrationLabel => 'Search illustration';

  @override
  String get searchNoResultsIllustrationLabel => 'No matching customers found';

  @override
  String get customersTotalDebt => 'Total debt';

  @override
  String customersCount(int count, int owing) {
    return '$count customers • $owing owe a balance';
  }

  @override
  String get customersSample1 => 'Mohamed Abdel Fattah';

  @override
  String get customersSample2 => 'Ahmed El Shenawy';

  @override
  String get customersSample3 => 'Sameh the grocer';

  @override
  String get customersSample4 => 'Hussein the carpenter';

  @override
  String get customersSample5 => 'Umm Karim';

  @override
  String get customersSample6 => 'Ibrahim the blacksmith';

  @override
  String get customersSample7 => 'Ali the plumber';

  @override
  String get customersComingSoon => 'Coming in the next task';

  @override
  String get customerErrorDatabase =>
      'Could not access customer data. Please try again.';

  @override
  String get customerErrorStorage =>
      'Could not access storage. Please try again.';

  @override
  String get customerErrorNetwork => 'Network error. Please try again.';

  @override
  String get customerErrorAuth => 'Authentication failed. Please try again.';

  @override
  String get customerErrorPicker =>
      'Could not open contacts. You can enter details manually.';

  @override
  String get customerErrorValidation =>
      'Enter a name and a valid Egyptian mobile number.';

  @override
  String get customerErrorDuplicateName =>
      'An active customer already has this name.';

  @override
  String get customerErrorUnexpected =>
      'Something went wrong. Please try again.';

  @override
  String get customersSort => 'Sort customers';

  @override
  String get customersSortName => 'Name';

  @override
  String get customersSortBalance => 'Highest balance';

  @override
  String get customersSortRecent => 'Recently added';

  @override
  String get customerDelete => 'Delete customer';

  @override
  String get customerDeleteMessage =>
      'Delete this customer? Their ledger history will be preserved.';

  @override
  String customerDeleteBalanceMessage(String balance) {
    return 'This customer has an outstanding balance of $balance. Delete them? Their ledger history will be preserved.';
  }

  @override
  String get customerCreatedTitle => 'Customer added';

  @override
  String get customerCreatedMessage =>
      'The customer has been saved to your ledger.';

  @override
  String get customerUpdatedTitle => 'Customer updated';

  @override
  String get customerUpdatedMessage =>
      'The customer\'s details have been updated.';

  @override
  String get customerDeletedTitle => 'Customer deleted';

  @override
  String get customerDeletedMessage =>
      'The customer has been removed from your active list while preserving their ledger history.';

  @override
  String get transactionNew => 'New transaction';

  @override
  String get transactionEdit => 'Edit transaction';

  @override
  String get transactionCredit => 'Owes (credit)';

  @override
  String get transactionPayment => 'Paid (payment)';

  @override
  String get transactionCustomer => 'Customer';

  @override
  String get transactionChooseCustomer => 'Choose customer';

  @override
  String get transactionChange => 'Change';

  @override
  String get transactionAmount => 'Amount to record';

  @override
  String get transactionQuickAmounts => 'Quick amounts';

  @override
  String get transactionDate => 'Transaction date';

  @override
  String get transactionNote => 'Note or item description (optional)';

  @override
  String get transactionSave => 'Save transaction';

  @override
  String get transactionMockNotice =>
      'Preview only — transactions are not saved.';

  @override
  String get transactionMockHistory =>
      'Sample history — not this customer\'s transactions';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String get transactionSampleCredit => 'Groceries';

  @override
  String get transactionSamplePayment => 'Cash payment';

  @override
  String get transactionBalance => 'Balance';

  @override
  String get transactionBackspace => 'Delete digit';

  @override
  String get transactionSaveError =>
      'Could not save the transaction. Check the customer and amount, then try again.';

  @override
  String get transactionDeleteError =>
      'Could not delete the transaction. Please try again.';

  @override
  String get transactionCustomerRequired => 'Choose a customer';

  @override
  String get transactionAmountRequired => 'Enter an amount greater than zero';

  @override
  String get transactionCreditAddedTitle => 'Credit recorded';

  @override
  String get transactionCreditAddedMessage =>
      'The credit entry has been saved to the ledger.';

  @override
  String get transactionPaymentAddedTitle => 'Payment recorded';

  @override
  String get transactionPaymentAddedMessage =>
      'The payment has been saved to the ledger.';

  @override
  String get transactionUpdatedTitle => 'Transaction updated';

  @override
  String get transactionUpdatedMessage =>
      'The transaction changes have been saved to the ledger.';

  @override
  String get transactionDeletedTitle => 'Transaction deleted';

  @override
  String get transactionDeletedMessage =>
      'The transaction has been removed while preserving its audit history.';

  @override
  String get transactionNotFound => 'Transaction not found.';

  @override
  String transactionCount(int count) {
    return '$count transactions';
  }

  @override
  String get transactionHistoryEmpty => 'No transactions yet.';

  @override
  String get transactionHistoryError =>
      'Could not load or change transactions. Please try again.';

  @override
  String get transactionBalanceUnavailable => 'Balance too large to display';

  @override
  String get transactionDeleteMessage =>
      'Delete this transaction? Its previous values will be retained in the audit history.';

  @override
  String transactionHistoryCount(int count) {
    return '$count sample transactions';
  }

  @override
  String get transactionCreditBadge => 'Credit';

  @override
  String get transactionPaymentBadge => 'Paid';

  @override
  String get transactionEditAction => 'Edit';

  @override
  String get transactionDeleteAction => 'Delete';

  @override
  String get transactionSampleCreditNote => 'Grocery purchase';

  @override
  String get transactionSamplePaymentNote => 'Cash received';

  @override
  String get dashboardTitle => 'Account ledger';

  @override
  String get dashboardSubtitle => 'Home';

  @override
  String get dashboardGreetingMorning => 'Good morning, boss,';

  @override
  String get dashboardGreetingAfternoon => 'Good afternoon, boss,';

  @override
  String get dashboardGreetingEvening => 'Good evening, boss,';

  @override
  String get dashboardTotalOwed => 'Total owed by customers';

  @override
  String dashboardDebtorCount(int count) {
    return '$count customers with an outstanding balance';
  }

  @override
  String get dashboardTodayCollections => 'Today\'s collections';

  @override
  String get dashboardRegisterTransaction => 'Record transaction';

  @override
  String get dashboardNewCustomer => 'New customer';

  @override
  String get dashboardTopDebtors => 'Top debtors';

  @override
  String get dashboardViewAll => 'View all';

  @override
  String get dashboardRecentActivity => 'Recent activity';

  @override
  String get dashboardUpdatedLive => 'Updated live';

  @override
  String dashboardActivityDate(String day, String time) {
    return '$day, $time';
  }

  @override
  String get dashboardTipTitle => 'Your ledger is organized and protected';

  @override
  String get dashboardTipMessage =>
      'Record every penny as it happens so your accounts and your customers\' rights are never lost.';

  @override
  String get statementTitle => 'Customer statement';

  @override
  String get statementLoadError =>
      'Could not load the statement. Please try again.';

  @override
  String get statementGenerateError =>
      'Could not prepare the statement image. Please try again.';

  @override
  String get statementShareError =>
      'Could not share the statement. Please try again.';

  @override
  String get statementGenerating => 'Preparing statement...';

  @override
  String get statementHandingOff => 'Opening share options...';

  @override
  String get statementShareHandedOffTitle => 'Statement handed off';

  @override
  String get statementShareHandedOffMessage =>
      'The statement image was handed off to the app you chose. Complete sending it there.';

  @override
  String get statementShareSheetOpened =>
      'Statement was handed off to the system share sheet.';

  @override
  String get statementShareCancelled => 'Sharing cancelled.';

  @override
  String get statementCopyError =>
      'Could not copy the statement. Please try again.';

  @override
  String get statementCopied => 'Statement copied';

  @override
  String get statementEmpty => 'No transactions in this period.';

  @override
  String get statementSettledHint => 'No outstanding balance';

  @override
  String get statementCreditBalanceHint => 'Credit in the customer\'s favor';

  @override
  String statementPeriodCredit(String amount) {
    return 'Period credit total: $amount';
  }

  @override
  String statementPeriodPayment(String amount) {
    return 'Period payment total: $amount';
  }

  @override
  String get statementPreviewTitle => 'Preview before sending';

  @override
  String get statementPreviewSubtitle =>
      'Review the entries before sharing with your customer.';

  @override
  String get statementMockNotice =>
      'Sample statement — not this customer\'s data. Filters, sharing, and copying are not available in this preview.';

  @override
  String statementGeneratedAt(String date, String time) {
    return 'Generated: $date • $time';
  }

  @override
  String get statementBalance => 'Total outstanding balance';

  @override
  String get statementBalanceHint => 'Please pay the balance or make a payment';

  @override
  String get statementRangeAll => 'All time';

  @override
  String get statementRangeLast30Days => 'Last 30 days';

  @override
  String get statementRangeThisMonth => 'This month';

  @override
  String get statementRangeCustom => 'Custom range';

  @override
  String get statementEntriesTitle => 'Account activity';

  @override
  String get statementFooter =>
      'Thank you for shopping with us. We\'re always happy to help.';

  @override
  String get statementWhatsApp => 'Send via WhatsApp';

  @override
  String get statementCopy => 'Copy text';

  @override
  String get statementShareHint =>
      'Shares statement images. Choose WhatsApp or another app, then send.';

  @override
  String get statementImageTitle => 'Account statement';

  @override
  String get statementImageShare => 'Share statement image';

  @override
  String get statementImageFooter => 'Statement generated by Daftari';

  @override
  String statementImagePage(int page, int total) {
    return '$page / $total';
  }

  @override
  String get statementShareWithCustomer => 'Share statement with customer';

  @override
  String get statementSampleCustomer => 'Mahmoud El Shenawy';

  @override
  String get statementSampleCredit1 => 'Sugar and a carton of oil';

  @override
  String get statementSampleCredit2 => '2 kg of cheese';

  @override
  String get statementSampleCredit3 => 'Household groceries';

  @override
  String get statementSamplePayment1 => 'Cash payment';

  @override
  String get statementSamplePayment2 => 'Cash wallet transfer';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authRegisterTitle => 'Create account';

  @override
  String get authForgotTitle => 'Reset password';

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String get authUpdateTitle => 'New password';

  @override
  String get authLoginHeading => 'Protect your data from loss';

  @override
  String get authLoginSubtitle =>
      'Link your local ledger to your account so customer balances and debts are never lost if your phone changes or is lost.';

  @override
  String get authRegisterHeading => 'Protect your data from loss';

  @override
  String get authRegisterSubtitle =>
      'Create your account to link your local ledger for optional secure backup and restore, even if your phone is lost.';

  @override
  String get authForgotHeading => 'Forgot your password?';

  @override
  String get authForgotSubtitle =>
      'Enter your email and we will send you a link to reset your password.';

  @override
  String get authVerifyHeading => 'Check your inbox';

  @override
  String authVerifySubtitle(String email) {
    return 'We sent a verification link to $email. Open it to activate your account.';
  }

  @override
  String get authVerifyGenericSubtitle =>
      'Open the verification link in your email to activate your account.';

  @override
  String get authUpdateHeading => 'Choose a new password';

  @override
  String get authUpdateSubtitle => 'Choose a new password for your account.';

  @override
  String get authSecureBadge => 'Secure encryption';

  @override
  String get authEmail => 'Email';

  @override
  String get authEmailHint => 'example@gmail.com';

  @override
  String get authPassword => 'Password';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authCreateAccount => 'Create a new account';

  @override
  String get authShopName => 'Shop / merchant name';

  @override
  String get authShopNameHint => 'e.g. Al-Amana Grocery or Abu Omar';

  @override
  String get authShopNameViewerHint => 'Shown on customer statements';

  @override
  String get authConfirmPassword => 'Confirm password';

  @override
  String get authRegisterAction => 'Create account and save ledger';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign in';

  @override
  String get authRegisterConsent =>
      'By creating an account, you agree to the terms of use and data protection policy. Your ledger data remains yours alone.';

  @override
  String get authOfflineNoteTitle => 'Your ledger always works offline';

  @override
  String get authOfflineNote =>
      'Signing in enables optional secure backup to help protect your ledger if your phone is stolen or damaged.';

  @override
  String get authContinueOffline => 'Continue with local ledger (later)';

  @override
  String get authContinueOfflineHint =>
      'You can keep using the ledger locally and back up later.';

  @override
  String get authLoginMockNotice =>
      'Preview only — sign-in isn\'t available yet.';

  @override
  String get authRegisterMockNotice =>
      'Preview only — account creation isn\'t available yet.';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authResetSentTitle => 'Check your email';

  @override
  String authResetSentMessage(String email) {
    return 'We sent a password reset link to $email.';
  }

  @override
  String get authBackToLogin => 'Back to sign in';

  @override
  String get authForgotMockNotice => 'Preview only — no email will be sent.';

  @override
  String get authResendVerification => 'Resend verification link';

  @override
  String get authResendSent => 'Verification link sent again.';

  @override
  String get authVerifiedAction => 'I\'ve verified my email';

  @override
  String get authVerifyMockNotice =>
      'Preview only — email verification isn\'t available yet.';

  @override
  String get authNewPassword => 'New password';

  @override
  String get authUpdatePasswordAction => 'Save password';

  @override
  String get authUpdateMockNotice =>
      'Preview only — password update isn\'t available yet.';

  @override
  String get authPasswordMismatch => 'Passwords do not match';

  @override
  String get authShopNameRequired => 'Enter a shop name';

  @override
  String get authLinkDialogTitle => 'Link this ledger to your account?';

  @override
  String get authLinkDialogMessage =>
      'This device\'s local ledger will be linked to your account. Nothing is uploaded yet, and your data stays on your device. Once linked, this device\'s ledger can only be used with this account.';

  @override
  String get authLinkDialogConfirm => 'Link ledger';

  @override
  String get authAccountTitle => 'Account';

  @override
  String get authAccountSignedOutTitle => 'Not signed in';

  @override
  String get authAccountSignedOutDescription =>
      'Link your ledger to an account so your data is never lost.';

  @override
  String get authAccountSignIn => 'Sign in';

  @override
  String get authAccountCreate => 'Create account';

  @override
  String get authAccountLinkedTitle => 'Ledger linked';

  @override
  String authAccountLinkedTo(String email) {
    return 'Linked to $email';
  }

  @override
  String get authAccountVerified => 'Verified';

  @override
  String get authAccountEmailUnverified => 'Email not verified';

  @override
  String get authAccountSignOut => 'Sign out';

  @override
  String get authAccountLocalOnly => 'Your data is stored on this device';

  @override
  String get authAccountMockNotice =>
      'Preview only — account is not connected yet.';

  @override
  String get authAccountSignOutMessage =>
      'Sign out? Your local ledger data will not be deleted.';

  @override
  String get authErrorAccountMismatch =>
      'This device\'s ledger is linked to another account. Sign in with the original account to continue.';

  @override
  String get authErrorAuth =>
      'Authentication failed. Check your email and password and try again.';

  @override
  String get authErrorNetwork =>
      'Could not connect. Check your internet connection and try again.';

  @override
  String get authErrorUnconfigured =>
      'Account sign-in is not configured in this build. Your ledger continues to work locally.';

  @override
  String get authErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get authPasswordUpdatedTitle => 'Password updated';

  @override
  String get authPasswordUpdated => 'Password updated successfully.';

  @override
  String get authResendSentTitle => 'Verification link sent';

  @override
  String get authEmailNotVerifiedYet =>
      'Your email is not verified yet. Open the link in your inbox and try again.';

  @override
  String get authSignedInTitle => 'Signed in';

  @override
  String get authSignedInSuccess => 'You are signed in to your account.';

  @override
  String get authSignedOutTitle => 'Signed out';

  @override
  String get authSignedOutSuccess =>
      'Signed out. Your local ledger data is safe on this device.';

  @override
  String get authLinkedSuccess => 'Ledger linked to your account.';

  @override
  String get backupSectionTitle => 'Cloud backup';

  @override
  String get backupSyncStatusTitle => 'Cloud sync status';

  @override
  String get backupStatusNeverBackedUp => 'Not backed up yet';

  @override
  String get backupStatusPending => 'Changes pending';

  @override
  String get backupStatusRunning => 'Backing up…';

  @override
  String get backupStatusFailed => 'Backup failed';

  @override
  String get backupStatusUpToDate => 'Connected & secure';

  @override
  String backupLastConfirmed(String day, String time) {
    return 'Last backup: $day, $time';
  }

  @override
  String get backupNeverConfirmed => 'No backup yet';

  @override
  String backupPendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes pending',
      one: '1 change pending',
      zero: 'No pending changes',
    );
    return '$_temp0';
  }

  @override
  String get backupFailedHint =>
      'The last attempt didn\'t finish. Your previous backup is safe.';

  @override
  String get backupFailedFirstHint =>
      'The backup attempt didn\'t finish. Your local ledger is safe on this device.';

  @override
  String get backupPreviewBanner =>
      'Preview — cloud backup is not connected yet.';

  @override
  String get backupAccountSignedOutTitle => 'Signed out';

  @override
  String get backupAccountSignedOutSubtitle =>
      'Sign in from Account settings to enable cloud backup.';

  @override
  String get backupNowAction => 'Back up now';

  @override
  String get backupNowTitle => 'Save an instant cloud copy';

  @override
  String get backupNowSubtitle => 'Secure all debts and payments now';

  @override
  String get backupManageTitle => 'Manage backup';

  @override
  String get backupManageSubtitle => 'Backup schedule and status';

  @override
  String get backupScreenTitle => 'Backup settings';

  @override
  String get backupActiveAccount => 'Active account';

  @override
  String get backupScheduleTitle => 'Backup schedule';

  @override
  String get backupScheduleDaily => 'Daily';

  @override
  String get backupScheduleWeekly => 'Weekly';

  @override
  String get backupScheduleMonthly => 'Monthly';

  @override
  String get backupScheduleCaption =>
      'Choose how often to back up automatically when Android allows.';

  @override
  String get backupMockNotice => 'Preview only — backup isn\'t available yet.';

  @override
  String get backupManualSuccessTitle => 'Backup complete';

  @override
  String get backupManualSuccessMessage =>
      'Your ledger changes have been backed up to the cloud.';

  @override
  String get backupManualNothingToUploadTitle => 'Nothing new to back up';

  @override
  String get backupManualNothingToUploadMessage =>
      'There are no new changes to upload right now.';

  @override
  String get backupManualAlreadyRunningTitle => 'Backup in progress';

  @override
  String get backupManualAlreadyRunningMessage =>
      'Another backup is already running. Wait for it to finish and try again.';

  @override
  String get backupManualOfflineMessage =>
      'Could not connect. Check your internet connection and try again.';

  @override
  String get backupManualEmailUnverifiedMessage =>
      'Verify your email address before backing up your ledger.';

  @override
  String get backupManualLedgerUnlinkedMessage =>
      'Link this ledger to your account before backing up.';

  @override
  String get backupManualAuthErrorMessage =>
      'Your account session could not be verified. Sign in again and try backing up.';

  @override
  String get backupRestoreAction => 'Restore cloud backup';

  @override
  String get backupInactiveDeviceHint =>
      'Another phone is now the active backup device for this account. Your local ledger remains available offline on this phone, or you can restore and transfer backup authority here.';

  @override
  String get restoreScreenTitle => 'Restore cloud backup';

  @override
  String get restoreCloudSnapshotTitle => 'Confirmed cloud backup';

  @override
  String restoreConfirmedAt(String day, String time) {
    return 'Confirmed backup: $day, $time';
  }

  @override
  String restoreCustomersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
      zero: '0 customers',
    );
    return '$_temp0';
  }

  @override
  String restoreTransactionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
      zero: '0 transactions',
    );
    return '$_temp0';
  }

  @override
  String restoreHistoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deleted or audit records',
      one: '1 deleted or audit record',
      zero: '0 deleted or audit records',
    );
    return '$_temp0';
  }

  @override
  String get restoreZeroRowsSnapshotNote =>
      'This confirmed backup contains an empty ledger (0 records).';

  @override
  String get restoreConsequenceTitle => 'What happens on this phone';

  @override
  String get restoreConsequenceTakeover =>
      'This phone will receive the confirmed cloud ledger and become the active backup phone for this account. The previous phone keeps its local ledger offline, but will no longer upload cloud backups.';

  @override
  String get restoreConsequenceSameDevice =>
      'This phone is already the active backup phone for this account. Restoring loads the confirmed cloud ledger onto this phone without changing backup device authority.';

  @override
  String get restorePreviousPhonePendingWarning =>
      'Any changes still pending upload on the previous phone are not included in this confirmed backup and remain available only on that phone.';

  @override
  String get restoreLocalEmptyTitle => 'This phone\'s ledger is empty';

  @override
  String get restoreLocalEmptyMessage =>
      'No local customers, transactions, or audit history exist on this phone.';

  @override
  String get restoreLocalPopulatedTitle =>
      'Existing local ledger on this phone';

  @override
  String get restoreLocalPopulatedWarning =>
      'Restoring will replace all local records on this phone with the confirmed cloud backup. A second confirmation will be required.';

  @override
  String get restoreAndTransferAction => 'Restore & transfer to this phone';

  @override
  String get restoreOnlyAction => 'Restore cloud backup';

  @override
  String get restoreConfirmTakeoverTitle =>
      'Confirm restore and device transfer?';

  @override
  String get restoreConfirmTakeoverMessage =>
      'You are about to restore the confirmed cloud backup to this phone and make this phone the active backup device for your account. Future cloud uploads from the previous phone will stop, and any changes still pending on the previous phone will remain available only there.';

  @override
  String get restoreConfirmTakeoverButton => 'Confirm restore & transfer';

  @override
  String get restoreConfirmSameDeviceTitle => 'Confirm cloud restore?';

  @override
  String get restoreConfirmSameDeviceMessage =>
      'You are about to restore the confirmed cloud backup onto this active phone. Only records included in the last server-confirmed backup will be restored.';

  @override
  String get restoreConfirmSameDeviceButton => 'Confirm restore';

  @override
  String get restoreReplacementConfirmTitle =>
      'Replace local ledger on this phone?';

  @override
  String get restoreReplacementConfirmMessage =>
      'This phone already contains local ledger records. Confirming will permanently replace this phone\'s local ledger with the confirmed cloud backup.';

  @override
  String get restoreReplacementLocalSummaryTitle =>
      'Local records to be replaced on this phone';

  @override
  String get restoreReplacementConfirmButton => 'Replace local ledger';

  @override
  String get restoreSignedOutTitle => 'Sign in to restore cloud backup';

  @override
  String get restoreSignedOutMessage =>
      'Sign in to your account from Account settings to check and restore your confirmed cloud backup.';

  @override
  String get restoreEmailUnverifiedTitle => 'Verify your email first';

  @override
  String get restoreEmailUnverifiedMessage =>
      'Verify your account email address before restoring a cloud backup.';

  @override
  String get restoreAccountMismatchTitle => 'Ledger linked to another account';

  @override
  String get restoreAccountMismatchMessage =>
      'This phone\'s local ledger is linked to another account and cannot be replaced by this account\'s backup. Sign in with the original account to use this ledger.';

  @override
  String get restoreOfflineTitle => 'No internet connection';

  @override
  String get restoreOfflineMessage =>
      'Connect to the internet to preview and restore your confirmed cloud backup. Your local ledger on this phone remains intact and available offline.';

  @override
  String get restoreMissingBackupTitle => 'No cloud backup found';

  @override
  String get restoreMissingBackupMessage =>
      'No confirmed cloud backup exists for this account yet. Back up your ledger from your active phone first, then try again.';

  @override
  String get restoreInterruptedTitle => 'Finish interrupted restore';

  @override
  String get restoreInterruptedMessage =>
      'A previous cloud restore and device transfer was interrupted before completion. Your existing local ledger is still intact. Resume to finish installing the confirmed backup safely.';

  @override
  String get restoreInterruptedUploadsBlockedNote =>
      'Cloud uploads on this phone remain paused until recovery completes.';

  @override
  String get restoreResumeAction => 'Resume restore';

  @override
  String get restoreCloudVersionChangedNotice =>
      'A newer cloud backup or device authority change was detected. Review the updated backup details and confirm again.';

  @override
  String get restoreLocalLedgerChangedNotice =>
      'Local ledger changes were recorded after your preview. Review the updated local counts and confirm replacement again.';

  @override
  String get restoreCompletedTitle => 'Cloud ledger restored';

  @override
  String get restoreCompletedTransferredMessage =>
      'The confirmed cloud ledger is now installed on this phone, and future cloud backups will upload from this phone.';

  @override
  String get restoreCompletedSameDeviceMessage =>
      'The confirmed cloud ledger is now installed on this phone.';

  @override
  String get restoreDoneAction => 'Back to backup settings';

  @override
  String get restoreFailedTitle => 'Restore failed';

  @override
  String get restoreFailedMessage =>
      'The cloud restore did not finish. Your local ledger was not partially changed. Please try again.';

  @override
  String get restoreAuthErrorMessage =>
      'Your account session could not be verified. Sign in again and try restoring.';

  @override
  String get restoreRefreshRequiredTitle => 'Confirmation required again';

  @override
  String get authAccountDeleteAction => 'Delete account';

  @override
  String get authAccountDeleteSubtitle =>
      'Permanently delete your cloud account and backups';

  @override
  String get authAccountDeletePendingSubtitle =>
      'Finish interrupted account deletion';

  @override
  String get authAccountDeletedTitle => 'Account deleted';

  @override
  String get authAccountDeletedKeptMessage =>
      'Your cloud account and backups have been permanently deleted. Your ledger remains on this phone for offline use.';

  @override
  String get authAccountDeletedErasedMessage =>
      'Your cloud account, cloud backups, and this phone\'s local ledger have been permanently deleted.';

  @override
  String get authAccountDeletedCloudOnlyMessage =>
      'Your cloud account and backups have been permanently deleted.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountCloudEffectTitle =>
      'What happens to your cloud account and backups';

  @override
  String get deleteAccountCloudBackupsEffect =>
      'Your Daftari account and all cloud backups linked to it are permanently deleted and cannot be recovered.';

  @override
  String get deleteAccountUnsyncedEffect =>
      'Unsynced local entries on this phone were never uploaded. Whether they stay or are erased depends on your local choice below.';

  @override
  String get deleteAccountOtherDataTitle =>
      'Other devices and shared statements';

  @override
  String get deleteAccountOtherDevicesEffect =>
      'Offline copies already saved on other phones are not remotely erased. They remain offline on those phones and can no longer sync with this deleted account.';

  @override
  String get deleteAccountSharedStatementsEffect =>
      'Statements you already shared with customers (such as via WhatsApp or exported images or text) remain with the recipients you shared them with.';

  @override
  String get deleteAccountLocalChoiceTitle =>
      'Choose what to do with this phone\'s ledger';

  @override
  String get deleteAccountLocalChoiceHint =>
      'Both options permanently delete your cloud account and cloud backups. Select one option before continuing.';

  @override
  String get deleteAccountKeepOptionTitle =>
      'Keep an offline copy on this phone';

  @override
  String get deleteAccountKeepOptionSubtitle =>
      'Keeps your customers, balances, credits, payments, edit history, and unsynced entries on this phone for offline use. Removes the cloud link so a future account must explicitly link it again.';

  @override
  String get deleteAccountEraseOptionTitle =>
      'Erase the ledger from this phone';

  @override
  String get deleteAccountEraseOptionSubtitle =>
      'Permanently erases all customers, transactions, and history from this phone once cloud deletion is confirmed.';

  @override
  String get deleteAccountAppLockPreservedNote =>
      'Your app lock PIN stays active to protect your retained offline copy.';

  @override
  String get deleteAccountLocalLedgerUntouchedNotice =>
      'This phone\'s local ledger is not linked to this account and will stay untouched.';

  @override
  String get deleteAccountPasswordSectionTitle => 'Verify your password';

  @override
  String get deleteAccountPasswordHint =>
      'Enter your current password to confirm account deletion.';

  @override
  String get deleteAccountActionButton => 'Delete account permanently';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account permanently?';

  @override
  String get deleteAccountConfirmKeepMessage =>
      'This permanently deletes your cloud account and all cloud backups. Your local ledger on this phone will stay as an offline copy.';

  @override
  String get deleteAccountConfirmEraseMessage =>
      'This permanently deletes your cloud account, all cloud backups, and erases the entire local ledger on this phone. This cannot be undone.';

  @override
  String get deleteAccountConfirmCloudOnlyMessage =>
      'This permanently deletes your cloud account and all cloud backups. The local ledger on this phone is not linked to this account and will stay untouched.';

  @override
  String get deleteAccountPendingTitle => 'Finish interrupted account deletion';

  @override
  String get deleteAccountPendingMessage =>
      'A previous account deletion request did not finish confirming. Your local ledger has not been modified yet. Retry to confirm and finish your selected choice.';

  @override
  String deleteAccountPendingRecordedChoice(String choice) {
    return 'Selected local option: $choice';
  }

  @override
  String get deleteAccountPendingRetryButton => 'Complete account deletion';

  @override
  String get deleteAccountPendingCancelButton => 'Cancel deletion request';

  @override
  String get deleteAccountErrorInvalidPassword =>
      'Incorrect password. Check your password and try again.';

  @override
  String get deleteAccountErrorBusy =>
      'A backup or restore is currently running. Wait for it to finish and try again.';

  @override
  String get deleteAccountErrorUnconfirmed =>
      'Could not confirm account deletion with the server. Your local data is untouched. Reconnect and retry to complete your selected choice.';

  @override
  String get deleteAccountUnavailableMessage =>
      'Sign in to a configured account to delete it.';

  @override
  String get settingsAboutAppTitle => 'About Daftari';

  @override
  String get settingsAboutAppSubtitle =>
      'App purpose, version, and support contact';

  @override
  String get settingsPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get settingsPrivacyPolicySubtitle =>
      'How Daftari handles, retains, and deletes your data';

  @override
  String get aboutTitle => 'About Daftari';

  @override
  String get aboutPurposeTitle => 'Why Daftari';

  @override
  String get aboutPurposeBody =>
      'Daftari is an offline-first digital credit ledger built for small shopkeepers to record customer credit and payments in seconds, track balances accurately, share clear account statements, and protect records on their phone—with optional cloud backup whenever they choose.';

  @override
  String get aboutDetailsTitle => 'App details';

  @override
  String get aboutInstalledVersion => 'Installed version';

  @override
  String get aboutSupportTitle => 'Support & contact';

  @override
  String get aboutSupportDescription =>
      'Need help, have feedback, or want to request account deletion? Contact us by email.';

  @override
  String get aboutEmailAction => 'Send email';

  @override
  String get aboutCopyEmailAction => 'Copy email';

  @override
  String get aboutEmailCopied => 'Email address copied to clipboard.';

  @override
  String aboutEmailLaunchError(String email) {
    return 'No email app is configured on this device. You can copy $email instead.';
  }

  @override
  String get aboutEmailSubject => 'Daftari Support';

  @override
  String get aboutLegalTitle => 'Privacy & data';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String privacyPolicyMeta(String version) {
    return 'Policy version $version • Readable offline';
  }

  @override
  String get privacyPolicyOverviewTitle => 'Offline-first commitment';

  @override
  String get privacyPolicyOverviewBody =>
      'Daftari works completely offline as a guest without creating an account. This policy explains what information Daftari actually handles on your phone and through optional services.';

  @override
  String get privacyPolicyLocalDataTitle => 'Local ledger & contact data';

  @override
  String get privacyPolicyLocalDataBullet1 =>
      'Customer names, phone numbers, notes or addresses, credit and payment entries, and append-only edit/delete audit logs are stored locally on your device in an SQLite database.';

  @override
  String get privacyPolicyLocalDataBullet2 =>
      'Contact access is optional and triggered only when you tap Import from contacts. Daftari reads only the single contact you pick and never scans or uploads your address book.';

  @override
  String get privacyPolicyLocalDataBullet3 =>
      'Language, theme, and optional PIN/biometric lock settings stay on your device. PIN credentials are stored using Android secure storage, and biometric checks are handled by your device\'s operating system.';

  @override
  String get privacyPolicyCloudTitle =>
      'Optional Supabase account & cloud backups';

  @override
  String get privacyPolicyCloudBullet1 =>
      'Creating an account (email address, password, and optional shop name) and backing up your ledger are optional.';

  @override
  String get privacyPolicyCloudBullet2 =>
      'When signed in and linked, Daftari uploads your customers, transactions, audit history, and device-link metadata to Supabase to support backup, restore, and device transfer.';

  @override
  String get privacyPolicyCloudBullet3 =>
      'Cloud records are scoped to your authenticated account using Row Level Security.';

  @override
  String get privacyPolicySharingTitle => 'Customer statement sharing';

  @override
  String get privacyPolicySharingBody =>
      'Customer statements are generated locally on your device. Daftari shares a statement via WhatsApp or your device\'s share sheet only when you explicitly choose to share it. Once shared, Daftari cannot control or recall copies held by recipients or messaging apps.';

  @override
  String get privacyPolicyCrashlyticsTitle =>
      'Crash reporting (Firebase Crashlytics)';

  @override
  String get privacyPolicyCrashlyticsBody =>
      'Release builds use Firebase Crashlytics to report unexpected errors and improve stability. Daftari\'s logger strips raw exception messages, stack traces, customer names, phone numbers, and ledger amounts before sending reports, while the Crashlytics SDK may collect standard device and crash diagnostics.';

  @override
  String get privacyPolicyShorebirdTitle => 'App updates (Shorebird)';

  @override
  String get privacyPolicyShorebirdBody =>
      'When Shorebird code push is enabled in a release build, the app may contact Shorebird update servers to check for and download Dart patches. Those requests include technical metadata needed to match a compatible patch (such as app ID, release version, platform, architecture, and IP address) and never include your ledger or customer records.';

  @override
  String get privacyPolicyRetentionTitle => 'Data retention';

  @override
  String get privacyPolicyRetentionBullet1 =>
      'Local data: Ledger records (including soft-deleted records and append-only audit logs kept for balance integrity) remain on your device until you erase them, choose to erase them during account deletion, clear app data, or uninstall the app.';

  @override
  String get privacyPolicyRetentionBullet2 =>
      'Cloud backups: Account and backup data in Supabase remain stored while your account is active. When in-app account deletion is confirmed, your Supabase account and cascaded cloud backup records are permanently deleted immediately.';

  @override
  String get privacyPolicyRetentionBullet3 =>
      'Interrupted deletion recovery: A non-personal confirmation hash (request ID and SHA-256 token hash with zero personal data) is retained for up to 24 hours solely to recover interrupted deletion responses.';

  @override
  String get privacyPolicyRetentionBullet4 =>
      'Crash diagnostics and email requests: Firebase Crashlytics diagnostics follow standard service handling, and email deletion requests are processed after verifying account ownership without promising unverified provider-side backup timelines.';

  @override
  String get privacyPolicyDeletionTitle => 'Account & data deletion';

  @override
  String get privacyPolicyDeletionBullet1 =>
      'In the app: Open Settings → Account → Delete account, verify your password, and choose either Keep an offline copy on this phone or Erase the ledger from this phone. Both options permanently delete your cloud account and cloud backups.';

  @override
  String get privacyPolicyDeletionBullet2 =>
      'By email (without reinstalling): Email teamdaftari@gmail.com to request account and cloud backup deletion. We verify your identity before acting on an email request.';

  @override
  String get privacyPolicyDeletionBullet3 =>
      'What remains outside our control: Offline copies already stored on other phones and statements you previously shared with customers stay on those devices or apps until removed there.';

  @override
  String get privacyPolicyContactTitle => 'Questions & support';

  @override
  String privacyPolicyContactBody(String email) {
    return 'For privacy questions or account deletion requests by email, contact us at $email.';
  }

  @override
  String get privacyPolicyDeletionEmailSubject =>
      'Daftari Account Deletion Request';

  @override
  String get settingsPrivacyAndSecurityTitle => 'Privacy & security';

  @override
  String get settingsRequestDeletionOnWeb => 'Request deletion on the web';

  @override
  String get settingsRequestDeletionOnWebSubtitle =>
      'Open the account deletion page in your browser';

  @override
  String get settingsContactSupportTitle => 'Contact support';

  @override
  String get settingsOpenSourceLicensesTitle => 'Open source licenses';

  @override
  String get settingsOpenSourceLicensesSubtitle =>
      'View third-party software licenses';

  @override
  String get supportEmailSubject => 'Daftari support';

  @override
  String get externalLinkOpenError =>
      'Couldn\'t open the link. You can copy it instead.';

  @override
  String get copyLinkAction => 'Copy link';

  @override
  String get linkCopied => 'Link copied to clipboard.';

  @override
  String get authSignUpPrivacyPrefix =>
      'By creating an account you agree to the ';

  @override
  String get authSignInPrivacyPrefix => 'By signing in you agree to the ';

  @override
  String get authPrivacyPolicyLink => 'Privacy Policy';
}
