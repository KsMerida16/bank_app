// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signInTitle => 'Sign In';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get userLabel => 'Usuario';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => '••••••••';

  @override
  String get signInCta => 'Sign In';

  @override
  String get newUser => 'I\'m a new user.';

  @override
  String get newUserLink => 'Sign In';

  @override
  String get backTooltip => 'Back';

  @override
  String get errors_required => 'This field is required';

  @override
  String get errors_invalidEmail => 'Enter a valid email address';

  @override
  String get welcomeUser => 'Hello!';

  @override
  String get transactions => 'Transactions';

  @override
  String get seeAll => 'See All';

  @override
  String get sent => 'Sent';

  @override
  String get send => 'Send';

  @override
  String get deposit => 'Deposit';

  @override
  String get monetary => 'Monetary';

  @override
  String get receive => 'Receive';

  @override
  String get loan => 'Loan';

  @override
  String get topup => 'Topup';

  @override
  String get home => 'Home';

  @override
  String get myCards => 'My Cards';

  @override
  String get statistics => 'Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get entertainment => 'Entertainment';

  @override
  String get music => 'Music';

  @override
  String get transaction => 'transaction';

  @override
  String get grocery => 'Grocery';

  @override
  String get expiryDate => 'Expiry Date';

  @override
  String get back => 'Back';

  @override
  String get noBackPage => 'There\'s no back page';

  @override
  String get logout => 'Logout';

  @override
  String get sure => 'Are you sure to close session?';

  @override
  String get cancel => 'Cancel';

  @override
  String get exit => 'Exit';

  @override
  String get closed => 'Closed session';

  @override
  String get myProfile => 'My Profile';

  @override
  String get contactus => 'Contact Us';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get privatePolicy => 'Private Policy';

  @override
  String get biometric => 'Biometric';

  @override
  String get biometricEnable => 'Biometric Enabled';

  @override
  String get biometricDisabled => 'Biometric Disabled';

  @override
  String get language => 'Language';

  @override
  String get languageSettings => 'Language Settings';

  @override
  String get profilePage => 'Profile Page';

  @override
  String get contactPage => 'Contact Page';

  @override
  String get searchLanguage => 'Search language';

  @override
  String get general => 'General';

  @override
  String get english => 'English';

  @override
  String get spanish => 'Spanish';

  @override
  String get transfer => 'Transfer';

  @override
  String get thirdParty => 'Third Party';

  @override
  String get ach => 'ACH';

  @override
  String get international => 'International';

  @override
  String get originAccount => 'From Account';

  @override
  String get checkingAccount => 'Checking Account';

  @override
  String get savingsAccount => 'Savings Account';

  @override
  String get destContact => 'Select Contact';

  @override
  String get amount => 'Amount';

  @override
  String get enterAmount => 'Enter Amount';

  @override
  String get note => 'Note';

  @override
  String get optionalNote => 'Optional Note';

  @override
  String get selectBank => 'Select Bank';

  @override
  String get accountNumber => 'Account Number';

  @override
  String get enterAccount => 'Enter Account Number';

  @override
  String get country => 'Country';

  @override
  String get refresh => 'Refresh';

  @override
  String get swiftCode => 'SWIFT Code';

  @override
  String get enterSwift => 'Enter SWIFT code';

  @override
  String get transferCta => 'Transfer';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get noResults => 'No results found';

  @override
  String welcomeUserMale(Object name) {
    return 'Hello, Mr. $name!';
  }

  @override
  String welcomeUserFemale(Object name) {
    return 'Hello, Ms. $name!';
  }

  @override
  String get unitedStates => 'United States';

  @override
  String get spain => 'Spain';

  @override
  String get canada => 'Canada';

  @override
  String get receiveHint => 'Share these details to receive a transfer.';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Account number copied';

  @override
  String get noAccounts => 'You have no accounts available.';

  @override
  String get sendTransfer => 'Send transfer';

  @override
  String get transferDone => 'Transfer completed';

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String get invalidAccount => 'Enter the destination account number';

  @override
  String get feeInfo => 'Fee: 1% on transfers to other people from Q 500.00 (maximum Q 50.00). No fee below Q 500.00 or between your own accounts.';

  @override
  String transferDoneWithFee(Object fee) {
    return 'Transfer completed. Fee charged: Q $fee';
  }

  @override
  String get favorites => 'Favorites';

  @override
  String get saveAsFavorite => 'Save as favorite';

  @override
  String get favoriteAliasHint => 'Alias (e.g. Mom)';

  @override
  String get favoriteSave => 'Save';

  @override
  String get favoriteSaved => 'Account saved to favorites';

  @override
  String get favoriteRemoved => 'Favorite removed';

  @override
  String get invalidAlias => 'Enter an alias (max 30 characters)';
}
