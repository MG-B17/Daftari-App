import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @securityBrandCaption.
  ///
  /// In en, this message translates to:
  /// **'Daftari • Ledger protection'**
  String get securityBrandCaption;

  /// No description provided for @securityPinHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter 4 digits to continue'**
  String get securityPinHelper;

  /// No description provided for @securityClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get securityClearAll;

  /// No description provided for @securityPreview.
  ///
  /// In en, this message translates to:
  /// **'UI preview only — your app is not locked. Demo PIN: 1234.'**
  String get securityPreview;

  /// No description provided for @securityPin.
  ///
  /// In en, this message translates to:
  /// **'App PIN'**
  String get securityPin;

  /// No description provided for @securityPinDescription.
  ///
  /// In en, this message translates to:
  /// **'Protect your ledger with a 4-digit PIN'**
  String get securityPinDescription;

  /// No description provided for @securityChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get securityChangePin;

  /// No description provided for @securityBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get securityBiometrics;

  /// No description provided for @securityBiometricsDescription.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face recognition'**
  String get securityBiometricsDescription;

  /// No description provided for @securityAutoLock.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get securityAutoLock;

  /// No description provided for @securityImmediate.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get securityImmediate;

  /// No description provided for @securityOneMinute.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get securityOneMinute;

  /// No description provided for @securityFiveMinutes.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get securityFiveMinutes;

  /// No description provided for @securityUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get securityUnlockTitle;

  /// No description provided for @securityUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your customers and ledger private'**
  String get securityUnlockSubtitle;

  /// No description provided for @securitySetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your PIN'**
  String get securitySetupTitle;

  /// No description provided for @securitySetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a 4-digit PIN for your ledger'**
  String get securitySetupSubtitle;

  /// No description provided for @securityConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get securityConfirmTitle;

  /// No description provided for @securityConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get securityConfirmSubtitle;

  /// No description provided for @securityChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change your PIN'**
  String get securityChangeTitle;

  /// No description provided for @securityDisableTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off PIN'**
  String get securityDisableTitle;

  /// No description provided for @securityCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN to continue'**
  String get securityCurrentPin;

  /// No description provided for @securityResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your PIN'**
  String get securityResetTitle;

  /// No description provided for @securityPinError.
  ///
  /// In en, this message translates to:
  /// **'PIN did not match. Please try again.'**
  String get securityPinError;

  /// No description provided for @securityForgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get securityForgotPin;

  /// No description provided for @securityBiometricAction.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get securityBiometricAction;

  /// No description provided for @securityRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover access'**
  String get securityRecoveryTitle;

  /// No description provided for @securityRecoveryGuidance.
  ///
  /// In en, this message translates to:
  /// **'Recovery requires a device screen lock. Without one, reinstalling the app is the only way to reset access and may permanently remove your local ledger. No data has been changed.'**
  String get securityRecoveryGuidance;

  /// No description provided for @securityRecoveryPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview device-credential recovery? No OS authentication will run and no real PIN will be reset.'**
  String get securityRecoveryPreview;

  /// No description provided for @securityBiometricPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview biometric unlock? No OS authentication will run.'**
  String get securityBiometricPreview;

  /// No description provided for @securityComplete.
  ///
  /// In en, this message translates to:
  /// **'PIN updated'**
  String get securityComplete;

  /// No description provided for @securityCompleteDescription.
  ///
  /// In en, this message translates to:
  /// **'Your security settings have been saved.'**
  String get securityCompleteDescription;

  /// No description provided for @securityPinSetupSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN enabled'**
  String get securityPinSetupSuccessTitle;

  /// No description provided for @securityPinSetupSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your ledger is now protected with a 4-digit PIN.'**
  String get securityPinSetupSuccessMessage;

  /// No description provided for @securityPinChangedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your app PIN has been updated.'**
  String get securityPinChangedMessage;

  /// No description provided for @securityPinDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN turned off'**
  String get securityPinDisabledTitle;

  /// No description provided for @securityPinDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'App PIN protection has been removed.'**
  String get securityPinDisabledMessage;

  /// No description provided for @securityBiometricEnabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock enabled'**
  String get securityBiometricEnabledTitle;

  /// No description provided for @securityBiometricEnabledMessage.
  ///
  /// In en, this message translates to:
  /// **'You can now unlock Daftari with biometrics.'**
  String get securityBiometricEnabledMessage;

  /// No description provided for @securityStorageError.
  ///
  /// In en, this message translates to:
  /// **'Security data could not be read or saved safely. Access is locked. Restart the app and try again. Your ledger has not been deleted.'**
  String get securityStorageError;

  /// No description provided for @securityAuthUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Authentication was cancelled or unavailable. Please try again or use your app PIN.'**
  String get securityAuthUnavailable;

  /// No description provided for @securityCooldown.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} seconds.'**
  String securityCooldown(int seconds);

  /// No description provided for @securityDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get securityDone;

  /// No description provided for @securityDeleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get securityDeleteDigit;

  /// No description provided for @securityPinProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 4 PIN digits entered'**
  String securityPinProgress(int count);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Daftari'**
  String get appTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your shop’s credit ledger'**
  String get splashTagline;

  /// No description provided for @foundationReady.
  ///
  /// In en, this message translates to:
  /// **'Your ledger starts here'**
  String get foundationReady;

  /// No description provided for @foundationDescription.
  ///
  /// In en, this message translates to:
  /// **'The foundation is ready. Your customers and transactions will appear here in a later phase.'**
  String get foundationDescription;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyTitle;

  /// No description provided for @emptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New items will appear here.'**
  String get emptyMessage;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get errorMessage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @feedbackSuccessLabel.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get feedbackSuccessLabel;

  /// No description provided for @feedbackErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get feedbackErrorLabel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Record credit in seconds'**
  String get onboardingTitle1;

  /// No description provided for @onboardingDescription1.
  ///
  /// In en, this message translates to:
  /// **'Log any customer balance with one tap—no complexity, no lost paper.'**
  String get onboardingDescription1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Know every customer'**
  String get onboardingTitle2;

  /// No description provided for @onboardingDescription2.
  ///
  /// In en, this message translates to:
  /// **'Track customer balances, total credit, and payments clearly anytime.'**
  String get onboardingDescription2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Your data is safe'**
  String get onboardingTitle3;

  /// No description provided for @onboardingDescription3.
  ///
  /// In en, this message translates to:
  /// **'Works completely offline, with optional cloud backup whenever you choose.'**
  String get onboardingDescription3;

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

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get onboardingStart;

  /// No description provided for @onboardingPageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}: {title}'**
  String onboardingPageLabel(int page, int total, String title);

  /// No description provided for @onboardingQuickEntry.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get onboardingQuickEntry;

  /// No description provided for @onboardingInstantPayment.
  ///
  /// In en, this message translates to:
  /// **'Instant payment'**
  String get onboardingInstantPayment;

  /// No description provided for @onboardingSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved instantly'**
  String get onboardingSaved;

  /// No description provided for @onboardingSeconds.
  ///
  /// In en, this message translates to:
  /// **'In just 3 seconds'**
  String get onboardingSeconds;

  /// No description provided for @onboardingSampleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer: Emad Taha'**
  String get onboardingSampleCustomer;

  /// No description provided for @onboardingSampleAmount.
  ///
  /// In en, this message translates to:
  /// **'EGP 250'**
  String get onboardingSampleAmount;

  /// No description provided for @onboardingQuickAmount50.
  ///
  /// In en, this message translates to:
  /// **'+50'**
  String get onboardingQuickAmount50;

  /// No description provided for @onboardingQuickAmount100.
  ///
  /// In en, this message translates to:
  /// **'+100'**
  String get onboardingQuickAmount100;

  /// No description provided for @onboardingQuickAmount200.
  ///
  /// In en, this message translates to:
  /// **'+200'**
  String get onboardingQuickAmount200;

  /// No description provided for @onboardingQuickAmount500.
  ///
  /// In en, this message translates to:
  /// **'+500'**
  String get onboardingQuickAmount500;

  /// No description provided for @onboardingQuickSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save to ledger'**
  String get onboardingQuickSaveAction;

  /// No description provided for @onboardingSummaryCreditLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get onboardingSummaryCreditLabel;

  /// No description provided for @onboardingSummaryCreditAmount.
  ///
  /// In en, this message translates to:
  /// **'EGP 1,200'**
  String get onboardingSummaryCreditAmount;

  /// No description provided for @onboardingSummaryPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get onboardingSummaryPaidLabel;

  /// No description provided for @onboardingSummaryPaidAmount.
  ///
  /// In en, this message translates to:
  /// **'EGP 750'**
  String get onboardingSummaryPaidAmount;

  /// No description provided for @onboardingSummaryRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get onboardingSummaryRemainingLabel;

  /// No description provided for @onboardingSummaryRemainingAmount.
  ///
  /// In en, this message translates to:
  /// **'EGP 450'**
  String get onboardingSummaryRemainingAmount;

  /// No description provided for @onboardingDemoCustomer1Initial.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get onboardingDemoCustomer1Initial;

  /// No description provided for @onboardingDemoCustomer1Name.
  ///
  /// In en, this message translates to:
  /// **'Mahmoud Salem'**
  String get onboardingDemoCustomer1Name;

  /// No description provided for @onboardingDemoCustomer1Balance.
  ///
  /// In en, this message translates to:
  /// **'EGP 300'**
  String get onboardingDemoCustomer1Balance;

  /// No description provided for @onboardingDemoCustomer2Initial.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get onboardingDemoCustomer2Initial;

  /// No description provided for @onboardingDemoCustomer2Name.
  ///
  /// In en, this message translates to:
  /// **'Nadia Hassan'**
  String get onboardingDemoCustomer2Name;

  /// No description provided for @onboardingDemoCustomer2Status.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get onboardingDemoCustomer2Status;

  /// No description provided for @onboardingDemoCustomer3Initial.
  ///
  /// In en, this message translates to:
  /// **'K'**
  String get onboardingDemoCustomer3Initial;

  /// No description provided for @onboardingDemoCustomer3Name.
  ///
  /// In en, this message translates to:
  /// **'Karim Adel'**
  String get onboardingDemoCustomer3Name;

  /// No description provided for @onboardingDemoCustomer3Balance.
  ///
  /// In en, this message translates to:
  /// **'EGP 150'**
  String get onboardingDemoCustomer3Balance;

  /// No description provided for @onboardingOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get onboardingOfflineBadge;

  /// No description provided for @onboardingSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN & fingerprint lock'**
  String get onboardingSecurityTitle;

  /// No description provided for @onboardingOptionalCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Optional cloud backup'**
  String get onboardingOptionalCloudBackup;

  /// No description provided for @onboardingStorageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your preference. Please try again.'**
  String get onboardingStorageError;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsAppearanceCaption.
  ///
  /// In en, this message translates to:
  /// **'The light paper theme is designed to suit traditional ledgers in sunlight.'**
  String get settingsAppearanceCaption;

  /// No description provided for @settingsSeasonalIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Seasonal app icon'**
  String get settingsSeasonalIconTitle;

  /// No description provided for @settingsSeasonalIconDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the Ramadan icon during the Ramadan season and return to the standard icon automatically.'**
  String get settingsSeasonalIconDescription;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change the language'**
  String get settingsLanguageChange;

  /// No description provided for @settingsLanguagePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get settingsLanguagePickerTitle;

  /// No description provided for @settingsLanguagePickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the interface display language'**
  String get settingsLanguagePickerSubtitle;

  /// No description provided for @settingsLanguageArabicDescription.
  ///
  /// In en, this message translates to:
  /// **'Complete Arabic interface'**
  String get settingsLanguageArabicDescription;

  /// No description provided for @settingsLanguageEnglishDescription.
  ///
  /// In en, this message translates to:
  /// **'English user interface'**
  String get settingsLanguageEnglishDescription;

  /// No description provided for @settingsLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'You can always change the language later from Settings.'**
  String get settingsLanguageHint;

  /// No description provided for @settingsLanguageBadgeArabic.
  ///
  /// In en, this message translates to:
  /// **'ع'**
  String get settingsLanguageBadgeArabic;

  /// No description provided for @settingsLanguageBadgeEnglish.
  ///
  /// In en, this message translates to:
  /// **'En'**
  String get settingsLanguageBadgeEnglish;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutTitle;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsVersionLabel;

  /// No description provided for @settingsVersionStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get settingsVersionStable;

  /// No description provided for @settingsStorageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your preference. Please try again.'**
  String get settingsStorageError;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @customersHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get customersHome;

  /// No description provided for @customerNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerNewTitle;

  /// No description provided for @customerEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEditTitle;

  /// No description provided for @customerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer details'**
  String get customerDetailsTitle;

  /// No description provided for @customerFormHeading.
  ///
  /// In en, this message translates to:
  /// **'A new page in your ledger'**
  String get customerFormHeading;

  /// No description provided for @customerFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Record customer details to keep their account organized.'**
  String get customerFormDescription;

  /// No description provided for @customerImport.
  ///
  /// In en, this message translates to:
  /// **'Import from contacts'**
  String get customerImport;

  /// No description provided for @customerImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a contact to save time'**
  String get customerImportDescription;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @customerNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer name'**
  String get customerNameHint;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get customerPhone;

  /// No description provided for @customerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the mobile number'**
  String get customerPhoneHint;

  /// No description provided for @customerNotes.
  ///
  /// In en, this message translates to:
  /// **'Note or address'**
  String get customerNotes;

  /// No description provided for @customerNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note or address'**
  String get customerNotesHint;

  /// No description provided for @customerSave.
  ///
  /// In en, this message translates to:
  /// **'Save customer'**
  String get customerSave;

  /// No description provided for @customerBalance.
  ///
  /// In en, this message translates to:
  /// **'Current outstanding balance'**
  String get customerBalance;

  /// No description provided for @customerCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get customerCall;

  /// No description provided for @customerCallError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone app.'**
  String get customerCallError;

  /// No description provided for @customerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEdit;

  /// No description provided for @customerNotFound.
  ///
  /// In en, this message translates to:
  /// **'Customer not found'**
  String get customerNotFound;

  /// No description provided for @customersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone...'**
  String get customersSearch;

  /// No description provided for @customersAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get customersAll;

  /// No description provided for @customersOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes'**
  String get customersOwes;

  /// No description provided for @customersSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get customersSettled;

  /// No description provided for @customersAdd.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customersAdd;

  /// No description provided for @customersAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add first customer'**
  String get customersAddFirst;

  /// No description provided for @customersEmptyBadge.
  ///
  /// In en, this message translates to:
  /// **'Your notebook is still new'**
  String get customersEmptyBadge;

  /// No description provided for @customersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get customersEmptyTitle;

  /// No description provided for @customersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer and start recording credit and payments easily.'**
  String get customersEmptyMessage;

  /// No description provided for @customersNoResults.
  ///
  /// In en, this message translates to:
  /// **'No customers match your search.'**
  String get customersNoResults;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// No description provided for @searchEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Search customers'**
  String get searchEmptyTitle;

  /// No description provided for @searchEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a customer name or phone number to find their account.'**
  String get searchEmptyMessage;

  /// No description provided for @searchNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Check the name or phone number and try again.'**
  String get searchNoResultsHint;

  /// No description provided for @searchIllustrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Search illustration'**
  String get searchIllustrationLabel;

  /// No description provided for @searchNoResultsIllustrationLabel.
  ///
  /// In en, this message translates to:
  /// **'No matching customers found'**
  String get searchNoResultsIllustrationLabel;

  /// No description provided for @customersTotalDebt.
  ///
  /// In en, this message translates to:
  /// **'Total debt'**
  String get customersTotalDebt;

  /// No description provided for @customersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} customers • {owing} owe a balance'**
  String customersCount(int count, int owing);

  /// No description provided for @customersSample1.
  ///
  /// In en, this message translates to:
  /// **'Mohamed Abdel Fattah'**
  String get customersSample1;

  /// No description provided for @customersSample2.
  ///
  /// In en, this message translates to:
  /// **'Ahmed El Shenawy'**
  String get customersSample2;

  /// No description provided for @customersSample3.
  ///
  /// In en, this message translates to:
  /// **'Sameh the grocer'**
  String get customersSample3;

  /// No description provided for @customersSample4.
  ///
  /// In en, this message translates to:
  /// **'Hussein the carpenter'**
  String get customersSample4;

  /// No description provided for @customersSample5.
  ///
  /// In en, this message translates to:
  /// **'Umm Karim'**
  String get customersSample5;

  /// No description provided for @customersSample6.
  ///
  /// In en, this message translates to:
  /// **'Ibrahim the blacksmith'**
  String get customersSample6;

  /// No description provided for @customersSample7.
  ///
  /// In en, this message translates to:
  /// **'Ali the plumber'**
  String get customersSample7;

  /// No description provided for @customersComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming in the next task'**
  String get customersComingSoon;

  /// No description provided for @customerErrorDatabase.
  ///
  /// In en, this message translates to:
  /// **'Could not access customer data. Please try again.'**
  String get customerErrorDatabase;

  /// No description provided for @customerErrorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not access storage. Please try again.'**
  String get customerErrorStorage;

  /// No description provided for @customerErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please try again.'**
  String get customerErrorNetwork;

  /// No description provided for @customerErrorAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get customerErrorAuth;

  /// No description provided for @customerErrorPicker.
  ///
  /// In en, this message translates to:
  /// **'Could not open contacts. You can enter details manually.'**
  String get customerErrorPicker;

  /// No description provided for @customerErrorValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and a valid Egyptian mobile number.'**
  String get customerErrorValidation;

  /// No description provided for @customerErrorDuplicateName.
  ///
  /// In en, this message translates to:
  /// **'An active customer already has this name.'**
  String get customerErrorDuplicateName;

  /// No description provided for @customerErrorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get customerErrorUnexpected;

  /// No description provided for @customersSort.
  ///
  /// In en, this message translates to:
  /// **'Sort customers'**
  String get customersSort;

  /// No description provided for @customersSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customersSortName;

  /// No description provided for @customersSortBalance.
  ///
  /// In en, this message translates to:
  /// **'Highest balance'**
  String get customersSortBalance;

  /// No description provided for @customersSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get customersSortRecent;

  /// No description provided for @customerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete customer'**
  String get customerDelete;

  /// No description provided for @customerDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this customer? Their ledger history will be preserved.'**
  String get customerDeleteMessage;

  /// No description provided for @customerDeleteBalanceMessage.
  ///
  /// In en, this message translates to:
  /// **'This customer has an outstanding balance of {balance}. Delete them? Their ledger history will be preserved.'**
  String customerDeleteBalanceMessage(String balance);

  /// No description provided for @customerCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer added'**
  String get customerCreatedTitle;

  /// No description provided for @customerCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'The customer has been saved to your ledger.'**
  String get customerCreatedMessage;

  /// No description provided for @customerUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer updated'**
  String get customerUpdatedTitle;

  /// No description provided for @customerUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s details have been updated.'**
  String get customerUpdatedMessage;

  /// No description provided for @customerDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerDeletedTitle;

  /// No description provided for @customerDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'The customer has been removed from your active list while preserving their ledger history.'**
  String get customerDeletedMessage;

  /// No description provided for @transactionNew.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get transactionNew;

  /// No description provided for @transactionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get transactionEdit;

  /// No description provided for @transactionCredit.
  ///
  /// In en, this message translates to:
  /// **'Owes (credit)'**
  String get transactionCredit;

  /// No description provided for @transactionPayment.
  ///
  /// In en, this message translates to:
  /// **'Paid (payment)'**
  String get transactionPayment;

  /// No description provided for @transactionCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get transactionCustomer;

  /// No description provided for @transactionChooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose customer'**
  String get transactionChooseCustomer;

  /// No description provided for @transactionChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get transactionChange;

  /// No description provided for @transactionAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to record'**
  String get transactionAmount;

  /// No description provided for @transactionQuickAmounts.
  ///
  /// In en, this message translates to:
  /// **'Quick amounts'**
  String get transactionQuickAmounts;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Transaction date'**
  String get transactionDate;

  /// No description provided for @transactionNote.
  ///
  /// In en, this message translates to:
  /// **'Note or item description (optional)'**
  String get transactionNote;

  /// No description provided for @transactionSave.
  ///
  /// In en, this message translates to:
  /// **'Save transaction'**
  String get transactionSave;

  /// No description provided for @transactionMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — transactions are not saved.'**
  String get transactionMockNotice;

  /// No description provided for @transactionMockHistory.
  ///
  /// In en, this message translates to:
  /// **'Sample history — not this customer\'s transactions'**
  String get transactionMockHistory;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction history'**
  String get transactionHistory;

  /// No description provided for @transactionSampleCredit.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get transactionSampleCredit;

  /// No description provided for @transactionSamplePayment.
  ///
  /// In en, this message translates to:
  /// **'Cash payment'**
  String get transactionSamplePayment;

  /// No description provided for @transactionBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get transactionBalance;

  /// No description provided for @transactionBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get transactionBackspace;

  /// No description provided for @transactionSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the transaction. Check the customer and amount, then try again.'**
  String get transactionSaveError;

  /// No description provided for @transactionDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the transaction. Please try again.'**
  String get transactionDeleteError;

  /// No description provided for @transactionCustomerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer'**
  String get transactionCustomerRequired;

  /// No description provided for @transactionAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero'**
  String get transactionAmountRequired;

  /// No description provided for @transactionCreditAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Credit recorded'**
  String get transactionCreditAddedTitle;

  /// No description provided for @transactionCreditAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'The credit entry has been saved to the ledger.'**
  String get transactionCreditAddedMessage;

  /// No description provided for @transactionPaymentAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get transactionPaymentAddedTitle;

  /// No description provided for @transactionPaymentAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'The payment has been saved to the ledger.'**
  String get transactionPaymentAddedMessage;

  /// No description provided for @transactionUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated'**
  String get transactionUpdatedTitle;

  /// No description provided for @transactionUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'The transaction changes have been saved to the ledger.'**
  String get transactionUpdatedMessage;

  /// No description provided for @transactionDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeletedTitle;

  /// No description provided for @transactionDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'The transaction has been removed while preserving its audit history.'**
  String get transactionDeletedMessage;

  /// No description provided for @transactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found.'**
  String get transactionNotFound;

  /// No description provided for @transactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String transactionCount(int count);

  /// No description provided for @transactionHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get transactionHistoryEmpty;

  /// No description provided for @transactionHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Could not load or change transactions. Please try again.'**
  String get transactionHistoryError;

  /// No description provided for @transactionBalanceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Balance too large to display'**
  String get transactionBalanceUnavailable;

  /// No description provided for @transactionDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction? Its previous values will be retained in the audit history.'**
  String get transactionDeleteMessage;

  /// No description provided for @transactionHistoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sample transactions'**
  String transactionHistoryCount(int count);

  /// No description provided for @transactionCreditBadge.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get transactionCreditBadge;

  /// No description provided for @transactionPaymentBadge.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get transactionPaymentBadge;

  /// No description provided for @transactionEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get transactionEditAction;

  /// No description provided for @transactionDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get transactionDeleteAction;

  /// No description provided for @transactionSampleCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Grocery purchase'**
  String get transactionSampleCreditNote;

  /// No description provided for @transactionSamplePaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get transactionSamplePaymentNote;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Account ledger'**
  String get dashboardTitle;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, boss,'**
  String get dashboardGreetingMorning;

  /// No description provided for @dashboardGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, boss,'**
  String get dashboardGreetingAfternoon;

  /// No description provided for @dashboardGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, boss,'**
  String get dashboardGreetingEvening;

  /// No description provided for @dashboardTotalOwed.
  ///
  /// In en, this message translates to:
  /// **'Total owed by customers'**
  String get dashboardTotalOwed;

  /// No description provided for @dashboardDebtorCount.
  ///
  /// In en, this message translates to:
  /// **'{count} customers with an outstanding balance'**
  String dashboardDebtorCount(int count);

  /// No description provided for @dashboardTodayCollections.
  ///
  /// In en, this message translates to:
  /// **'Today\'s collections'**
  String get dashboardTodayCollections;

  /// No description provided for @dashboardRegisterTransaction.
  ///
  /// In en, this message translates to:
  /// **'Record transaction'**
  String get dashboardRegisterTransaction;

  /// No description provided for @dashboardNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get dashboardNewCustomer;

  /// No description provided for @dashboardTopDebtors.
  ///
  /// In en, this message translates to:
  /// **'Top debtors'**
  String get dashboardTopDebtors;

  /// No description provided for @dashboardViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get dashboardViewAll;

  /// No description provided for @dashboardRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get dashboardRecentActivity;

  /// No description provided for @dashboardUpdatedLive.
  ///
  /// In en, this message translates to:
  /// **'Updated live'**
  String get dashboardUpdatedLive;

  /// No description provided for @dashboardActivityDate.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String dashboardActivityDate(String day, String time);

  /// No description provided for @dashboardTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ledger is organized and protected'**
  String get dashboardTipTitle;

  /// No description provided for @dashboardTipMessage.
  ///
  /// In en, this message translates to:
  /// **'Record every penny as it happens so your accounts and your customers\' rights are never lost.'**
  String get dashboardTipMessage;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer statement'**
  String get statementTitle;

  /// No description provided for @statementLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the statement. Please try again.'**
  String get statementLoadError;

  /// No description provided for @statementGenerateError.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the statement image. Please try again.'**
  String get statementGenerateError;

  /// No description provided for @statementShareError.
  ///
  /// In en, this message translates to:
  /// **'Could not share the statement. Please try again.'**
  String get statementShareError;

  /// No description provided for @statementGenerating.
  ///
  /// In en, this message translates to:
  /// **'Preparing statement...'**
  String get statementGenerating;

  /// No description provided for @statementHandingOff.
  ///
  /// In en, this message translates to:
  /// **'Opening share options...'**
  String get statementHandingOff;

  /// No description provided for @statementShareHandedOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement handed off'**
  String get statementShareHandedOffTitle;

  /// No description provided for @statementShareHandedOffMessage.
  ///
  /// In en, this message translates to:
  /// **'The statement image was handed off to the app you chose. Complete sending it there.'**
  String get statementShareHandedOffMessage;

  /// No description provided for @statementShareSheetOpened.
  ///
  /// In en, this message translates to:
  /// **'Statement was handed off to the system share sheet.'**
  String get statementShareSheetOpened;

  /// No description provided for @statementShareCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sharing cancelled.'**
  String get statementShareCancelled;

  /// No description provided for @statementCopyError.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the statement. Please try again.'**
  String get statementCopyError;

  /// No description provided for @statementCopied.
  ///
  /// In en, this message translates to:
  /// **'Statement copied'**
  String get statementCopied;

  /// No description provided for @statementEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period.'**
  String get statementEmpty;

  /// No description provided for @statementSettledHint.
  ///
  /// In en, this message translates to:
  /// **'No outstanding balance'**
  String get statementSettledHint;

  /// No description provided for @statementCreditBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Credit in the customer\'s favor'**
  String get statementCreditBalanceHint;

  /// No description provided for @statementPeriodCredit.
  ///
  /// In en, this message translates to:
  /// **'Period credit total: {amount}'**
  String statementPeriodCredit(String amount);

  /// No description provided for @statementPeriodPayment.
  ///
  /// In en, this message translates to:
  /// **'Period payment total: {amount}'**
  String statementPeriodPayment(String amount);

  /// No description provided for @statementPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview before sending'**
  String get statementPreviewTitle;

  /// No description provided for @statementPreviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review the entries before sharing with your customer.'**
  String get statementPreviewSubtitle;

  /// No description provided for @statementMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Sample statement — not this customer\'s data. Filters, sharing, and copying are not available in this preview.'**
  String get statementMockNotice;

  /// No description provided for @statementGeneratedAt.
  ///
  /// In en, this message translates to:
  /// **'Generated: {date} • {time}'**
  String statementGeneratedAt(String date, String time);

  /// No description provided for @statementBalance.
  ///
  /// In en, this message translates to:
  /// **'Total outstanding balance'**
  String get statementBalance;

  /// No description provided for @statementBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Please pay the balance or make a payment'**
  String get statementBalanceHint;

  /// No description provided for @statementRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statementRangeAll;

  /// No description provided for @statementRangeLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get statementRangeLast30Days;

  /// No description provided for @statementRangeThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get statementRangeThisMonth;

  /// No description provided for @statementRangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get statementRangeCustom;

  /// No description provided for @statementEntriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Account activity'**
  String get statementEntriesTitle;

  /// No description provided for @statementFooter.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping with us. We\'re always happy to help.'**
  String get statementFooter;

  /// No description provided for @statementWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send via WhatsApp'**
  String get statementWhatsApp;

  /// No description provided for @statementCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get statementCopy;

  /// No description provided for @statementShareHint.
  ///
  /// In en, this message translates to:
  /// **'Shares statement images. Choose WhatsApp or another app, then send.'**
  String get statementShareHint;

  /// No description provided for @statementImageTitle.
  ///
  /// In en, this message translates to:
  /// **'Account statement'**
  String get statementImageTitle;

  /// No description provided for @statementImageShare.
  ///
  /// In en, this message translates to:
  /// **'Share statement image'**
  String get statementImageShare;

  /// No description provided for @statementImageFooter.
  ///
  /// In en, this message translates to:
  /// **'Statement generated by Daftari'**
  String get statementImageFooter;

  /// No description provided for @statementImagePage.
  ///
  /// In en, this message translates to:
  /// **'{page} / {total}'**
  String statementImagePage(int page, int total);

  /// No description provided for @statementShareWithCustomer.
  ///
  /// In en, this message translates to:
  /// **'Share statement with customer'**
  String get statementShareWithCustomer;

  /// No description provided for @statementSampleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Mahmoud El Shenawy'**
  String get statementSampleCustomer;

  /// No description provided for @statementSampleCredit1.
  ///
  /// In en, this message translates to:
  /// **'Sugar and a carton of oil'**
  String get statementSampleCredit1;

  /// No description provided for @statementSampleCredit2.
  ///
  /// In en, this message translates to:
  /// **'2 kg of cheese'**
  String get statementSampleCredit2;

  /// No description provided for @statementSampleCredit3.
  ///
  /// In en, this message translates to:
  /// **'Household groceries'**
  String get statementSampleCredit3;

  /// No description provided for @statementSamplePayment1.
  ///
  /// In en, this message translates to:
  /// **'Cash payment'**
  String get statementSamplePayment1;

  /// No description provided for @statementSamplePayment2.
  ///
  /// In en, this message translates to:
  /// **'Cash wallet transfer'**
  String get statementSamplePayment2;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authLoginTitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterTitle;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotTitle;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyTitle;

  /// No description provided for @authUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authUpdateTitle;

  /// No description provided for @authLoginHeading.
  ///
  /// In en, this message translates to:
  /// **'Protect your data from loss'**
  String get authLoginHeading;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link your local ledger to your account so customer balances and debts are never lost if your phone changes or is lost.'**
  String get authLoginSubtitle;

  /// No description provided for @authRegisterHeading.
  ///
  /// In en, this message translates to:
  /// **'Protect your data from loss'**
  String get authRegisterHeading;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account to link your local ledger for optional secure backup and restore, even if your phone is lost.'**
  String get authRegisterSubtitle;

  /// No description provided for @authForgotHeading.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgotHeading;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a link to reset your password.'**
  String get authForgotSubtitle;

  /// No description provided for @authVerifyHeading.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authVerifyHeading;

  /// No description provided for @authVerifySubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. Open it to activate your account.'**
  String authVerifySubtitle(String email);

  /// No description provided for @authVerifyGenericSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the verification link in your email to activate your account.'**
  String get authVerifyGenericSubtitle;

  /// No description provided for @authUpdateHeading.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get authUpdateHeading;

  /// No description provided for @authUpdateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for your account.'**
  String get authUpdateSubtitle;

  /// No description provided for @authSecureBadge.
  ///
  /// In en, this message translates to:
  /// **'Secure encryption'**
  String get authSecureBadge;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'example@gmail.com'**
  String get authEmailHint;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get authCreateAccount;

  /// No description provided for @authShopName.
  ///
  /// In en, this message translates to:
  /// **'Shop / merchant name'**
  String get authShopName;

  /// No description provided for @authShopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Al-Amana Grocery or Abu Omar'**
  String get authShopNameHint;

  /// No description provided for @authShopNameViewerHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on customer statements'**
  String get authShopNameViewerHint;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPassword;

  /// No description provided for @authRegisterAction.
  ///
  /// In en, this message translates to:
  /// **'Create account and save ledger'**
  String get authRegisterAction;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInLink;

  /// No description provided for @authRegisterConsent.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to the terms of use and data protection policy. Your ledger data remains yours alone.'**
  String get authRegisterConsent;

  /// No description provided for @authOfflineNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ledger always works offline'**
  String get authOfflineNoteTitle;

  /// No description provided for @authOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'Signing in enables optional secure backup to help protect your ledger if your phone is stolen or damaged.'**
  String get authOfflineNote;

  /// No description provided for @authContinueOffline.
  ///
  /// In en, this message translates to:
  /// **'Continue with local ledger (later)'**
  String get authContinueOffline;

  /// No description provided for @authContinueOfflineHint.
  ///
  /// In en, this message translates to:
  /// **'You can keep using the ledger locally and back up later.'**
  String get authContinueOfflineHint;

  /// No description provided for @authLoginMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — sign-in isn\'t available yet.'**
  String get authLoginMockNotice;

  /// No description provided for @authRegisterMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — account creation isn\'t available yet.'**
  String get authRegisterMockNotice;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authResetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get authResetSentTitle;

  /// No description provided for @authResetSentMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to {email}.'**
  String authResetSentMessage(String email);

  /// No description provided for @authBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToLogin;

  /// No description provided for @authForgotMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — no email will be sent.'**
  String get authForgotMockNotice;

  /// No description provided for @authResendVerification.
  ///
  /// In en, this message translates to:
  /// **'Resend verification link'**
  String get authResendVerification;

  /// No description provided for @authResendSent.
  ///
  /// In en, this message translates to:
  /// **'Verification link sent again.'**
  String get authResendSent;

  /// No description provided for @authVerifiedAction.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified my email'**
  String get authVerifiedAction;

  /// No description provided for @authVerifyMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — email verification isn\'t available yet.'**
  String get authVerifyMockNotice;

  /// No description provided for @authNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPassword;

  /// No description provided for @authUpdatePasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get authUpdatePasswordAction;

  /// No description provided for @authUpdateMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — password update isn\'t available yet.'**
  String get authUpdateMockNotice;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordMismatch;

  /// No description provided for @authShopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a shop name'**
  String get authShopNameRequired;

  /// No description provided for @authLinkDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Link this ledger to your account?'**
  String get authLinkDialogTitle;

  /// No description provided for @authLinkDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This device\'s local ledger will be linked to your account. Nothing is uploaded yet, and your data stays on your device. Once linked, this device\'s ledger can only be used with this account.'**
  String get authLinkDialogMessage;

  /// No description provided for @authLinkDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Link ledger'**
  String get authLinkDialogConfirm;

  /// No description provided for @authAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authAccountTitle;

  /// No description provided for @authAccountSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get authAccountSignedOutTitle;

  /// No description provided for @authAccountSignedOutDescription.
  ///
  /// In en, this message translates to:
  /// **'Link your ledger to an account so your data is never lost.'**
  String get authAccountSignedOutDescription;

  /// No description provided for @authAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authAccountSignIn;

  /// No description provided for @authAccountCreate.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authAccountCreate;

  /// No description provided for @authAccountLinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger linked'**
  String get authAccountLinkedTitle;

  /// No description provided for @authAccountLinkedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to {email}'**
  String authAccountLinkedTo(String email);

  /// No description provided for @authAccountVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get authAccountVerified;

  /// No description provided for @authAccountEmailUnverified.
  ///
  /// In en, this message translates to:
  /// **'Email not verified'**
  String get authAccountEmailUnverified;

  /// No description provided for @authAccountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authAccountSignOut;

  /// No description provided for @authAccountLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored on this device'**
  String get authAccountLocalOnly;

  /// No description provided for @authAccountMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — account is not connected yet.'**
  String get authAccountMockNotice;

  /// No description provided for @authAccountSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign out? Your local ledger data will not be deleted.'**
  String get authAccountSignOutMessage;

  /// No description provided for @authErrorAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'This device\'s ledger is linked to another account. Sign in with the original account to continue.'**
  String get authErrorAccountMismatch;

  /// No description provided for @authErrorAuth.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Check your email and password and try again.'**
  String get authErrorAuth;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your internet connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Account sign-in is not configured in this build. Your ledger continues to work locally.'**
  String get authErrorUnconfigured;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @authPasswordUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get authPasswordUpdatedTitle;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully.'**
  String get authPasswordUpdated;

  /// No description provided for @authResendSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification link sent'**
  String get authResendSentTitle;

  /// No description provided for @authEmailNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Your email is not verified yet. Open the link in your inbox and try again.'**
  String get authEmailNotVerifiedYet;

  /// No description provided for @authSignedInTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get authSignedInTitle;

  /// No description provided for @authSignedInSuccess.
  ///
  /// In en, this message translates to:
  /// **'You are signed in to your account.'**
  String get authSignedInSuccess;

  /// No description provided for @authSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get authSignedOutTitle;

  /// No description provided for @authSignedOutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Your local ledger data is safe on this device.'**
  String get authSignedOutSuccess;

  /// No description provided for @authLinkedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ledger linked to your account.'**
  String get authLinkedSuccess;

  /// No description provided for @backupSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get backupSectionTitle;

  /// No description provided for @backupSyncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync status'**
  String get backupSyncStatusTitle;

  /// No description provided for @backupStatusNeverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get backupStatusNeverBackedUp;

  /// No description provided for @backupStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Changes pending'**
  String get backupStatusPending;

  /// No description provided for @backupStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get backupStatusRunning;

  /// No description provided for @backupStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get backupStatusFailed;

  /// No description provided for @backupStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Connected & secure'**
  String get backupStatusUpToDate;

  /// No description provided for @backupLastConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {day}, {time}'**
  String backupLastConfirmed(String day, String time);

  /// No description provided for @backupNeverConfirmed.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupNeverConfirmed;

  /// No description provided for @backupPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pending changes} =1{1 change pending} other{{count} changes pending}}'**
  String backupPendingChanges(int count);

  /// No description provided for @backupFailedHint.
  ///
  /// In en, this message translates to:
  /// **'The last attempt didn\'t finish. Your previous backup is safe.'**
  String get backupFailedHint;

  /// No description provided for @backupFailedFirstHint.
  ///
  /// In en, this message translates to:
  /// **'The backup attempt didn\'t finish. Your local ledger is safe on this device.'**
  String get backupFailedFirstHint;

  /// No description provided for @backupPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Preview — cloud backup is not connected yet.'**
  String get backupPreviewBanner;

  /// No description provided for @backupAccountSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get backupAccountSignedOutTitle;

  /// No description provided for @backupAccountSignedOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in from Account settings to enable cloud backup.'**
  String get backupAccountSignedOutSubtitle;

  /// No description provided for @backupNowAction.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNowAction;

  /// No description provided for @backupNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Save an instant cloud copy'**
  String get backupNowTitle;

  /// No description provided for @backupNowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secure all debts and payments now'**
  String get backupNowSubtitle;

  /// No description provided for @backupManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Manage backup'**
  String get backupManageTitle;

  /// No description provided for @backupManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backup schedule and status'**
  String get backupManageSubtitle;

  /// No description provided for @backupScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup settings'**
  String get backupScreenTitle;

  /// No description provided for @backupActiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Active account'**
  String get backupActiveAccount;

  /// No description provided for @backupScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup schedule'**
  String get backupScheduleTitle;

  /// No description provided for @backupScheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get backupScheduleDaily;

  /// No description provided for @backupScheduleWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get backupScheduleWeekly;

  /// No description provided for @backupScheduleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get backupScheduleMonthly;

  /// No description provided for @backupScheduleCaption.
  ///
  /// In en, this message translates to:
  /// **'Choose how often to back up automatically when Android allows.'**
  String get backupScheduleCaption;

  /// No description provided for @backupMockNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only — backup isn\'t available yet.'**
  String get backupMockNotice;

  /// No description provided for @backupManualSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup complete'**
  String get backupManualSuccessTitle;

  /// No description provided for @backupManualSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Your ledger changes have been backed up to the cloud.'**
  String get backupManualSuccessMessage;

  /// No description provided for @backupManualNothingToUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to back up'**
  String get backupManualNothingToUploadTitle;

  /// No description provided for @backupManualNothingToUploadMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no new changes to upload right now.'**
  String get backupManualNothingToUploadMessage;

  /// No description provided for @backupManualAlreadyRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup in progress'**
  String get backupManualAlreadyRunningTitle;

  /// No description provided for @backupManualAlreadyRunningMessage.
  ///
  /// In en, this message translates to:
  /// **'Another backup is already running. Wait for it to finish and try again.'**
  String get backupManualAlreadyRunningMessage;

  /// No description provided for @backupManualOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not connect. Check your internet connection and try again.'**
  String get backupManualOfflineMessage;

  /// No description provided for @backupManualEmailUnverifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Verify your email address before backing up your ledger.'**
  String get backupManualEmailUnverifiedMessage;

  /// No description provided for @backupManualLedgerUnlinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'Link this ledger to your account before backing up.'**
  String get backupManualLedgerUnlinkedMessage;

  /// No description provided for @backupManualAuthErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account session could not be verified. Sign in again and try backing up.'**
  String get backupManualAuthErrorMessage;

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore cloud backup'**
  String get backupRestoreAction;

  /// No description provided for @backupInactiveDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Another phone is now the active backup device for this account. Your local ledger remains available offline on this phone, or you can restore and transfer backup authority here.'**
  String get backupInactiveDeviceHint;

  /// No description provided for @restoreScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore cloud backup'**
  String get restoreScreenTitle;

  /// No description provided for @restoreCloudSnapshotTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmed cloud backup'**
  String get restoreCloudSnapshotTitle;

  /// No description provided for @restoreConfirmedAt.
  ///
  /// In en, this message translates to:
  /// **'Confirmed backup: {day}, {time}'**
  String restoreConfirmedAt(String day, String time);

  /// No description provided for @restoreCustomersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 customers} =1{1 customer} other{{count} customers}}'**
  String restoreCustomersCount(int count);

  /// No description provided for @restoreTransactionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 transactions} =1{1 transaction} other{{count} transactions}}'**
  String restoreTransactionsCount(int count);

  /// No description provided for @restoreHistoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 deleted or audit records} =1{1 deleted or audit record} other{{count} deleted or audit records}}'**
  String restoreHistoryCount(int count);

  /// No description provided for @restoreZeroRowsSnapshotNote.
  ///
  /// In en, this message translates to:
  /// **'This confirmed backup contains an empty ledger (0 records).'**
  String get restoreZeroRowsSnapshotNote;

  /// No description provided for @restoreConsequenceTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens on this phone'**
  String get restoreConsequenceTitle;

  /// No description provided for @restoreConsequenceTakeover.
  ///
  /// In en, this message translates to:
  /// **'This phone will receive the confirmed cloud ledger and become the active backup phone for this account. The previous phone keeps its local ledger offline, but will no longer upload cloud backups.'**
  String get restoreConsequenceTakeover;

  /// No description provided for @restoreConsequenceSameDevice.
  ///
  /// In en, this message translates to:
  /// **'This phone is already the active backup phone for this account. Restoring loads the confirmed cloud ledger onto this phone without changing backup device authority.'**
  String get restoreConsequenceSameDevice;

  /// No description provided for @restorePreviousPhonePendingWarning.
  ///
  /// In en, this message translates to:
  /// **'Any changes still pending upload on the previous phone are not included in this confirmed backup and remain available only on that phone.'**
  String get restorePreviousPhonePendingWarning;

  /// No description provided for @restoreLocalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s ledger is empty'**
  String get restoreLocalEmptyTitle;

  /// No description provided for @restoreLocalEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No local customers, transactions, or audit history exist on this phone.'**
  String get restoreLocalEmptyMessage;

  /// No description provided for @restoreLocalPopulatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Existing local ledger on this phone'**
  String get restoreLocalPopulatedTitle;

  /// No description provided for @restoreLocalPopulatedWarning.
  ///
  /// In en, this message translates to:
  /// **'Restoring will replace all local records on this phone with the confirmed cloud backup. A second confirmation will be required.'**
  String get restoreLocalPopulatedWarning;

  /// No description provided for @restoreAndTransferAction.
  ///
  /// In en, this message translates to:
  /// **'Restore & transfer to this phone'**
  String get restoreAndTransferAction;

  /// No description provided for @restoreOnlyAction.
  ///
  /// In en, this message translates to:
  /// **'Restore cloud backup'**
  String get restoreOnlyAction;

  /// No description provided for @restoreConfirmTakeoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm restore and device transfer?'**
  String get restoreConfirmTakeoverTitle;

  /// No description provided for @restoreConfirmTakeoverMessage.
  ///
  /// In en, this message translates to:
  /// **'You are about to restore the confirmed cloud backup to this phone and make this phone the active backup device for your account. Future cloud uploads from the previous phone will stop, and any changes still pending on the previous phone will remain available only there.'**
  String get restoreConfirmTakeoverMessage;

  /// No description provided for @restoreConfirmTakeoverButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm restore & transfer'**
  String get restoreConfirmTakeoverButton;

  /// No description provided for @restoreConfirmSameDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm cloud restore?'**
  String get restoreConfirmSameDeviceTitle;

  /// No description provided for @restoreConfirmSameDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'You are about to restore the confirmed cloud backup onto this active phone. Only records included in the last server-confirmed backup will be restored.'**
  String get restoreConfirmSameDeviceMessage;

  /// No description provided for @restoreConfirmSameDeviceButton.
  ///
  /// In en, this message translates to:
  /// **'Confirm restore'**
  String get restoreConfirmSameDeviceButton;

  /// No description provided for @restoreReplacementConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace local ledger on this phone?'**
  String get restoreReplacementConfirmTitle;

  /// No description provided for @restoreReplacementConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This phone already contains local ledger records. Confirming will permanently replace this phone\'s local ledger with the confirmed cloud backup.'**
  String get restoreReplacementConfirmMessage;

  /// No description provided for @restoreReplacementLocalSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Local records to be replaced on this phone'**
  String get restoreReplacementLocalSummaryTitle;

  /// No description provided for @restoreReplacementConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Replace local ledger'**
  String get restoreReplacementConfirmButton;

  /// No description provided for @restoreSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to restore cloud backup'**
  String get restoreSignedOutTitle;

  /// No description provided for @restoreSignedOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account from Account settings to check and restore your confirmed cloud backup.'**
  String get restoreSignedOutMessage;

  /// No description provided for @restoreEmailUnverifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email first'**
  String get restoreEmailUnverifiedTitle;

  /// No description provided for @restoreEmailUnverifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Verify your account email address before restoring a cloud backup.'**
  String get restoreEmailUnverifiedMessage;

  /// No description provided for @restoreAccountMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Ledger linked to another account'**
  String get restoreAccountMismatchTitle;

  /// No description provided for @restoreAccountMismatchMessage.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s local ledger is linked to another account and cannot be replaced by this account\'s backup. Sign in with the original account to use this ledger.'**
  String get restoreAccountMismatchMessage;

  /// No description provided for @restoreOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get restoreOfflineTitle;

  /// No description provided for @restoreOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to preview and restore your confirmed cloud backup. Your local ledger on this phone remains intact and available offline.'**
  String get restoreOfflineMessage;

  /// No description provided for @restoreMissingBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'No cloud backup found'**
  String get restoreMissingBackupTitle;

  /// No description provided for @restoreMissingBackupMessage.
  ///
  /// In en, this message translates to:
  /// **'No confirmed cloud backup exists for this account yet. Back up your ledger from your active phone first, then try again.'**
  String get restoreMissingBackupMessage;

  /// No description provided for @restoreInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish interrupted restore'**
  String get restoreInterruptedTitle;

  /// No description provided for @restoreInterruptedMessage.
  ///
  /// In en, this message translates to:
  /// **'A previous cloud restore and device transfer was interrupted before completion. Your existing local ledger is still intact. Resume to finish installing the confirmed backup safely.'**
  String get restoreInterruptedMessage;

  /// No description provided for @restoreInterruptedUploadsBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'Cloud uploads on this phone remain paused until recovery completes.'**
  String get restoreInterruptedUploadsBlockedNote;

  /// No description provided for @restoreResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume restore'**
  String get restoreResumeAction;

  /// No description provided for @restoreCloudVersionChangedNotice.
  ///
  /// In en, this message translates to:
  /// **'A newer cloud backup or device authority change was detected. Review the updated backup details and confirm again.'**
  String get restoreCloudVersionChangedNotice;

  /// No description provided for @restoreLocalLedgerChangedNotice.
  ///
  /// In en, this message translates to:
  /// **'Local ledger changes were recorded after your preview. Review the updated local counts and confirm replacement again.'**
  String get restoreLocalLedgerChangedNotice;

  /// No description provided for @restoreCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud ledger restored'**
  String get restoreCompletedTitle;

  /// No description provided for @restoreCompletedTransferredMessage.
  ///
  /// In en, this message translates to:
  /// **'The confirmed cloud ledger is now installed on this phone, and future cloud backups will upload from this phone.'**
  String get restoreCompletedTransferredMessage;

  /// No description provided for @restoreCompletedSameDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'The confirmed cloud ledger is now installed on this phone.'**
  String get restoreCompletedSameDeviceMessage;

  /// No description provided for @restoreDoneAction.
  ///
  /// In en, this message translates to:
  /// **'Back to backup settings'**
  String get restoreDoneAction;

  /// No description provided for @restoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore failed'**
  String get restoreFailedTitle;

  /// No description provided for @restoreFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'The cloud restore did not finish. Your local ledger was not partially changed. Please try again.'**
  String get restoreFailedMessage;

  /// No description provided for @restoreAuthErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account session could not be verified. Sign in again and try restoring.'**
  String get restoreAuthErrorMessage;

  /// No description provided for @restoreRefreshRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmation required again'**
  String get restoreRefreshRequiredTitle;

  /// No description provided for @authAccountDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get authAccountDeleteAction;

  /// No description provided for @authAccountDeleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your cloud account and backups'**
  String get authAccountDeleteSubtitle;

  /// No description provided for @authAccountDeletePendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Finish interrupted account deletion'**
  String get authAccountDeletePendingSubtitle;

  /// No description provided for @authAccountDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get authAccountDeletedTitle;

  /// No description provided for @authAccountDeletedKeptMessage.
  ///
  /// In en, this message translates to:
  /// **'Your cloud account and backups have been permanently deleted. Your ledger remains on this phone for offline use.'**
  String get authAccountDeletedKeptMessage;

  /// No description provided for @authAccountDeletedErasedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your cloud account, cloud backups, and this phone\'s local ledger have been permanently deleted.'**
  String get authAccountDeletedErasedMessage;

  /// No description provided for @authAccountDeletedCloudOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your cloud account and backups have been permanently deleted.'**
  String get authAccountDeletedCloudOnlyMessage;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountCloudEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'What happens to your cloud account and backups'**
  String get deleteAccountCloudEffectTitle;

  /// No description provided for @deleteAccountCloudBackupsEffect.
  ///
  /// In en, this message translates to:
  /// **'Your Daftari account and all cloud backups linked to it are permanently deleted and cannot be recovered.'**
  String get deleteAccountCloudBackupsEffect;

  /// No description provided for @deleteAccountUnsyncedEffect.
  ///
  /// In en, this message translates to:
  /// **'Unsynced local entries on this phone were never uploaded. Whether they stay or are erased depends on your local choice below.'**
  String get deleteAccountUnsyncedEffect;

  /// No description provided for @deleteAccountOtherDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Other devices and shared statements'**
  String get deleteAccountOtherDataTitle;

  /// No description provided for @deleteAccountOtherDevicesEffect.
  ///
  /// In en, this message translates to:
  /// **'Offline copies already saved on other phones are not remotely erased. They remain offline on those phones and can no longer sync with this deleted account.'**
  String get deleteAccountOtherDevicesEffect;

  /// No description provided for @deleteAccountSharedStatementsEffect.
  ///
  /// In en, this message translates to:
  /// **'Statements you already shared with customers (such as via WhatsApp or exported images or text) remain with the recipients you shared them with.'**
  String get deleteAccountSharedStatementsEffect;

  /// No description provided for @deleteAccountLocalChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what to do with this phone\'s ledger'**
  String get deleteAccountLocalChoiceTitle;

  /// No description provided for @deleteAccountLocalChoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Both options permanently delete your cloud account and cloud backups. Select one option before continuing.'**
  String get deleteAccountLocalChoiceHint;

  /// No description provided for @deleteAccountKeepOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep an offline copy on this phone'**
  String get deleteAccountKeepOptionTitle;

  /// No description provided for @deleteAccountKeepOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keeps your customers, balances, credits, payments, edit history, and unsynced entries on this phone for offline use. Removes the cloud link so a future account must explicitly link it again.'**
  String get deleteAccountKeepOptionSubtitle;

  /// No description provided for @deleteAccountEraseOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase the ledger from this phone'**
  String get deleteAccountEraseOptionTitle;

  /// No description provided for @deleteAccountEraseOptionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently erases all customers, transactions, and history from this phone once cloud deletion is confirmed.'**
  String get deleteAccountEraseOptionSubtitle;

  /// No description provided for @deleteAccountAppLockPreservedNote.
  ///
  /// In en, this message translates to:
  /// **'Your app lock PIN stays active to protect your retained offline copy.'**
  String get deleteAccountAppLockPreservedNote;

  /// No description provided for @deleteAccountLocalLedgerUntouchedNotice.
  ///
  /// In en, this message translates to:
  /// **'This phone\'s local ledger is not linked to this account and will stay untouched.'**
  String get deleteAccountLocalLedgerUntouchedNotice;

  /// No description provided for @deleteAccountPasswordSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your password'**
  String get deleteAccountPasswordSectionTitle;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to confirm account deletion.'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountActionButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account permanently'**
  String get deleteAccountActionButton;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmKeepMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your cloud account and all cloud backups. Your local ledger on this phone will stay as an offline copy.'**
  String get deleteAccountConfirmKeepMessage;

  /// No description provided for @deleteAccountConfirmEraseMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your cloud account, all cloud backups, and erases the entire local ledger on this phone. This cannot be undone.'**
  String get deleteAccountConfirmEraseMessage;

  /// No description provided for @deleteAccountConfirmCloudOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your cloud account and all cloud backups. The local ledger on this phone is not linked to this account and will stay untouched.'**
  String get deleteAccountConfirmCloudOnlyMessage;

  /// No description provided for @deleteAccountPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish interrupted account deletion'**
  String get deleteAccountPendingTitle;

  /// No description provided for @deleteAccountPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'A previous account deletion request did not finish confirming. Your local ledger has not been modified yet. Retry to confirm and finish your selected choice.'**
  String get deleteAccountPendingMessage;

  /// No description provided for @deleteAccountPendingRecordedChoice.
  ///
  /// In en, this message translates to:
  /// **'Selected local option: {choice}'**
  String deleteAccountPendingRecordedChoice(String choice);

  /// No description provided for @deleteAccountPendingRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Complete account deletion'**
  String get deleteAccountPendingRetryButton;

  /// No description provided for @deleteAccountPendingCancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel deletion request'**
  String get deleteAccountPendingCancelButton;

  /// No description provided for @deleteAccountErrorInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Check your password and try again.'**
  String get deleteAccountErrorInvalidPassword;

  /// No description provided for @deleteAccountErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'A backup or restore is currently running. Wait for it to finish and try again.'**
  String get deleteAccountErrorBusy;

  /// No description provided for @deleteAccountErrorUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm account deletion with the server. Your local data is untouched. Reconnect and retry to complete your selected choice.'**
  String get deleteAccountErrorUnconfirmed;

  /// No description provided for @deleteAccountUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to a configured account to delete it.'**
  String get deleteAccountUnavailableMessage;

  /// No description provided for @settingsAboutAppTitle.
  ///
  /// In en, this message translates to:
  /// **'About Daftari'**
  String get settingsAboutAppTitle;

  /// No description provided for @settingsAboutAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App purpose, version, and support contact'**
  String get settingsAboutAppSubtitle;

  /// No description provided for @settingsPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicyTitle;

  /// No description provided for @settingsPrivacyPolicySubtitle.
  ///
  /// In en, this message translates to:
  /// **'How Daftari handles, retains, and deletes your data'**
  String get settingsPrivacyPolicySubtitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Daftari'**
  String get aboutTitle;

  /// No description provided for @aboutPurposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Why Daftari'**
  String get aboutPurposeTitle;

  /// No description provided for @aboutPurposeBody.
  ///
  /// In en, this message translates to:
  /// **'Daftari is an offline-first digital credit ledger built for small shopkeepers to record customer credit and payments in seconds, track balances accurately, share clear account statements, and protect records on their phone—with optional cloud backup whenever they choose.'**
  String get aboutPurposeBody;

  /// No description provided for @aboutDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'App details'**
  String get aboutDetailsTitle;

  /// No description provided for @aboutInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version'**
  String get aboutInstalledVersion;

  /// No description provided for @aboutSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support & contact'**
  String get aboutSupportTitle;

  /// No description provided for @aboutSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'Need help, have feedback, or want to request account deletion? Contact us by email.'**
  String get aboutSupportDescription;

  /// No description provided for @aboutEmailAction.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get aboutEmailAction;

  /// No description provided for @aboutCopyEmailAction.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get aboutCopyEmailAction;

  /// No description provided for @aboutEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email address copied to clipboard.'**
  String get aboutEmailCopied;

  /// No description provided for @aboutEmailLaunchError.
  ///
  /// In en, this message translates to:
  /// **'No email app is configured on this device. You can copy {email} instead.'**
  String aboutEmailLaunchError(String email);

  /// No description provided for @aboutEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Daftari Support'**
  String get aboutEmailSubject;

  /// No description provided for @aboutLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get aboutLegalTitle;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicyMeta.
  ///
  /// In en, this message translates to:
  /// **'Policy version {version} • Readable offline'**
  String privacyPolicyMeta(String version);

  /// No description provided for @privacyPolicyOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline-first commitment'**
  String get privacyPolicyOverviewTitle;

  /// No description provided for @privacyPolicyOverviewBody.
  ///
  /// In en, this message translates to:
  /// **'Daftari works completely offline as a guest without creating an account. This policy explains what information Daftari actually handles on your phone and through optional services.'**
  String get privacyPolicyOverviewBody;

  /// No description provided for @privacyPolicyLocalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Local ledger & contact data'**
  String get privacyPolicyLocalDataTitle;

  /// No description provided for @privacyPolicyLocalDataBullet1.
  ///
  /// In en, this message translates to:
  /// **'Customer names, phone numbers, notes or addresses, credit and payment entries, and append-only edit/delete audit logs are stored locally on your device in an SQLite database.'**
  String get privacyPolicyLocalDataBullet1;

  /// No description provided for @privacyPolicyLocalDataBullet2.
  ///
  /// In en, this message translates to:
  /// **'Contact access is optional and triggered only when you tap Import from contacts. Daftari reads only the single contact you pick and never scans or uploads your address book.'**
  String get privacyPolicyLocalDataBullet2;

  /// No description provided for @privacyPolicyLocalDataBullet3.
  ///
  /// In en, this message translates to:
  /// **'Language, theme, and optional PIN/biometric lock settings stay on your device. PIN credentials are stored using Android secure storage, and biometric checks are handled by your device\'s operating system.'**
  String get privacyPolicyLocalDataBullet3;

  /// No description provided for @privacyPolicyCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Optional Supabase account & cloud backups'**
  String get privacyPolicyCloudTitle;

  /// No description provided for @privacyPolicyCloudBullet1.
  ///
  /// In en, this message translates to:
  /// **'Creating an account (email address, password, and optional shop name) and backing up your ledger are optional.'**
  String get privacyPolicyCloudBullet1;

  /// No description provided for @privacyPolicyCloudBullet2.
  ///
  /// In en, this message translates to:
  /// **'When signed in and linked, Daftari uploads your customers, transactions, audit history, and device-link metadata to Supabase to support backup, restore, and device transfer.'**
  String get privacyPolicyCloudBullet2;

  /// No description provided for @privacyPolicyCloudBullet3.
  ///
  /// In en, this message translates to:
  /// **'Cloud records are scoped to your authenticated account using Row Level Security.'**
  String get privacyPolicyCloudBullet3;

  /// No description provided for @privacyPolicySharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer statement sharing'**
  String get privacyPolicySharingTitle;

  /// No description provided for @privacyPolicySharingBody.
  ///
  /// In en, this message translates to:
  /// **'Customer statements are generated locally on your device. Daftari shares a statement via WhatsApp or your device\'s share sheet only when you explicitly choose to share it. Once shared, Daftari cannot control or recall copies held by recipients or messaging apps.'**
  String get privacyPolicySharingBody;

  /// No description provided for @privacyPolicyCrashlyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Crash reporting (Firebase Crashlytics)'**
  String get privacyPolicyCrashlyticsTitle;

  /// No description provided for @privacyPolicyCrashlyticsBody.
  ///
  /// In en, this message translates to:
  /// **'Release builds use Firebase Crashlytics to report unexpected errors and improve stability. Daftari\'s logger strips raw exception messages, stack traces, customer names, phone numbers, and ledger amounts before sending reports, while the Crashlytics SDK may collect standard device and crash diagnostics.'**
  String get privacyPolicyCrashlyticsBody;

  /// No description provided for @privacyPolicyShorebirdTitle.
  ///
  /// In en, this message translates to:
  /// **'App updates (Shorebird)'**
  String get privacyPolicyShorebirdTitle;

  /// No description provided for @privacyPolicyShorebirdBody.
  ///
  /// In en, this message translates to:
  /// **'When Shorebird code push is enabled in a release build, the app may contact Shorebird update servers to check for and download Dart patches. Those requests include technical metadata needed to match a compatible patch (such as app ID, release version, platform, architecture, and IP address) and never include your ledger or customer records.'**
  String get privacyPolicyShorebirdBody;

  /// No description provided for @privacyPolicyRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Data retention'**
  String get privacyPolicyRetentionTitle;

  /// No description provided for @privacyPolicyRetentionBullet1.
  ///
  /// In en, this message translates to:
  /// **'Local data: Ledger records (including soft-deleted records and append-only audit logs kept for balance integrity) remain on your device until you erase them, choose to erase them during account deletion, clear app data, or uninstall the app.'**
  String get privacyPolicyRetentionBullet1;

  /// No description provided for @privacyPolicyRetentionBullet2.
  ///
  /// In en, this message translates to:
  /// **'Cloud backups: Account and backup data in Supabase remain stored while your account is active. When in-app account deletion is confirmed, your Supabase account and cascaded cloud backup records are permanently deleted immediately.'**
  String get privacyPolicyRetentionBullet2;

  /// No description provided for @privacyPolicyRetentionBullet3.
  ///
  /// In en, this message translates to:
  /// **'Interrupted deletion recovery: A non-personal confirmation hash (request ID and SHA-256 token hash with zero personal data) is retained for up to 24 hours solely to recover interrupted deletion responses.'**
  String get privacyPolicyRetentionBullet3;

  /// No description provided for @privacyPolicyRetentionBullet4.
  ///
  /// In en, this message translates to:
  /// **'Crash diagnostics and email requests: Firebase Crashlytics diagnostics follow standard service handling, and email deletion requests are processed after verifying account ownership without promising unverified provider-side backup timelines.'**
  String get privacyPolicyRetentionBullet4;

  /// No description provided for @privacyPolicyDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account & data deletion'**
  String get privacyPolicyDeletionTitle;

  /// No description provided for @privacyPolicyDeletionBullet1.
  ///
  /// In en, this message translates to:
  /// **'In the app: Open Settings → Account → Delete account, verify your password, and choose either Keep an offline copy on this phone or Erase the ledger from this phone. Both options permanently delete your cloud account and cloud backups.'**
  String get privacyPolicyDeletionBullet1;

  /// No description provided for @privacyPolicyDeletionBullet2.
  ///
  /// In en, this message translates to:
  /// **'By email (without reinstalling): Email teamdaftari@gmail.com to request account and cloud backup deletion. We verify your identity before acting on an email request.'**
  String get privacyPolicyDeletionBullet2;

  /// No description provided for @privacyPolicyDeletionBullet3.
  ///
  /// In en, this message translates to:
  /// **'What remains outside our control: Offline copies already stored on other phones and statements you previously shared with customers stay on those devices or apps until removed there.'**
  String get privacyPolicyDeletionBullet3;

  /// No description provided for @privacyPolicyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions & support'**
  String get privacyPolicyContactTitle;

  /// No description provided for @privacyPolicyContactBody.
  ///
  /// In en, this message translates to:
  /// **'For privacy questions or account deletion requests by email, contact us at {email}.'**
  String privacyPolicyContactBody(String email);

  /// No description provided for @privacyPolicyDeletionEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Daftari Account Deletion Request'**
  String get privacyPolicyDeletionEmailSubject;

  /// No description provided for @settingsPrivacyAndSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get settingsPrivacyAndSecurityTitle;

  /// No description provided for @settingsRequestDeletionOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Request deletion on the web'**
  String get settingsRequestDeletionOnWeb;

  /// No description provided for @settingsRequestDeletionOnWebSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the account deletion page in your browser'**
  String get settingsRequestDeletionOnWebSubtitle;

  /// No description provided for @settingsContactSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsContactSupportTitle;

  /// No description provided for @settingsOpenSourceLicensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get settingsOpenSourceLicensesTitle;

  /// No description provided for @settingsOpenSourceLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View third-party software licenses'**
  String get settingsOpenSourceLicensesSubtitle;

  /// No description provided for @supportEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Daftari support'**
  String get supportEmailSubject;

  /// No description provided for @externalLinkOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link. You can copy it instead.'**
  String get externalLinkOpenError;

  /// No description provided for @copyLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLinkAction;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard.'**
  String get linkCopied;

  /// No description provided for @authSignUpPrivacyPrefix.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to the '**
  String get authSignUpPrivacyPrefix;

  /// No description provided for @authSignInPrivacyPrefix.
  ///
  /// In en, this message translates to:
  /// **'By signing in you agree to the '**
  String get authSignInPrivacyPrefix;

  /// No description provided for @authPrivacyPolicyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get authPrivacyPolicyLink;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
