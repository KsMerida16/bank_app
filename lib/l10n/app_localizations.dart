import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @userLabel.
  ///
  /// In en, this message translates to:
  /// **'Usuario'**
  String get userLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @signInCta.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInCta;

  /// No description provided for @newUser.
  ///
  /// In en, this message translates to:
  /// **'I\'m a new user.'**
  String get newUser;

  /// No description provided for @newUserLink.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get newUserLink;

  /// No description provided for @backTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// No description provided for @errors_required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errors_required;

  /// No description provided for @errors_invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errors_invalidEmail;

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get welcomeUser;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactions;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @monetary.
  ///
  /// In en, this message translates to:
  /// **'Monetary'**
  String get monetary;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @loan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get loan;

  /// No description provided for @topup.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get topup;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @myCards.
  ///
  /// In en, this message translates to:
  /// **'My Cards'**
  String get myCards;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainment;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @transaction.
  ///
  /// In en, this message translates to:
  /// **'transaction'**
  String get transaction;

  /// No description provided for @grocery.
  ///
  /// In en, this message translates to:
  /// **'Grocery'**
  String get grocery;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @noBackPage.
  ///
  /// In en, this message translates to:
  /// **'There\'s no back page'**
  String get noBackPage;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @sure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure to close session?'**
  String get sure;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed session'**
  String get closed;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @contactus.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactus;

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

  /// No description provided for @privatePolicy.
  ///
  /// In en, this message translates to:
  /// **'Private Policy'**
  String get privatePolicy;

  /// No description provided for @biometric.
  ///
  /// In en, this message translates to:
  /// **'Biometric'**
  String get biometric;

  /// No description provided for @biometricEnable.
  ///
  /// In en, this message translates to:
  /// **'Biometric Enabled'**
  String get biometricEnable;

  /// No description provided for @biometricDisabled.
  ///
  /// In en, this message translates to:
  /// **'Biometric Disabled'**
  String get biometricDisabled;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettings;

  /// No description provided for @profilePage.
  ///
  /// In en, this message translates to:
  /// **'Profile Page'**
  String get profilePage;

  /// No description provided for @contactPage.
  ///
  /// In en, this message translates to:
  /// **'Contact Page'**
  String get contactPage;

  /// No description provided for @searchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Search language'**
  String get searchLanguage;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @thirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third Party'**
  String get thirdParty;

  /// No description provided for @ach.
  ///
  /// In en, this message translates to:
  /// **'ACH'**
  String get ach;

  /// No description provided for @international.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get international;

  /// No description provided for @originAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get originAccount;

  /// No description provided for @checkingAccount.
  ///
  /// In en, this message translates to:
  /// **'Checking Account'**
  String get checkingAccount;

  /// No description provided for @savingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Savings Account'**
  String get savingsAccount;

  /// No description provided for @destContact.
  ///
  /// In en, this message translates to:
  /// **'Select Contact'**
  String get destContact;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter Amount'**
  String get enterAmount;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @optionalNote.
  ///
  /// In en, this message translates to:
  /// **'Optional Note'**
  String get optionalNote;

  /// No description provided for @selectBank.
  ///
  /// In en, this message translates to:
  /// **'Select Bank'**
  String get selectBank;

  /// No description provided for @accountNumber.
  ///
  /// In en, this message translates to:
  /// **'Account Number'**
  String get accountNumber;

  /// No description provided for @enterAccount.
  ///
  /// In en, this message translates to:
  /// **'Enter Account Number'**
  String get enterAccount;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @swiftCode.
  ///
  /// In en, this message translates to:
  /// **'SWIFT Code'**
  String get swiftCode;

  /// No description provided for @enterSwift.
  ///
  /// In en, this message translates to:
  /// **'Enter SWIFT code'**
  String get enterSwift;

  /// No description provided for @transferCta.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferCta;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @welcomeUserMale.
  ///
  /// In en, this message translates to:
  /// **'Hello, Mr. {name}!'**
  String welcomeUserMale(Object name);

  /// No description provided for @welcomeUserFemale.
  ///
  /// In en, this message translates to:
  /// **'Hello, Ms. {name}!'**
  String welcomeUserFemale(Object name);

  /// No description provided for @unitedStates.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get unitedStates;

  /// No description provided for @spain.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get spain;

  /// No description provided for @canada.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get canada;

  /// No description provided for @receiveHint.
  ///
  /// In en, this message translates to:
  /// **'Share these details to receive a transfer.'**
  String get receiveHint;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Account number copied'**
  String get copied;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'You have no accounts available.'**
  String get noAccounts;

  /// No description provided for @sendTransfer.
  ///
  /// In en, this message translates to:
  /// **'Send transfer'**
  String get sendTransfer;

  /// No description provided for @transferDone.
  ///
  /// In en, this message translates to:
  /// **'Transfer completed'**
  String get transferDone;

  /// No description provided for @invalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get invalidAmount;

  /// No description provided for @invalidAccount.
  ///
  /// In en, this message translates to:
  /// **'Enter the destination account number'**
  String get invalidAccount;

  /// No description provided for @feeInfo.
  ///
  /// In en, this message translates to:
  /// **'Fee: 1% on transfers to other people from Q 500.00 (maximum Q 50.00). No fee below Q 500.00 or between your own accounts.'**
  String get feeInfo;

  /// No description provided for @transferDoneWithFee.
  ///
  /// In en, this message translates to:
  /// **'Transfer completed. Fee charged: Q {fee}'**
  String transferDoneWithFee(Object fee);

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @saveAsFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save as favorite'**
  String get saveAsFavorite;

  /// No description provided for @favoriteAliasHint.
  ///
  /// In en, this message translates to:
  /// **'Alias (e.g. Mom)'**
  String get favoriteAliasHint;

  /// No description provided for @favoriteSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get favoriteSave;

  /// No description provided for @favoriteSaved.
  ///
  /// In en, this message translates to:
  /// **'Account saved to favorites'**
  String get favoriteSaved;

  /// No description provided for @favoriteRemoved.
  ///
  /// In en, this message translates to:
  /// **'Favorite removed'**
  String get favoriteRemoved;

  /// No description provided for @invalidAlias.
  ///
  /// In en, this message translates to:
  /// **'Enter an alias (max 30 characters)'**
  String get invalidAlias;

  /// No description provided for @transferNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer completed'**
  String get transferNotifTitle;

  /// No description provided for @transferNotifBody.
  ///
  /// In en, this message translates to:
  /// **'You sent Q {amount} to account {account}.'**
  String transferNotifBody(Object account, Object amount);

  /// No description provided for @transferNotifBodyFee.
  ///
  /// In en, this message translates to:
  /// **'You sent Q {amount} to account {account}. Fee: Q {fee}.'**
  String transferNotifBodyFee(Object account, Object amount, Object fee);

  /// No description provided for @assistantTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistantTitle;

  /// No description provided for @assistantGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, I am your assistant. Tell me what you need or pick an option with the buttons. I never move money unless you confirm it.'**
  String get assistantGreeting;

  /// No description provided for @assistantOptionBalance.
  ///
  /// In en, this message translates to:
  /// **'Check balance'**
  String get assistantOptionBalance;

  /// No description provided for @assistantOptionTransfer.
  ///
  /// In en, this message translates to:
  /// **'Make a transfer'**
  String get assistantOptionTransfer;

  /// No description provided for @assistantOptionFavorites.
  ///
  /// In en, this message translates to:
  /// **'My favorite accounts'**
  String get assistantOptionFavorites;

  /// No description provided for @assistantOptionHelp.
  ///
  /// In en, this message translates to:
  /// **'What can you do?'**
  String get assistantOptionHelp;

  /// No description provided for @assistantHelp.
  ///
  /// In en, this message translates to:
  /// **'I can show your balances and favorite accounts, quote fees and prepare a transfer. I understand free text, or you can use the buttons. I always ask for confirmation before moving money. For amounts above Q {limit}, use the transfer form or visit your branch.'**
  String assistantHelp(Object limit);

  /// No description provided for @assistantBalanceLine.
  ///
  /// In en, this message translates to:
  /// **'{type} {account}: Q {balance}'**
  String assistantBalanceLine(Object account, Object balance, Object type);

  /// No description provided for @assistantFavoriteLine.
  ///
  /// In en, this message translates to:
  /// **'{alias} · {account}'**
  String assistantFavoriteLine(Object account, Object alias);

  /// No description provided for @assistantNoFavorites.
  ///
  /// In en, this message translates to:
  /// **'You have no favorite accounts yet. You can save them with the star on the transfer form.'**
  String get assistantNoFavorites;

  /// No description provided for @assistantAskDestination.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to transfer to? Pick a favorite or another account.'**
  String get assistantAskDestination;

  /// No description provided for @assistantOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Another account'**
  String get assistantOtherAccount;

  /// No description provided for @assistantAskDestinationNumber.
  ///
  /// In en, this message translates to:
  /// **'Type the destination account number (digits only).'**
  String get assistantAskDestinationNumber;

  /// No description provided for @assistantInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'That number is not valid. Use 6 to 20 digits, with no letters or spaces.'**
  String get assistantInvalidNumber;

  /// No description provided for @assistantAskSource.
  ///
  /// In en, this message translates to:
  /// **'Which account do you want to send from?'**
  String get assistantAskSource;

  /// No description provided for @assistantAskAmount.
  ///
  /// In en, this message translates to:
  /// **'How much do you want to send? The assistant allows up to Q {limit}.'**
  String assistantAskAmount(Object limit);

  /// No description provided for @assistantInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Type a valid amount: greater than 0 and with up to 2 decimals.'**
  String get assistantInvalidAmount;

  /// No description provided for @assistantAmountTooHigh.
  ///
  /// In en, this message translates to:
  /// **'For security, the assistant does not process amounts above Q {limit}.'**
  String assistantAmountTooHigh(Object limit);

  /// No description provided for @assistantSummary.
  ///
  /// In en, this message translates to:
  /// **'You are about to send Q {amount} from account {source} to {destination}. From Q 500.00 to third parties a 1 % fee applies (maximum Q 50.00). Do you confirm?'**
  String assistantSummary(Object amount, Object destination, Object source);

  /// No description provided for @assistantConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get assistantConfirm;

  /// No description provided for @assistantCancelled.
  ///
  /// In en, this message translates to:
  /// **'Done, I cancelled the operation. No money was moved.'**
  String get assistantCancelled;

  /// No description provided for @assistantTransferDone.
  ///
  /// In en, this message translates to:
  /// **'Transfer completed. The new balance of your source account is Q {balance}.'**
  String assistantTransferDone(Object balance);

  /// No description provided for @assistantTransferDoneFee.
  ///
  /// In en, this message translates to:
  /// **'Transfer completed. The new balance of your source account is Q {balance}. Fee charged: Q {fee}.'**
  String assistantTransferDoneFee(Object balance, Object fee);

  /// No description provided for @assistantTransferFailed.
  ///
  /// In en, this message translates to:
  /// **'It could not be completed: {reason} You can try again or cancel.'**
  String assistantTransferFailed(Object reason);

  /// No description provided for @assistantEscalate.
  ///
  /// In en, this message translates to:
  /// **'This needs help from a person. Use the transfer form or contact your branch. No money was moved.'**
  String get assistantEscalate;

  /// No description provided for @assistantInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type here'**
  String get assistantInputHint;

  /// No description provided for @assistantSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// No description provided for @errInsufficientFunds.
  ///
  /// In en, this message translates to:
  /// **'Insufficient funds: the amount plus the fee exceeds your balance.'**
  String get errInsufficientFunds;

  /// No description provided for @errSourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'The source account does not exist.'**
  String get errSourceNotFound;

  /// No description provided for @errDestNotFound.
  ///
  /// In en, this message translates to:
  /// **'The destination account does not exist.'**
  String get errDestNotFound;

  /// No description provided for @errNotOwner.
  ///
  /// In en, this message translates to:
  /// **'The source account does not belong to you.'**
  String get errNotOwner;

  /// No description provided for @errSameAccount.
  ///
  /// In en, this message translates to:
  /// **'The source and destination accounts are the same.'**
  String get errSameAccount;

  /// No description provided for @errCurrencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Both accounts must have the same currency.'**
  String get errCurrencyMismatch;

  /// No description provided for @errAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'The amount is not valid.'**
  String get errAmountInvalid;

  /// No description provided for @errAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'The amount must be greater than zero.'**
  String get errAmountPositive;

  /// No description provided for @errAmountDecimals.
  ///
  /// In en, this message translates to:
  /// **'The amount allows at most 2 decimals.'**
  String get errAmountDecimals;

  /// No description provided for @errAmountMax.
  ///
  /// In en, this message translates to:
  /// **'The maximum amount per transfer is Q 50,000.00.'**
  String get errAmountMax;

  /// No description provided for @errNoteInvalid.
  ///
  /// In en, this message translates to:
  /// **'The note is not valid.'**
  String get errNoteInvalid;

  /// No description provided for @errOperationInvalid.
  ///
  /// In en, this message translates to:
  /// **'The operation could not be identified. Please try again.'**
  String get errOperationInvalid;

  /// No description provided for @errOperationConflict.
  ///
  /// In en, this message translates to:
  /// **'This operation was already used with different data. Start a new transfer.'**
  String get errOperationConflict;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Use system setting'**
  String get themeSystem;

  /// No description provided for @themeHint.
  ///
  /// In en, this message translates to:
  /// **'With the system option, the app looks dark or light depending on your phone settings.'**
  String get themeHint;

  /// No description provided for @assistantAiHint.
  ///
  /// In en, this message translates to:
  /// **'Type your question, for example: how much do I have?'**
  String get assistantAiHint;

  /// No description provided for @assistantAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI assistant is not available right now. You can use the buttons. No money was moved.'**
  String get assistantAiUnavailable;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
