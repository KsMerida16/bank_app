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
  String get feeInfo =>
      'Fee: 1% on transfers to other people from Q 500.00 (maximum Q 50.00). No fee below Q 500.00 or between your own accounts.';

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

  @override
  String get transferNotifTitle => 'Transfer completed';

  @override
  String transferNotifBody(Object account, Object amount) {
    return 'You sent Q $amount to account $account.';
  }

  @override
  String transferNotifBodyFee(Object account, Object amount, Object fee) {
    return 'You sent Q $amount to account $account. Fee: Q $fee.';
  }

  @override
  String get assistantTitle => 'Assistant';

  @override
  String get assistantGreeting =>
      'Hi, I am your assistant. Tell me what you need or pick an option with the buttons. I never move money unless you confirm it.';

  @override
  String get assistantOptionBalance => 'Check balance';

  @override
  String get assistantOptionTransfer => 'Make a transfer';

  @override
  String get assistantOptionFavorites => 'My favorite accounts';

  @override
  String get assistantOptionHelp => 'What can you do?';

  @override
  String assistantHelp(Object limit) {
    return 'I can show your balances and favorite accounts, quote fees and prepare a transfer. I understand free text, or you can use the buttons. I always ask for confirmation before moving money. For amounts above Q $limit, use the transfer form or visit your branch.';
  }

  @override
  String assistantBalanceLine(Object account, Object balance, Object type) {
    return '$type $account: Q $balance';
  }

  @override
  String assistantFavoriteLine(Object account, Object alias) {
    return '$alias · $account';
  }

  @override
  String get assistantNoFavorites =>
      'You have no favorite accounts yet. You can save them with the star on the transfer form.';

  @override
  String get assistantAskDestination =>
      'Who do you want to transfer to? Pick a favorite or another account.';

  @override
  String get assistantOtherAccount => 'Another account';

  @override
  String get assistantAskDestinationNumber =>
      'Type the destination account number (digits only).';

  @override
  String get assistantInvalidNumber =>
      'That number is not valid. Use 6 to 20 digits, with no letters or spaces.';

  @override
  String get assistantAskSource => 'Which account do you want to send from?';

  @override
  String assistantAskAmount(Object limit) {
    return 'How much do you want to send? The assistant allows up to Q $limit.';
  }

  @override
  String get assistantInvalidAmount =>
      'Type a valid amount: greater than 0 and with up to 2 decimals.';

  @override
  String assistantAmountTooHigh(Object limit) {
    return 'For security, the assistant does not process amounts above Q $limit.';
  }

  @override
  String assistantSummary(Object amount, Object destination, Object source) {
    return 'You are about to send Q $amount from account $source to $destination. From Q 500.00 to third parties a 1 % fee applies (maximum Q 50.00). Do you confirm?';
  }

  @override
  String get assistantConfirm => 'Confirm';

  @override
  String get assistantCancelled =>
      'Done, I cancelled the operation. No money was moved.';

  @override
  String assistantTransferDone(Object balance) {
    return 'Transfer completed. The new balance of your source account is Q $balance.';
  }

  @override
  String assistantTransferDoneFee(Object balance, Object fee) {
    return 'Transfer completed. The new balance of your source account is Q $balance. Fee charged: Q $fee.';
  }

  @override
  String assistantTransferFailed(Object reason) {
    return 'It could not be completed: $reason You can try again or cancel.';
  }

  @override
  String get assistantEscalate =>
      'This needs help from a person. Use the transfer form or contact your branch. No money was moved.';

  @override
  String get assistantInputHint => 'Type here';

  @override
  String get assistantSend => 'Send';

  @override
  String get errInsufficientFunds =>
      'Insufficient funds: the amount plus the fee exceeds your balance.';

  @override
  String get errSourceNotFound => 'The source account does not exist.';

  @override
  String get errDestNotFound => 'The destination account does not exist.';

  @override
  String get errNotOwner => 'The source account does not belong to you.';

  @override
  String get errSameAccount =>
      'The source and destination accounts are the same.';

  @override
  String get errCurrencyMismatch =>
      'Both accounts must have the same currency.';

  @override
  String get errAmountInvalid => 'The amount is not valid.';

  @override
  String get errAmountPositive => 'The amount must be greater than zero.';

  @override
  String get errAmountDecimals => 'The amount allows at most 2 decimals.';

  @override
  String get errAmountMax => 'The maximum amount per transfer is Q 50,000.00.';

  @override
  String get errNoteInvalid => 'The note is not valid.';

  @override
  String get errOperationInvalid =>
      'The operation could not be identified. Please try again.';

  @override
  String get errOperationConflict =>
      'This operation was already used with different data. Start a new transfer.';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'Use system setting';

  @override
  String get themeHint =>
      'With the system option, the app looks dark or light depending on your phone settings.';

  @override
  String get assistantAiHint =>
      'Type your question, for example: how much do I have?';

  @override
  String get assistantAiUnavailable =>
      'The AI assistant is not available right now. You can use the buttons. No money was moved.';
}
