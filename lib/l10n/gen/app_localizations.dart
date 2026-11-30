import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sigilbox'**
  String get appName;

  /// Button: dismiss a dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Button: return to the previous step
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Button: advance to the next step
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Button: copy to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Snackbar confirmation after copying
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Button: unlock the vault
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// Title shown on the lock screen
  ///
  /// In en, this message translates to:
  /// **'Sigilbox'**
  String get unlockTitle;

  /// No description provided for @enterPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Enter your passphrase'**
  String get enterPassphrase;

  /// Button: unlock with fingerprint or face
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get useBiometrics;

  /// No description provided for @useBiometricsUnlock.
  ///
  /// In en, this message translates to:
  /// **'Use biometrics to unlock'**
  String get useBiometricsUnlock;

  /// No description provided for @biometricsLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Biometrics are locked out. Use your passphrase or try again later'**
  String get biometricsLockedOut;

  /// No description provided for @biometricsFailed.
  ///
  /// In en, this message translates to:
  /// **'Biometrics did not unlock the vault'**
  String get biometricsFailed;

  /// No description provided for @hardwareKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Hardware key required'**
  String get hardwareKeyRequired;

  /// No description provided for @hardwareKeyNotRead.
  ///
  /// In en, this message translates to:
  /// **'Hardware key was not read'**
  String get hardwareKeyNotRead;

  /// No description provided for @hardwareKeyTouch.
  ///
  /// In en, this message translates to:
  /// **'Touch the hardware key'**
  String get hardwareKeyTouch;

  /// No description provided for @enterPasswordThenKey.
  ///
  /// In en, this message translates to:
  /// **'Enter the password, then touch the hardware key'**
  String get enterPasswordThenKey;

  /// No description provided for @enterPinThenKey.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN, then touch the hardware key'**
  String get enterPinThenKey;

  /// No description provided for @deviceCannotReadKey.
  ///
  /// In en, this message translates to:
  /// **'This device cannot read the hardware key'**
  String get deviceCannotReadKey;

  /// No description provided for @hardwareKeyTransportHint.
  ///
  /// In en, this message translates to:
  /// **'USB on Linux and Android. NFC on Android and iOS.'**
  String get hardwareKeyTransportHint;

  /// No description provided for @passphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrase did not match'**
  String get passphraseMismatch;

  /// No description provided for @pinPadHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinPadHint;

  /// Setup screen headline explaining encryption
  ///
  /// In en, this message translates to:
  /// **'The vault is sealed'**
  String get setupWelcomeTitle;

  /// No description provided for @setupChooseLock.
  ///
  /// In en, this message translates to:
  /// **'Choose a lock'**
  String get setupChooseLock;

  /// No description provided for @setupSetLock.
  ///
  /// In en, this message translates to:
  /// **'Set a lock'**
  String get setupSetLock;

  /// No description provided for @setupChoosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get setupChoosePin;

  /// No description provided for @setupEnterPinAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get setupEnterPinAgain;

  /// No description provided for @setupConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get setupConfirmPassword;

  /// No description provided for @setupCreateVault.
  ///
  /// In en, this message translates to:
  /// **'Create vault'**
  String get setupCreateVault;

  /// No description provided for @setupPinsMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs did not match'**
  String get setupPinsMismatch;

  /// No description provided for @setupPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords did not match'**
  String get setupPasswordsMismatch;

  /// No description provided for @setupPinLength.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 6 to 12 digits'**
  String get setupPinLength;

  /// No description provided for @setupAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add an account your way'**
  String get setupAddAccount;

  /// No description provided for @setupCodesStayHere.
  ///
  /// In en, this message translates to:
  /// **'Codes stay here'**
  String get setupCodesStayHere;

  /// No description provided for @setupImportBackup.
  ///
  /// In en, this message translates to:
  /// **'Import a backup or export'**
  String get setupImportBackup;

  /// No description provided for @setupSkipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get setupSkipForNow;

  /// No description provided for @setupStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get setupStartAgain;

  /// No description provided for @importAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Import accounts'**
  String get importAccountsTitle;

  /// No description provided for @importAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'Add them to the vault, or replace every account already stored.'**
  String get importAccountsBody;

  /// No description provided for @importFinished.
  ///
  /// In en, this message translates to:
  /// **'Import finished.'**
  String get importFinished;

  /// No description provided for @importFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read'**
  String get importFileUnreadable;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @supportedFormats.
  ///
  /// In en, this message translates to:
  /// **'Supported formats'**
  String get supportedFormats;

  /// Result line after an import
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# account imported.} other{# accounts imported.}}'**
  String importSummary(int count);

  /// How many entries could not be read during import
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# entry was skipped.} other{# entries were skipped.}}'**
  String importSkipped(int count);

  /// No description provided for @scanQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQrTitle;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera is unavailable. Paste the link instead.'**
  String get cameraUnavailable;

  /// No description provided for @shareQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Share as QR'**
  String get shareQrTitle;

  /// No description provided for @shareQrWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone who scans this can generate your codes. Show it only to a device you own.'**
  String get shareQrWarning;

  /// No description provided for @accountGone.
  ///
  /// In en, this message translates to:
  /// **'That account is gone'**
  String get accountGone;

  /// No description provided for @vaultOpenError.
  ///
  /// In en, this message translates to:
  /// **'The vault could not be opened'**
  String get vaultOpenError;

  /// No description provided for @startFreshTitle.
  ///
  /// In en, this message translates to:
  /// **'Start fresh?'**
  String get startFreshTitle;

  /// No description provided for @startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get startFresh;

  /// No description provided for @startFreshDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete and start fresh'**
  String get startFreshDelete;

  /// No description provided for @startFreshFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Start over from a backup'**
  String get startFreshFromBackup;

  /// No description provided for @addAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccountTitle;

  /// No description provided for @addScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get addScanQr;

  /// No description provided for @addScanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a setup code'**
  String get addScanQrHint;

  /// No description provided for @addManual.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get addManual;

  /// No description provided for @addManualHint.
  ///
  /// In en, this message translates to:
  /// **'Type the secret and details yourself'**
  String get addManualHint;

  /// No description provided for @addImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get addImportFile;

  /// No description provided for @addImportFileHint.
  ///
  /// In en, this message translates to:
  /// **'Bring accounts in from another app'**
  String get addImportFileHint;

  /// No description provided for @addImportImage.
  ///
  /// In en, this message translates to:
  /// **'Import a QR image'**
  String get addImportImage;

  /// No description provided for @addImportImageHint.
  ///
  /// In en, this message translates to:
  /// **'Read setup codes from a screenshot or photo'**
  String get addImportImageHint;

  /// No description provided for @addPasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste a link'**
  String get addPasteLink;

  /// No description provided for @addPasteLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Use an otpauth link from the clipboard'**
  String get addPasteLinkHint;

  /// No description provided for @addSteam.
  ///
  /// In en, this message translates to:
  /// **'Set up Steam Guard'**
  String get addSteam;

  /// No description provided for @addSteamHint.
  ///
  /// In en, this message translates to:
  /// **'Move a Steam authenticator here'**
  String get addSteamHint;

  /// No description provided for @vaultBrokenBody.
  ///
  /// In en, this message translates to:
  /// **'The broken vault file is deleted for good. Anything only stored in it cannot be recovered.'**
  String get vaultBrokenBody;

  /// Countdown before the share QR page closes itself
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{Closes in # second} other{Closes in # seconds}}'**
  String shareQrClosesIn(int seconds);

  /// No description provided for @promptLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'otpauth link'**
  String get promptLinkLabel;

  /// Shown when the device biometric enrollment changed and the stored key was wiped
  ///
  /// In en, this message translates to:
  /// **'Biometrics changed on this device. Unlock with your passphrase, then turn biometric unlock on again'**
  String get biometricInvalidated;

  /// Lockout countdown before another unlock attempt is allowed
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{Try again in # second} other{Try again in # seconds}}'**
  String tryAgainInSeconds(int seconds);

  /// Instructions when this device cannot talk to the hardware key directly
  ///
  /// In en, this message translates to:
  /// **'Plug the key into a Linux or Android device, or hold it to an Android or iOS phone.'**
  String get hardwareKeyPlugIn;

  /// Explanation in the import file picker dialog
  ///
  /// In en, this message translates to:
  /// **'Pick an export file from another app. Encrypted files ask for their backup password. Sigilbox vault copies and backups open with the passphrase that was current when they were written.'**
  String get importPickFileBody;

  /// Prompt for the password of an encrypted export. {app} is the app the export came from, like Aegis or andOTP
  ///
  /// In en, this message translates to:
  /// **'Enter the {app} backup password'**
  String enterBackupPasswordFor(String app);

  /// Title of the import confirmation dialog, the number of accounts found in the file
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# account} other{# accounts}}'**
  String accountsCount(int count);

  /// Button: add the imported accounts without removing existing ones
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Snackbar after import when some entries could not be read
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Import finished. # entry was skipped.} other{Import finished. # entries were skipped.}}'**
  String importFinishedWithSkipped(int count);

  /// Settings label for the interface language picker
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Choice that follows the device language
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// Explains the lock choices on the setup screen
  ///
  /// In en, this message translates to:
  /// **'A PIN is 6 to 12 digits. A password is at least 8 characters. You can skip this on a phone or desktop. A browser vault always needs a passphrase.'**
  String get setupPinExplain;

  /// Explains the restore flow on the setup screen
  ///
  /// In en, this message translates to:
  /// **'Import a backup or a seed file, then choose a new lock. This device no longer has a readable vault.'**
  String get setupRestoreExplain;

  /// Explains the ways to add the first account
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code, paste an otpauth link, type a secret, import a backup, or enroll Steam Guard on the phone or desktop app.'**
  String get setupAddExplain;

  /// Explains how the vault protects secrets on the setup screen
  ///
  /// In en, this message translates to:
  /// **'Secrets sit in an AES-256-GCM vault. A PIN or password wraps the key with Argon2id, and a YubiKey can be required as well. Android blocks screenshots, and copied codes can clear themselves.'**
  String get setupVaultExplain;

  /// Welcome text on the first setup screen
  ///
  /// In en, this message translates to:
  /// **'Sigilbox generates TOTP, HOTP, and Steam Guard codes on this device. Codes stay here. Steam enrollment, confirmations, and QR sign-in contact Steam only when you start them.'**
  String get setupWelcomeBody;

  /// Empty vault headline
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get vaultEmptyTitle;

  /// Empty vault explanation
  ///
  /// In en, this message translates to:
  /// **'Add a TOTP, HOTP, or Steam Guard account.'**
  String get vaultEmptyBody;

  /// Search or group filter with no results
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get vaultNoMatch;

  /// Hint under the no-results message
  ///
  /// In en, this message translates to:
  /// **'Try a different search or group.'**
  String get vaultNoMatchHint;

  /// Group filter: every account
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get vaultAllAccounts;

  /// Group filter: pinned accounts
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get vaultFavorites;

  /// Section header for account groups
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get vaultGroups;

  /// Search field label
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// Search tooltip including the keyboard shortcut
  ///
  /// In en, this message translates to:
  /// **'Search (Ctrl+F)'**
  String get searchShortcut;

  /// Button: empty the search field
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Menu entry opening the settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Menu entry opening sync settings
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// Menu entry for importing accounts
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// Menu entry locking the vault
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lock;

  /// Lock tooltip including the keyboard shortcut
  ///
  /// In en, this message translates to:
  /// **'Lock (Ctrl+L)'**
  String get lockShortcut;

  /// Add button tooltip including the keyboard shortcut
  ///
  /// In en, this message translates to:
  /// **'Add account (Ctrl+N)'**
  String get addAccountShortcut;

  /// Hint why lock is not offered
  ///
  /// In en, this message translates to:
  /// **'Lock is available after a PIN is set'**
  String get lockNeedsPin;

  /// Overflow menu tooltip
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// Menu entry: edit an account
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Menu entry: export one account as a QR
  ///
  /// In en, this message translates to:
  /// **'Share this account'**
  String get shareAccount;

  /// Menu entry: reveal the account QR
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get showQrCode;

  /// Menu entry and dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Warning in the delete confirmation
  ///
  /// In en, this message translates to:
  /// **'This removes the secret from the vault.'**
  String get deleteAccountBody;

  /// Warning before revealing the share QR
  ///
  /// In en, this message translates to:
  /// **'The QR code carries the account secret. Anyone who scans it can generate your codes.'**
  String get shareQrBody;

  /// Menu entry: pin the account
  ///
  /// In en, this message translates to:
  /// **'Pin to top'**
  String get pinToTop;

  /// Menu entry: unpin the account
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// Button: advance a HOTP counter or show the upcoming TOTP
  ///
  /// In en, this message translates to:
  /// **'Next code'**
  String get nextCode;

  /// Steam confirmations menu entry
  ///
  /// In en, this message translates to:
  /// **'Confirmations'**
  String get confirmations;

  /// Steam sign-in approval menu entry
  ///
  /// In en, this message translates to:
  /// **'Approve a sign-in'**
  String get approveSignIn;

  /// Menu entry resuming Steam enrollment
  ///
  /// In en, this message translates to:
  /// **'Finish Steam setup'**
  String get finishSteamSetup;

  /// Steam QR sign-in menu entry
  ///
  /// In en, this message translates to:
  /// **'Sign in with QR'**
  String get signInWithQr;

  /// Popup section listing the domains an account is linked to
  ///
  /// In en, this message translates to:
  /// **'Linked websites'**
  String get linkedWebsites;

  /// Prompt before revealing secrets
  ///
  /// In en, this message translates to:
  /// **'Confirm passphrase'**
  String get confirmPassphrase;

  /// Passphrase input label
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get passphrase;

  /// Button: try a failed action again
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Banner shown when backups keep failing
  ///
  /// In en, this message translates to:
  /// **'Automatic backups are failing. {error}'**
  String backupFailing(String error);

  /// Explains which websites a linked browser may use this account on
  ///
  /// In en, this message translates to:
  /// **'A paired browser can ask for this account\'s code on:\n\n{domains}'**
  String browserDomainsBody(String domains);

  /// Semantics label: time before the shown code rotates
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, one{code expires in # second} other{code expires in # seconds}}'**
  String codeExpiresIn(int seconds);

  /// Short state label
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// Short state label
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// Title of the account icon picker
  ///
  /// In en, this message translates to:
  /// **'Choose an icon'**
  String get chooseIcon;

  /// Search field hint in the icon picker
  ///
  /// In en, this message translates to:
  /// **'Search icons'**
  String get searchIcons;

  /// Icon choice: pick automatically from the issuer
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get iconAuto;

  /// Icon choice: first letter of the issuer name
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get iconLetter;

  /// Accessibility label combining an option card title and its explanation
  ///
  /// In en, this message translates to:
  /// **'{title}. {line}'**
  String semanticsOptionCard(String title, String line);

  /// Duration in seconds for settings labels
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# second} other{# seconds}}'**
  String durationSeconds(int count);

  /// Duration in minutes for settings labels
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# minute} other{# minutes}}'**
  String durationMinutes(int count);

  /// Auto lock choice: lock as soon as the app hides
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get autoLockImmediately;

  /// Auto lock choice
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get autoLockNever;

  /// Sort order: by issuer
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get sortIssuer;

  /// Sort order: by account name
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get sortAccountName;

  /// Sort order: manual arrangement
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get sortManual;

  /// Disguise launcher style
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get launcherCalculator;

  /// Disguise launcher style
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get launcherCalendar;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @secDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get secDisplay;

  /// No description provided for @secSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get secSecurity;

  /// No description provided for @secBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup and import'**
  String get secBackup;

  /// No description provided for @secSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get secSync;

  /// No description provided for @secBrowser.
  ///
  /// In en, this message translates to:
  /// **'Browser extension'**
  String get secBrowser;

  /// No description provided for @secAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get secAbout;

  /// No description provided for @appearanceTile.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTile;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, accent, fonts, and sizes'**
  String get appearanceSubtitle;

  /// No description provided for @sortTile.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTile;

  /// No description provided for @hideCodesTile.
  ///
  /// In en, this message translates to:
  /// **'Hide codes until tap'**
  String get hideCodesTile;

  /// No description provided for @keepAwakeTile.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen awake'**
  String get keepAwakeTile;

  /// No description provided for @vaultPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Vault passphrase'**
  String get vaultPassphrase;

  /// No description provided for @passphraseType.
  ///
  /// In en, this message translates to:
  /// **'Passphrase type'**
  String get passphraseType;

  /// No description provided for @changePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Change passphrase'**
  String get changePassphrase;

  /// No description provided for @removePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Remove passphrase'**
  String get removePassphrase;

  /// No description provided for @passphraseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Passphrase updated'**
  String get passphraseUpdated;

  /// No description provided for @passphraseRemoved.
  ///
  /// In en, this message translates to:
  /// **'Passphrase removed'**
  String get passphraseRemoved;

  /// No description provided for @currentPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Current passphrase'**
  String get currentPassphrase;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @atLeast8.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get atLeast8;

  /// No description provided for @pinDigits.
  ///
  /// In en, this message translates to:
  /// **'4 to 12 digits'**
  String get pinDigits;

  /// No description provided for @pinWeakWarning.
  ///
  /// In en, this message translates to:
  /// **'A PIN can be guessed quickly by anyone who copies the vault file. A password or a hardware key is much stronger.'**
  String get pinWeakWarning;

  /// No description provided for @passwordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords did not match'**
  String get passwordsMismatch;

  /// No description provided for @entriesMismatch.
  ///
  /// In en, this message translates to:
  /// **'Entries did not match'**
  String get entriesMismatch;

  /// No description provided for @confirmMismatch.
  ///
  /// In en, this message translates to:
  /// **'Confirmation did not match'**
  String get confirmMismatch;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @autoLockTile.
  ///
  /// In en, this message translates to:
  /// **'Auto lock'**
  String get autoLockTile;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Biometric unlock'**
  String get biometricUnlock;

  /// No description provided for @biometricSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlocks with your fingerprint or face. The key stays in the Android Keystore'**
  String get biometricSubtitle;

  /// No description provided for @biometricStoreKey.
  ///
  /// In en, this message translates to:
  /// **'Stores a vault key in secure storage'**
  String get biometricStoreKey;

  /// No description provided for @biometricHardwareConflict.
  ///
  /// In en, this message translates to:
  /// **'Turn the hardware key off before using biometrics'**
  String get biometricHardwareConflict;

  /// No description provided for @noBiometrics.
  ///
  /// In en, this message translates to:
  /// **'No biometrics on this device'**
  String get noBiometrics;

  /// No description provided for @hardwareKeyEnroll.
  ///
  /// In en, this message translates to:
  /// **'Enroll a hardware key'**
  String get hardwareKeyEnroll;

  /// No description provided for @hardwareKeyEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Hardware key enrolled'**
  String get hardwareKeyEnrolled;

  /// No description provided for @hardwareKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'Hardware key removed'**
  String get hardwareKeyRemoved;

  /// No description provided for @hardwareKeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove hardware key'**
  String get hardwareKeyRemove;

  /// No description provided for @hardwareKeyReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace hardware key'**
  String get hardwareKeyReplace;

  /// No description provided for @hardwareKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'YubiKey HMAC-SHA1 on slot 2, over USB or NFC, in addition to the PIN or password'**
  String get hardwareKeySubtitle;

  /// No description provided for @hardwareKeyTransport.
  ///
  /// In en, this message translates to:
  /// **'USB on Linux and Android. NFC on Android and iOS'**
  String get hardwareKeyTransport;

  /// No description provided for @blockScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots'**
  String get blockScreenshots;

  /// No description provided for @blockScreenshotsAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android blocks screenshots and screen recording'**
  String get blockScreenshotsAndroid;

  /// No description provided for @blockScreenshotsOther.
  ///
  /// In en, this message translates to:
  /// **'Android only. Other platforms cover codes in the app switcher'**
  String get blockScreenshotsOther;

  /// No description provided for @clipboardTile.
  ///
  /// In en, this message translates to:
  /// **'Clear clipboard'**
  String get clipboardTile;

  /// No description provided for @clipboardSection.
  ///
  /// In en, this message translates to:
  /// **'Clipboard'**
  String get clipboardSection;

  /// No description provided for @duressPin.
  ///
  /// In en, this message translates to:
  /// **'Duress PIN'**
  String get duressPin;

  /// No description provided for @duressPinSet.
  ///
  /// In en, this message translates to:
  /// **'Set duress PIN'**
  String get duressPinSet;

  /// No description provided for @duressPinChange.
  ///
  /// In en, this message translates to:
  /// **'Change duress PIN'**
  String get duressPinChange;

  /// No description provided for @duressPinRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove duress PIN'**
  String get duressPinRemove;

  /// No description provided for @duressPinSaved.
  ///
  /// In en, this message translates to:
  /// **'Duress PIN saved'**
  String get duressPinSaved;

  /// No description provided for @duressPinWipes.
  ///
  /// In en, this message translates to:
  /// **'Duress PIN wipes the vault'**
  String get duressPinWipes;

  /// No description provided for @duressScreen.
  ///
  /// In en, this message translates to:
  /// **'Duress screen'**
  String get duressScreen;

  /// No description provided for @duressKeepDisguise.
  ///
  /// In en, this message translates to:
  /// **'The disguise stays. Restore only from a backup'**
  String get duressKeepDisguise;

  /// No description provided for @disguiseTile.
  ///
  /// In en, this message translates to:
  /// **'Disguise'**
  String get disguiseTile;

  /// No description provided for @disguiseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Opens the disguise and does not show codes'**
  String get disguiseSubtitle;

  /// No description provided for @launcherIcon.
  ///
  /// In en, this message translates to:
  /// **'Launcher icon'**
  String get launcherIcon;

  /// Subtitle after changing the launcher icon style
  ///
  /// In en, this message translates to:
  /// **'{label}. Home screen updates can take a moment'**
  String launcherAppliedNote(String label);

  /// No description provided for @needsPinFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN or password first'**
  String get needsPinFirst;

  /// No description provided for @lockTile.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get lockTile;

  /// No description provided for @processSandbox.
  ///
  /// In en, this message translates to:
  /// **'Process sandbox'**
  String get processSandbox;

  /// No description provided for @autoBackups.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get autoBackups;

  /// No description provided for @backupCopyNote.
  ///
  /// In en, this message translates to:
  /// **'Copies of the encrypted vault, protected by your passphrase'**
  String get backupCopyNote;

  /// No description provided for @backupNoPassphraseNote.
  ///
  /// In en, this message translates to:
  /// **'Backups copy the encrypted vault, so they are only readable with a passphrase. This vault has none.'**
  String get backupNoPassphraseNote;

  /// No description provided for @backupNeedFolder.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups need a folder the app can write to. Use Export on this platform.'**
  String get backupNeedFolder;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupVerified.
  ///
  /// In en, this message translates to:
  /// **'Backup written and verified'**
  String get backupVerified;

  /// No description provided for @backupFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder under Documents, Downloads or Desktop because of the sandbox'**
  String get backupFolderHint;

  /// No description provided for @folderBad.
  ///
  /// In en, this message translates to:
  /// **'That folder could not be used'**
  String get folderBad;

  /// No description provided for @folderTile.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folderTile;

  /// No description provided for @frequencyTile.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequencyTile;

  /// No description provided for @freqAfterChange.
  ///
  /// In en, this message translates to:
  /// **'After every change'**
  String get freqAfterChange;

  /// No description provided for @freqDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freqDaily;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get freqWeekly;

  /// No description provided for @backupsToKeep.
  ///
  /// In en, this message translates to:
  /// **'Backups to keep'**
  String get backupsToKeep;

  /// No description provided for @lastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get lastBackup;

  /// Last backup line with file name and size
  ///
  /// In en, this message translates to:
  /// **'{name}, {size}'**
  String lastBackupNamed(String name, String size);

  /// No description provided for @noBackupYet.
  ///
  /// In en, this message translates to:
  /// **'No backup written yet'**
  String get noBackupYet;

  /// No description provided for @notChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get notChosen;

  /// No description provided for @exportEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Export encrypted backup'**
  String get exportEncrypted;

  /// No description provided for @exportSeed.
  ///
  /// In en, this message translates to:
  /// **'Export seed file'**
  String get exportSeed;

  /// No description provided for @seedSavedNote.
  ///
  /// In en, this message translates to:
  /// **'Seed file saved. It is not encrypted'**
  String get seedSavedNote;

  /// No description provided for @exportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Export cancelled'**
  String get exportCancelled;

  /// No description provided for @confirmExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm export'**
  String get confirmExportTitle;

  /// No description provided for @confirmEraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm erase'**
  String get confirmEraseTitle;

  /// No description provided for @confirmWipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm wipe'**
  String get confirmWipeTitle;

  /// No description provided for @typeExport.
  ///
  /// In en, this message translates to:
  /// **'Type EXPORT'**
  String get typeExport;

  /// No description provided for @typeErase.
  ///
  /// In en, this message translates to:
  /// **'Type ERASE'**
  String get typeErase;

  /// No description provided for @typeWipe.
  ///
  /// In en, this message translates to:
  /// **'Type WIPE'**
  String get typeWipe;

  /// No description provided for @wipeNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Wipe was not enabled'**
  String get wipeNotEnabled;

  /// No description provided for @notEncryptedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Not encrypted. Confirm before saving'**
  String get notEncryptedConfirm;

  /// No description provided for @eraseVault.
  ///
  /// In en, this message translates to:
  /// **'Erase vault'**
  String get eraseVault;

  /// No description provided for @eraseVaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deletes every account and shows setup again'**
  String get eraseVaultSubtitle;

  /// No description provided for @eraseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes every account on this device. Backups you already saved are not deleted. There is no undo.'**
  String get eraseConfirmBody;

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get erase;

  /// No description provided for @importTile.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importTile;

  /// No description provided for @syncOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Pair devices over your local network'**
  String get syncOff;

  /// No description provided for @syncOn.
  ///
  /// In en, this message translates to:
  /// **'On. Devices pair over your local network'**
  String get syncOn;

  /// No description provided for @bridgeTile.
  ///
  /// In en, this message translates to:
  /// **'Browser bridge'**
  String get bridgeTile;

  /// No description provided for @bridgeOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Let a paired browser ask for codes'**
  String get bridgeOff;

  /// No description provided for @bridgeOn.
  ///
  /// In en, this message translates to:
  /// **'On. Paired browsers can ask for linked codes'**
  String get bridgeOn;

  /// No description provided for @steamAlerts.
  ///
  /// In en, this message translates to:
  /// **'Steam confirmation alerts'**
  String get steamAlerts;

  /// No description provided for @steamAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notifies while the vault is unlocked. Checks stop when it locks.'**
  String get steamAlertsSubtitle;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get needsAttention;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get checking;

  /// No description provided for @livePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Live preview, applies everywhere'**
  String get livePreviewNote;

  /// About line with the app version
  ///
  /// In en, this message translates to:
  /// **'Version {version}. Apache License 2.0. Codes are generated on device.'**
  String aboutVersion(String version);

  /// No description provided for @noneSet.
  ///
  /// In en, this message translates to:
  /// **'None set'**
  String get noneSet;

  /// No description provided for @notAvailableBrowser.
  ///
  /// In en, this message translates to:
  /// **'Not available in the browser'**
  String get notAvailableBrowser;

  /// File size in bytes
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# byte} other{# bytes}}'**
  String sizeBytes(int count);

  /// File size in kilobytes, size is a preformatted number
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String sizeKilobytes(String size);

  /// No description provided for @enrollHardwareKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Enroll hardware key'**
  String get enrollHardwareKeyTitle;

  /// No description provided for @whileAppOpen.
  ///
  /// In en, this message translates to:
  /// **'While Sigilbox is open'**
  String get whileAppOpen;

  /// No description provided for @themeSigilDark.
  ///
  /// In en, this message translates to:
  /// **'Sigil dark'**
  String get themeSigilDark;

  /// No description provided for @themeAmoled.
  ///
  /// In en, this message translates to:
  /// **'Amoled black'**
  String get themeAmoled;

  /// No description provided for @themePaperLight.
  ///
  /// In en, this message translates to:
  /// **'Paper light'**
  String get themePaperLight;

  /// No description provided for @themeDusk.
  ///
  /// In en, this message translates to:
  /// **'Dusk'**
  String get themeDusk;

  /// No description provided for @themeContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get themeContrast;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @accentCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get accentCopper;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentIndigo;

  /// No description provided for @accentAzure.
  ///
  /// In en, this message translates to:
  /// **'Azure'**
  String get accentAzure;

  /// No description provided for @accentTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get accentTeal;

  /// No description provided for @accentGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get accentGreen;

  /// No description provided for @accentLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get accentLime;

  /// No description provided for @accentGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get accentGraphite;

  /// No description provided for @accentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get accentCustom;

  /// No description provided for @fontSameAsInterface.
  ///
  /// In en, this message translates to:
  /// **'Same as the interface'**
  String get fontSameAsInterface;

  /// No description provided for @densityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get densityCompact;

  /// No description provided for @densityComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get densityComfortable;

  /// No description provided for @densitySpacious.
  ///
  /// In en, this message translates to:
  /// **'Spacious'**
  String get densitySpacious;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @sizeXlarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get sizeXlarge;

  /// No description provided for @cornerSharp.
  ///
  /// In en, this message translates to:
  /// **'Sharp'**
  String get cornerSharp;

  /// No description provided for @cornerRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get cornerRounded;

  /// No description provided for @cornerRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get cornerRound;

  /// No description provided for @motionSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get motionSystem;

  /// No description provided for @motionReduce.
  ///
  /// In en, this message translates to:
  /// **'Reduce'**
  String get motionReduce;

  /// No description provided for @motionFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get motionFull;

  /// No description provided for @appearancePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get appearancePreview;

  /// No description provided for @appearancePreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Your codes and settings use these colors and fonts everywhere, including the lock screen.'**
  String get appearancePreviewNote;

  /// No description provided for @accentAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Adjusted for readability'**
  String get accentAdjusted;

  /// No description provided for @themeSection.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeSection;

  /// No description provided for @accentSection.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get accentSection;

  /// No description provided for @interfaceFont.
  ///
  /// In en, this message translates to:
  /// **'Interface font'**
  String get interfaceFont;

  /// No description provided for @codeFontTile.
  ///
  /// In en, this message translates to:
  /// **'Code font'**
  String get codeFontTile;

  /// Slider label with the current scale percentage
  ///
  /// In en, this message translates to:
  /// **'Text size {percent}%'**
  String textSize(int percent);

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @densityTile.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get densityTile;

  /// No description provided for @codeSizeTile.
  ///
  /// In en, this message translates to:
  /// **'Code size'**
  String get codeSizeTile;

  /// No description provided for @cornersTile.
  ///
  /// In en, this message translates to:
  /// **'Corners'**
  String get cornersTile;

  /// No description provided for @motionTile.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get motionTile;

  /// No description provided for @countdownRings.
  ///
  /// In en, this message translates to:
  /// **'Countdown rings'**
  String get countdownRings;

  /// No description provided for @resetAppearance.
  ///
  /// In en, this message translates to:
  /// **'Reset appearance'**
  String get resetAppearance;

  /// No description provided for @resetAppearanceBody.
  ///
  /// In en, this message translates to:
  /// **'Theme, accent, fonts, sizes, and density go back to the defaults.'**
  String get resetAppearanceBody;

  /// Accessibility label for a theme choice swatch
  ///
  /// In en, this message translates to:
  /// **'{name} theme'**
  String themeSwatchSemantics(String name);

  /// No description provided for @formAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get formAccount;

  /// No description provided for @formAddWebsite.
  ///
  /// In en, this message translates to:
  /// **'Add website'**
  String get formAddWebsite;

  /// No description provided for @formAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get formAlgorithm;

  /// No description provided for @formAlreadyListed.
  ///
  /// In en, this message translates to:
  /// **'Already listed'**
  String get formAlreadyListed;

  /// No description provided for @formMaxWebsites.
  ///
  /// In en, this message translates to:
  /// **'At most 5 websites per account'**
  String get formMaxWebsites;

  /// No description provided for @formCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get formCounter;

  /// No description provided for @formDeviceId.
  ///
  /// In en, this message translates to:
  /// **'Device id'**
  String get formDeviceId;

  /// No description provided for @formDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get formDigits;

  /// No description provided for @formEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get formEditTitle;

  /// No description provided for @formGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get formGroup;

  /// No description provided for @formWebsitesHint.
  ///
  /// In en, this message translates to:
  /// **'Hosts a paired browser may use, like example.com'**
  String get formWebsitesHint;

  /// No description provided for @formIdentitySecret.
  ///
  /// In en, this message translates to:
  /// **'Identity secret'**
  String get formIdentitySecret;

  /// No description provided for @formIssuer.
  ///
  /// In en, this message translates to:
  /// **'Issuer'**
  String get formIssuer;

  /// No description provided for @formDeviceIdHint.
  ///
  /// In en, this message translates to:
  /// **'Looks like android: and a UUID'**
  String get formDeviceIdHint;

  /// No description provided for @formIconHint.
  ///
  /// In en, this message translates to:
  /// **'Matched from the name, or choose a letter'**
  String get formIconHint;

  /// No description provided for @formNeededForConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Needed for confirmations'**
  String get formNeededForConfirmations;

  /// No description provided for @formNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get formNote;

  /// No description provided for @formPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get formPeriod;

  /// No description provided for @formRevocationCode.
  ///
  /// In en, this message translates to:
  /// **'Revocation code'**
  String get formRevocationCode;

  /// No description provided for @formSecret.
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get formSecret;

  /// No description provided for @formSharedSecret.
  ///
  /// In en, this message translates to:
  /// **'Shared secret'**
  String get formSharedSecret;

  /// No description provided for @formSteamId.
  ///
  /// In en, this message translates to:
  /// **'Steam ID'**
  String get formSteamId;

  /// No description provided for @formInvalidHost.
  ///
  /// In en, this message translates to:
  /// **'That is not a valid host name'**
  String get formInvalidHost;

  /// No description provided for @formType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get formType;

  /// No description provided for @formWebsites.
  ///
  /// In en, this message translates to:
  /// **'Websites'**
  String get formWebsites;

  /// Icon choice: automatic match for a known service
  ///
  /// In en, this message translates to:
  /// **'Auto, {service}'**
  String formAutoService(String service);

  /// No description provided for @formAutoLetter.
  ///
  /// In en, this message translates to:
  /// **'Auto, letter'**
  String get formAutoLetter;

  /// No description provided for @iconLetterShort.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get iconLetterShort;

  /// No description provided for @hexColor.
  ///
  /// In en, this message translates to:
  /// **'Hex color'**
  String get hexColor;

  /// No description provided for @hexColorHint.
  ///
  /// In en, this message translates to:
  /// **'Use six hex digits, like d7a15e'**
  String get hexColorHint;

  /// No description provided for @useThisColor.
  ///
  /// In en, this message translates to:
  /// **'Use this color'**
  String get useThisColor;

  /// No description provided for @lightness.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get lightness;

  /// Accessibility label for an accent color choice
  ///
  /// In en, this message translates to:
  /// **'{label} accent'**
  String accentSemantics(String label);

  /// No description provided for @vaultFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The vault file could not be read'**
  String get vaultFileUnreadable;

  /// No description provided for @passphraseRequiredBrowser.
  ///
  /// In en, this message translates to:
  /// **'A passphrase is required in the browser'**
  String get passphraseRequiredBrowser;

  /// No description provided for @vaultCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the vault'**
  String get vaultCreateFailed;

  /// No description provided for @fileOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'That file could not be opened'**
  String get fileOpenFailed;

  /// No description provided for @fileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved'**
  String get fileSaveFailed;

  /// No description provided for @unlockFirst.
  ///
  /// In en, this message translates to:
  /// **'Unlock the vault first'**
  String get unlockFirst;

  /// No description provided for @setPinOrPasswordFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN or password first'**
  String get setPinOrPasswordFirst;

  /// No description provided for @deviceNoHardwareKey.
  ///
  /// In en, this message translates to:
  /// **'This device cannot talk to a hardware key'**
  String get deviceNoHardwareKey;

  /// No description provided for @touchCurrentHardwareKey.
  ///
  /// In en, this message translates to:
  /// **'Touch the current hardware key'**
  String get touchCurrentHardwareKey;

  /// No description provided for @noHardwareEnrolled.
  ///
  /// In en, this message translates to:
  /// **'No hardware key is enrolled'**
  String get noHardwareEnrolled;

  /// No description provided for @typeEraseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type ERASE to confirm'**
  String get typeEraseConfirm;

  /// No description provided for @vaultMissing.
  ///
  /// In en, this message translates to:
  /// **'Vault is missing'**
  String get vaultMissing;

  /// No description provided for @currentPassphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Current passphrase did not match'**
  String get currentPassphraseMismatch;

  /// No description provided for @browserVaultNeedsPassphrase.
  ///
  /// In en, this message translates to:
  /// **'The browser vault needs a passphrase'**
  String get browserVaultNeedsPassphrase;

  /// No description provided for @noPassphraseSet.
  ///
  /// In en, this message translates to:
  /// **'No passphrase is set'**
  String get noPassphraseSet;

  /// No description provided for @removeHardwareFirst.
  ///
  /// In en, this message translates to:
  /// **'Remove the hardware key first'**
  String get removeHardwareFirst;

  /// No description provided for @setVaultPinFirst.
  ///
  /// In en, this message translates to:
  /// **'Set a vault PIN first'**
  String get setVaultPinFirst;

  /// No description provided for @duressPinLength.
  ///
  /// In en, this message translates to:
  /// **'Duress PIN must be 4 to 12 digits'**
  String get duressPinLength;

  /// No description provided for @duressPinDifferent.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN that is different from the vault PIN'**
  String get duressPinDifferent;

  /// No description provided for @duressPinAlreadySet.
  ///
  /// In en, this message translates to:
  /// **'That duress PIN is already set'**
  String get duressPinAlreadySet;

  /// No description provided for @setPinBeforeDisguise.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN before disguising the app'**
  String get setPinBeforeDisguise;

  /// No description provided for @calculatorNeedsNumericPin.
  ///
  /// In en, this message translates to:
  /// **'Calculator disguise needs a numeric PIN'**
  String get calculatorNeedsNumericPin;

  /// No description provided for @passwordLengthError.
  ///
  /// In en, this message translates to:
  /// **'Password must be 8 to 128 characters'**
  String get passwordLengthError;

  /// No description provided for @saveFailedKeepsMemory.
  ///
  /// In en, this message translates to:
  /// **'Could not save your changes. They are kept in memory until the vault can be written. Try again or export a backup.'**
  String get saveFailedKeepsMemory;

  /// No description provided for @steamConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'Steam confirmation'**
  String get steamConfirmationTitle;

  /// No description provided for @browserApprovalAlert.
  ///
  /// In en, this message translates to:
  /// **'A paired browser is asking for approval'**
  String get browserApprovalAlert;

  /// Notification body when one Steam confirmation waits, who is the account name
  ///
  /// In en, this message translates to:
  /// **'A confirmation is waiting for {who}.'**
  String steamConfirmationWaiting(String who);

  /// Notification body when several Steam confirmations wait
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# Steam confirmation is waiting.} other{# Steam confirmations are waiting.}}'**
  String steamConfirmationsWaiting(int count);

  /// No description provided for @vaultKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The vault key is missing. Import a backup to restore it'**
  String get vaultKeyMissing;

  /// No description provided for @vaultUnreadableRestore.
  ///
  /// In en, this message translates to:
  /// **'The vault file could not be read. Import a backup to restore it.'**
  String get vaultUnreadableRestore;

  /// No description provided for @backupErrorFolderMissing.
  ///
  /// In en, this message translates to:
  /// **'The backup folder is missing'**
  String get backupErrorFolderMissing;

  /// No description provided for @backupErrorPermission.
  ///
  /// In en, this message translates to:
  /// **'The app lost permission to write in the backup folder'**
  String get backupErrorPermission;

  /// No description provided for @backupErrorVerify.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be verified after writing'**
  String get backupErrorVerify;

  /// No description provided for @backupErrorWrite.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be written'**
  String get backupErrorWrite;

  /// No description provided for @importTooMany.
  ///
  /// In en, this message translates to:
  /// **'That file has too many accounts'**
  String get importTooMany;

  /// No description provided for @importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read'**
  String get importUnreadable;

  /// No description provided for @importFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That file is too large'**
  String get importFileTooLarge;

  /// No description provided for @importNeedsHardwareKey.
  ///
  /// In en, this message translates to:
  /// **'That backup needs the hardware key it was written with'**
  String get importNeedsHardwareKey;

  /// No description provided for @importWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password did not open the backup'**
  String get importWrongPassword;

  /// No description provided for @importFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'That file is empty'**
  String get importFileEmpty;

  /// No description provided for @importImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That image is too large'**
  String get importImageTooLarge;

  /// No description provided for @importNoQr.
  ///
  /// In en, this message translates to:
  /// **'No QR code was found in that image'**
  String get importNoQr;

  /// No description provided for @importQrNotAccount.
  ///
  /// In en, this message translates to:
  /// **'That QR code is not an account link'**
  String get importQrNotAccount;

  /// No description provided for @importBackupNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Backup has no accounts'**
  String get importBackupNoAccounts;

  /// No description provided for @importFormatUnsupported.
  ///
  /// In en, this message translates to:
  /// **'That file format is not supported'**
  String get importFormatUnsupported;

  /// No description provided for @importNoLinks.
  ///
  /// In en, this message translates to:
  /// **'No account links were found'**
  String get importNoLinks;

  /// No description provided for @importNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts were found'**
  String get importNoAccounts;

  /// No description provided for @importMigrationNoData.
  ///
  /// In en, this message translates to:
  /// **'Migration link had no data'**
  String get importMigrationNoData;

  /// No description provided for @importNotOtpauth.
  ///
  /// In en, this message translates to:
  /// **'Link is not an otpauth link'**
  String get importNotOtpauth;

  /// No description provided for @importNoSecret.
  ///
  /// In en, this message translates to:
  /// **'Link has no secret'**
  String get importNoSecret;

  /// No description provided for @importMigrationNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Migration link had no accounts'**
  String get importMigrationNoAccounts;

  /// No description provided for @importMigrationNoSecret.
  ///
  /// In en, this message translates to:
  /// **'Migration entry had no secret'**
  String get importMigrationNoSecret;

  /// No description provided for @importAegisIncomplete.
  ///
  /// In en, this message translates to:
  /// **'That Aegis file is incomplete'**
  String get importAegisIncomplete;

  /// No description provided for @importAegisNoSlot.
  ///
  /// In en, this message translates to:
  /// **'That Aegis file has no password slot'**
  String get importAegisNoSlot;

  /// No description provided for @importAegisUnsupported.
  ///
  /// In en, this message translates to:
  /// **'That Aegis file uses unsupported parameters'**
  String get importAegisUnsupported;

  /// No description provided for @importAegisNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'That Aegis file has no accounts'**
  String get importAegisNoAccounts;

  /// No description provided for @importTwofasIncomplete.
  ///
  /// In en, this message translates to:
  /// **'That 2FAS file is incomplete'**
  String get importTwofasIncomplete;

  /// No description provided for @importTwofasNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'That 2FAS file has no accounts'**
  String get importTwofasNoAccounts;

  /// No description provided for @importBitwardenLocked.
  ///
  /// In en, this message translates to:
  /// **'This Bitwarden export is locked to its account. Export a password protected file instead'**
  String get importBitwardenLocked;

  /// No description provided for @importBitwardenUnsupported.
  ///
  /// In en, this message translates to:
  /// **'That Bitwarden file uses unsupported parameters'**
  String get importBitwardenUnsupported;

  /// No description provided for @importBitwardenUnknownKdf.
  ///
  /// In en, this message translates to:
  /// **'That Bitwarden file uses an unknown key derivation'**
  String get importBitwardenUnknownKdf;

  /// No description provided for @importBitwardenIncomplete.
  ///
  /// In en, this message translates to:
  /// **'That Bitwarden file is incomplete'**
  String get importBitwardenIncomplete;

  /// No description provided for @importBitwardenNoCodes.
  ///
  /// In en, this message translates to:
  /// **'That Bitwarden file has no accounts with codes'**
  String get importBitwardenNoCodes;

  /// No description provided for @importBitwardenEncType.
  ///
  /// In en, this message translates to:
  /// **'That Bitwarden file uses an unsupported encryption type'**
  String get importBitwardenEncType;

  /// No description provided for @importTruncated.
  ///
  /// In en, this message translates to:
  /// **'That file is truncated'**
  String get importTruncated;

  /// No description provided for @importProtonNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'That Proton backup has no accounts'**
  String get importProtonNoAccounts;

  /// No description provided for @importProtonIncomplete.
  ///
  /// In en, this message translates to:
  /// **'That Proton backup is incomplete'**
  String get importProtonIncomplete;

  /// No description provided for @importProtonVersion.
  ///
  /// In en, this message translates to:
  /// **'That Proton backup version is not supported'**
  String get importProtonVersion;

  /// No description provided for @importLinkSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped a link that could not be read'**
  String get importLinkSkipped;

  /// No description provided for @importFmtSigilbox.
  ///
  /// In en, this message translates to:
  /// **'Sigilbox backups and seed files'**
  String get importFmtSigilbox;

  /// No description provided for @importFmtAegis.
  ///
  /// In en, this message translates to:
  /// **'Aegis, plain and encrypted'**
  String get importFmtAegis;

  /// No description provided for @importFmtAndotp.
  ///
  /// In en, this message translates to:
  /// **'andOTP, plain and encrypted'**
  String get importFmtAndotp;

  /// No description provided for @importFmtTwofas.
  ///
  /// In en, this message translates to:
  /// **'2FAS, plain and encrypted'**
  String get importFmtTwofas;

  /// No description provided for @importFmtStratum.
  ///
  /// In en, this message translates to:
  /// **'Stratum (Authenticator Pro), plain and encrypted'**
  String get importFmtStratum;

  /// No description provided for @importFmtProton.
  ///
  /// In en, this message translates to:
  /// **'Proton Authenticator, plain and encrypted'**
  String get importFmtProton;

  /// No description provided for @importFmtBitwarden.
  ///
  /// In en, this message translates to:
  /// **'Bitwarden JSON, plain and password protected'**
  String get importFmtBitwarden;

  /// No description provided for @importFmtFreeotp.
  ///
  /// In en, this message translates to:
  /// **'FreeOTP+ JSON'**
  String get importFmtFreeotp;

  /// No description provided for @importFmtRaivo.
  ///
  /// In en, this message translates to:
  /// **'Raivo JSON'**
  String get importFmtRaivo;

  /// No description provided for @importFmtGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Authenticator migration links'**
  String get importFmtGoogle;

  /// No description provided for @importFmtSteam.
  ///
  /// In en, this message translates to:
  /// **'Steam maFiles'**
  String get importFmtSteam;

  /// No description provided for @importFmtOtpauth.
  ///
  /// In en, this message translates to:
  /// **'otpauth links and plain text lists (ente Auth, WinAuth and others)'**
  String get importFmtOtpauth;

  /// No description provided for @importFmtQr.
  ///
  /// In en, this message translates to:
  /// **'QR code images (screenshots and photos of setup codes)'**
  String get importFmtQr;

  /// No description provided for @stfIfSteamAskedYouTo.
  ///
  /// In en, this message translates to:
  /// **'If Steam asked you to approve this sign-in, accept it in the Steam app. Sigilbox waits here until Steam answers.'**
  String get stfIfSteamAskedYouTo;

  /// No description provided for @stfSteamGuardNowLivesIn.
  ///
  /// In en, this message translates to:
  /// **'Steam Guard now lives in Sigilbox. The previous authenticator will stop making codes. Keep the revocation code somewhere else.'**
  String get stfSteamGuardNowLivesIn;

  /// No description provided for @stfRevocationCode.
  ///
  /// In en, this message translates to:
  /// **'Revocation code'**
  String get stfRevocationCode;

  /// No description provided for @stfRevocationCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Revocation code copied'**
  String get stfRevocationCodeCopied;

  /// No description provided for @stcConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Confirmations'**
  String get stcConfirmations;

  /// No description provided for @stcSteamStillNeedsTheSms.
  ///
  /// In en, this message translates to:
  /// **'Steam still needs the SMS code before this authenticator is finished. The revocation code is on the setup screen.'**
  String get stcSteamStillNeedsTheSms;

  /// No description provided for @stcFinishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get stcFinishSetup;

  /// No description provided for @stcSetUpSteamGuard.
  ///
  /// In en, this message translates to:
  /// **'Set up Steam Guard'**
  String get stcSetUpSteamGuard;

  /// No description provided for @stcSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get stcSignIn;

  /// No description provided for @stcSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get stcSignInAgain;

  /// No description provided for @stcAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get stcAllow;

  /// No description provided for @stcDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get stcDeny;

  /// No description provided for @stcThatAccountIsNoLonger.
  ///
  /// In en, this message translates to:
  /// **'That account is no longer in the vault'**
  String get stcThatAccountIsNoLonger;

  /// No description provided for @stcTheBrowserCannotCallSteam.
  ///
  /// In en, this message translates to:
  /// **'The browser cannot call Steam. Open Sigilbox on a phone or desktop to allow or deny confirmations. Codes still work here.'**
  String get stcTheBrowserCannotCallSteam;

  /// No description provided for @stcNothingIsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting.'**
  String get stcNothingIsWaiting;

  /// No description provided for @stcRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get stcRefresh;

  /// No description provided for @stqApproveASignIn.
  ///
  /// In en, this message translates to:
  /// **'Approve a sign-in'**
  String get stqApproveASignIn;

  /// No description provided for @stqScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get stqScanQr;

  /// No description provided for @stqLookUpSignIn.
  ///
  /// In en, this message translates to:
  /// **'Look up sign-in'**
  String get stqLookUpSignIn;

  /// No description provided for @stqApproveAnother.
  ///
  /// In en, this message translates to:
  /// **'Approve another'**
  String get stqApproveAnother;

  /// No description provided for @stqTheBrowserCannotCallSteam.
  ///
  /// In en, this message translates to:
  /// **'The browser cannot call Steam. Open Sigilbox on a phone or desktop to approve a QR sign-in. Codes still work here.'**
  String get stqTheBrowserCannotCallSteam;

  /// No description provided for @stqThisNetworkHasSignedIn.
  ///
  /// In en, this message translates to:
  /// **'This network has signed in before.'**
  String get stqThisNetworkHasSignedIn;

  /// No description provided for @stcAllowOrDenyFor.
  ///
  /// In en, this message translates to:
  /// **'Allow or deny what Steam is waiting on for {account}.'**
  String stcAllowOrDenyFor(String account);

  /// No description provided for @stqScanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code Steam shows on the other device. This signs {account} in there. Check the place before you allow it.'**
  String stqScanQrHint(String account);

  /// No description provided for @stqSignInOnceHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in once so Sigilbox can approve a QR sign-in for {account}. The password is sent to Steam and is not stored.'**
  String stqSignInOnceHint(String account);

  /// No description provided for @synScanTheQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code'**
  String get synScanTheQrCode;

  /// No description provided for @synPair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get synPair;

  /// No description provided for @synSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get synSyncNow;

  /// No description provided for @synNameForExampleHome.
  ///
  /// In en, this message translates to:
  /// **'Name, for example Home'**
  String get synNameForExampleHome;

  /// No description provided for @synPairedTheFirstSyncIs.
  ///
  /// In en, this message translates to:
  /// **'Paired. The first sync is running.'**
  String get synPairedTheFirstSyncIs;

  /// No description provided for @synApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get synApply;

  /// No description provided for @synNoPairedDevicesYet.
  ///
  /// In en, this message translates to:
  /// **'No paired devices yet'**
  String get synNoPairedDevicesYet;

  /// No description provided for @synTurnsOffSyncAndRemoves.
  ///
  /// In en, this message translates to:
  /// **'Turns off sync and removes every pairing'**
  String get synTurnsOffSyncAndRemoves;

  /// No description provided for @synNumbersMatch.
  ///
  /// In en, this message translates to:
  /// **'Numbers match'**
  String get synNumbersMatch;

  /// No description provided for @synShownToDevicesYouPair.
  ///
  /// In en, this message translates to:
  /// **'Shown to devices you pair with'**
  String get synShownToDevicesYouPair;

  /// No description provided for @synItWillNeedToPair.
  ///
  /// In en, this message translates to:
  /// **'It will need to pair again before it can sync.'**
  String get synItWillNeedToPair;

  /// No description provided for @synForgetDevice.
  ///
  /// In en, this message translates to:
  /// **'Forget device?'**
  String get synForgetDevice;

  /// No description provided for @synSyncCopiesYourWholeVault.
  ///
  /// In en, this message translates to:
  /// **'Sync copies your whole vault, including Steam login tokens, to devices you pair. It is encrypted end to end over your local network. There are no servers and no cloud. Sync only runs while the app is open and the vault is unlocked.'**
  String get synSyncCopiesYourWholeVault;

  /// No description provided for @synAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto sync'**
  String get synAutoSync;

  /// No description provided for @synYourWholeVaultIncludingSteam.
  ///
  /// In en, this message translates to:
  /// **'Your whole vault, including Steam login tokens, will go to devices you pair. Encrypted end to end over your local network. No servers, no cloud.'**
  String get synYourWholeVaultIncludingSteam;

  /// No description provided for @synSyncIsNotAvailableIn.
  ///
  /// In en, this message translates to:
  /// **'Sync is not available in the browser. Use the Android, Linux or desktop app.'**
  String get synSyncIsNotAvailableIn;

  /// No description provided for @synDoesThisNumberMatchOn.
  ///
  /// In en, this message translates to:
  /// **'Does this number match on both devices?'**
  String get synDoesThisNumberMatchOn;

  /// No description provided for @synSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get synSync;

  /// No description provided for @synWhileAPairedDeviceIs.
  ///
  /// In en, this message translates to:
  /// **'While a paired device is reachable'**
  String get synWhileAPairedDeviceIs;

  /// No description provided for @synRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get synRemove;

  /// No description provided for @synShowCodeOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Show code on this device'**
  String get synShowCodeOnThisDevice;

  /// No description provided for @synTurnOnSync.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync?'**
  String get synTurnOnSync;

  /// No description provided for @synIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get synIgnore;

  /// No description provided for @synConnectByAddress.
  ///
  /// In en, this message translates to:
  /// **'Connect by address'**
  String get synConnectByAddress;

  /// No description provided for @synTurnOffSync.
  ///
  /// In en, this message translates to:
  /// **'Turn off sync'**
  String get synTurnOffSync;

  /// No description provided for @synShowACodeOrEnter.
  ///
  /// In en, this message translates to:
  /// **'Show a code or enter one'**
  String get synShowACodeOrEnter;

  /// No description provided for @synTrustThisNetwork.
  ///
  /// In en, this message translates to:
  /// **'Trust this network'**
  String get synTrustThisNetwork;

  /// No description provided for @synForgetAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Forget all devices'**
  String get synForgetAllDevices;

  /// No description provided for @synApplyDeletions.
  ///
  /// In en, this message translates to:
  /// **'Apply deletions?'**
  String get synApplyDeletions;

  /// No description provided for @synNameOrLeaveEmptyTo.
  ///
  /// In en, this message translates to:
  /// **'Name, or leave empty to skip'**
  String get synNameOrLeaveEmptyTo;

  /// No description provided for @synEnterACode.
  ///
  /// In en, this message translates to:
  /// **'Enter a code'**
  String get synEnterACode;

  /// No description provided for @synForget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get synForget;

  /// No description provided for @synTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get synTurnOn;

  /// No description provided for @synPairADevice.
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get synPairADevice;

  /// No description provided for @synPairedDevicesAreKept.
  ///
  /// In en, this message translates to:
  /// **'Paired devices are kept'**
  String get synPairedDevicesAreKept;

  /// No description provided for @brsForget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get brsForget;

  /// No description provided for @brsDoesThisNumberMatchIn.
  ///
  /// In en, this message translates to:
  /// **'Does this number match in the extension?'**
  String get brsDoesThisNumberMatchIn;

  /// No description provided for @brsPairedTheBrowserCanNow.
  ///
  /// In en, this message translates to:
  /// **'Paired. The browser can now ask for codes.'**
  String get brsPairedTheBrowserCanNow;

  /// No description provided for @brsSixWordsOrAQr.
  ///
  /// In en, this message translates to:
  /// **'Six words or a QR code, works once'**
  String get brsSixWordsOrAQr;

  /// No description provided for @brsRelayAddress.
  ///
  /// In en, this message translates to:
  /// **'Relay address'**
  String get brsRelayAddress;

  /// No description provided for @brsBrowsersOnThisDeviceReach.
  ///
  /// In en, this message translates to:
  /// **'Browsers on this device reach the app at 127.0.0.1'**
  String get brsBrowsersOnThisDeviceReach;

  /// No description provided for @brsOnlyTheCurrentCodeIs.
  ///
  /// In en, this message translates to:
  /// **'Only the current code is sent, inside the encrypted channel. The secret never leaves the vault.'**
  String get brsOnlyTheCurrentCodeIs;

  /// No description provided for @brsPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get brsPort;

  /// No description provided for @brsThisHostNameIsShown.
  ///
  /// In en, this message translates to:
  /// **'This host name is shown as punycode because it contains characters that can imitate other letters. Check it carefully.'**
  String get brsThisHostNameIsShown;

  /// No description provided for @brsTheBrowserBridgeNeedsA.
  ///
  /// In en, this message translates to:
  /// **'The browser bridge needs a local server, which the web build cannot run. Use the desktop or mobile app.'**
  String get brsTheBrowserBridgeNeedsA;

  /// No description provided for @brsNothingYetRequestsShowHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Requests show here while the app runs.'**
  String get brsNothingYetRequestsShowHere;

  /// No description provided for @brsBrowserBridge.
  ///
  /// In en, this message translates to:
  /// **'Browser bridge'**
  String get brsBrowserBridge;

  /// No description provided for @brsLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get brsLocal;

  /// No description provided for @brsNoBrowsersPairedYet.
  ///
  /// In en, this message translates to:
  /// **'No browsers paired yet'**
  String get brsNoBrowsersPairedYet;

  /// No description provided for @brsDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get brsDecline;

  /// No description provided for @brsRelay.
  ///
  /// In en, this message translates to:
  /// **'Relay'**
  String get brsRelay;

  /// No description provided for @brsPairingDidNotFinishTry.
  ///
  /// In en, this message translates to:
  /// **'Pairing did not finish. Try again.'**
  String get brsPairingDidNotFinishTry;

  /// No description provided for @brsBrowserExtension.
  ///
  /// In en, this message translates to:
  /// **'Browser extension'**
  String get brsBrowserExtension;

  /// No description provided for @brsBrowsersOnYourTrustedSync.
  ///
  /// In en, this message translates to:
  /// **'Browsers on your trusted sync networks can reach the app. Never on cellular or VPN'**
  String get brsBrowsersOnYourTrustedSync;

  /// No description provided for @brsPairABrowser.
  ///
  /// In en, this message translates to:
  /// **'Pair a browser'**
  String get brsPairABrowser;

  /// No description provided for @brsTrustedNetworks.
  ///
  /// In en, this message translates to:
  /// **'Trusted networks'**
  String get brsTrustedNetworks;

  /// No description provided for @synTurnOnSyncAction.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync'**
  String get synTurnOnSyncAction;

  /// No description provided for @steamAccountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Account name is not valid'**
  String get steamAccountInvalid;

  /// No description provided for @steamPasswordInvalid.
  ///
  /// In en, this message translates to:
  /// **'Password is not valid'**
  String get steamPasswordInvalid;

  /// No description provided for @steamGuardCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Steam Guard code is not valid'**
  String get steamGuardCodeInvalid;

  /// No description provided for @steamDeviceIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Device id is not valid'**
  String get steamDeviceIdInvalid;

  /// No description provided for @steamSmsCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'SMS code is not valid'**
  String get steamSmsCodeInvalid;

  /// No description provided for @steamSmsRejected.
  ///
  /// In en, this message translates to:
  /// **'That SMS code was not accepted'**
  String get steamSmsRejected;

  /// No description provided for @steamActivateFailed.
  ///
  /// In en, this message translates to:
  /// **'Steam did not activate the authenticator'**
  String get steamActivateFailed;

  /// No description provided for @steamTimeMissing.
  ///
  /// In en, this message translates to:
  /// **'Steam did not return the time'**
  String get steamTimeMissing;

  /// No description provided for @steamQrNotSignin.
  ///
  /// In en, this message translates to:
  /// **'That QR code is not a Steam sign-in.'**
  String get steamQrNotSignin;

  /// No description provided for @steamSigninRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam did not accept that sign-in.'**
  String get steamSigninRejected;

  /// No description provided for @steamConfirmationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Confirmation is not valid'**
  String get steamConfirmationInvalid;

  /// No description provided for @steamSigninNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Sign-in has not started'**
  String get steamSigninNotStarted;

  /// No description provided for @steamSharedSecretMissing.
  ///
  /// In en, this message translates to:
  /// **'Shared secret is missing'**
  String get steamSharedSecretMissing;

  /// No description provided for @steamIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Steam ID is not valid'**
  String get steamIdInvalid;

  /// No description provided for @steamIdentitySecretMissing.
  ///
  /// In en, this message translates to:
  /// **'Identity secret is missing'**
  String get steamIdentitySecretMissing;

  /// No description provided for @steamTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Time is not valid'**
  String get steamTimeInvalid;

  /// No description provided for @steamSessionMissing.
  ///
  /// In en, this message translates to:
  /// **'Steam session is missing'**
  String get steamSessionMissing;

  /// No description provided for @steamKeyRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam rejected the sign-in key'**
  String get steamKeyRejected;

  /// No description provided for @steamPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password is too long'**
  String get steamPasswordTooLong;

  /// No description provided for @steamEncryptionFailed.
  ///
  /// In en, this message translates to:
  /// **'Password encryption failed'**
  String get steamEncryptionFailed;

  /// No description provided for @steamRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Steam did not refresh the session'**
  String get steamRefreshFailed;

  /// No description provided for @steamQrRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam rejected that sign-in QR.'**
  String get steamQrRejected;

  /// No description provided for @steamResponseRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam response was rejected'**
  String get steamResponseRejected;

  /// No description provided for @steamAuthResponseRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam authenticator response was rejected'**
  String get steamAuthResponseRejected;

  /// No description provided for @steamSigninAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to load confirmations.'**
  String get steamSigninAgain;

  /// No description provided for @steamSigninUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Steam did not finish the sign-in'**
  String get steamSigninUnfinished;

  /// No description provided for @steamUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Steam could not be reached'**
  String get steamUnreachable;

  /// No description provided for @steamRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam rejected the request ({detail})'**
  String steamRequestRejected(String detail);

  /// No description provided for @steamAlreadyHasAuth.
  ///
  /// In en, this message translates to:
  /// **'Steam already has an authenticator on this account. Remove it, or finish its SMS code, then try again.'**
  String get steamAlreadyHasAuth;

  /// No description provided for @steamAskedAgain.
  ///
  /// In en, this message translates to:
  /// **'Steam asked for another authenticator code. Try the SMS code again.'**
  String get steamAskedAgain;

  /// No description provided for @steamDidNotAdd.
  ///
  /// In en, this message translates to:
  /// **'Steam did not add the authenticator. Remove the old one, or finish its SMS code, then try again.'**
  String get steamDidNotAdd;

  /// No description provided for @steamSigninUnfinishedApprove.
  ///
  /// In en, this message translates to:
  /// **'Steam did not finish the sign-in. Approve it in the Steam app, or try again.'**
  String get steamSigninUnfinishedApprove;

  /// No description provided for @steamNoConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Steam did not return confirmations. Sign in again.'**
  String get steamNoConfirmations;

  /// No description provided for @steamRateLimitSetup.
  ///
  /// In en, this message translates to:
  /// **'Steam is rate limiting authenticator setup. Wait and try again.'**
  String get steamRateLimitSetup;

  /// No description provided for @steamRateLimitApproval.
  ///
  /// In en, this message translates to:
  /// **'Steam is rate limiting sign-in approval. Wait and try again.'**
  String get steamRateLimitApproval;

  /// No description provided for @steamQrExpired.
  ///
  /// In en, this message translates to:
  /// **'That sign-in QR expired. Refresh it on the other device and scan again.'**
  String get steamQrExpired;

  /// No description provided for @steamSessionExpiredSms.
  ///
  /// In en, this message translates to:
  /// **'The Steam session expired. Sign in again, then finish the SMS code.'**
  String get steamSessionExpiredSms;

  /// No description provided for @steamSessionExpiredQr.
  ///
  /// In en, this message translates to:
  /// **'The Steam session expired. Sign in again, then scan the QR code.'**
  String get steamSessionExpiredQr;

  /// No description provided for @steamRequestUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Steam could not finish that request'**
  String get steamRequestUnfinished;

  /// No description provided for @steamAuthRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam rejected the authenticator request'**
  String get steamAuthRejected;

  /// No description provided for @steamCodeMismatch.
  ///
  /// In en, this message translates to:
  /// **'The authenticator code did not match. Try again.'**
  String get steamCodeMismatch;

  /// No description provided for @steamAllowFailed.
  ///
  /// In en, this message translates to:
  /// **'Steam did not allow the confirmation'**
  String get steamAllowFailed;

  /// No description provided for @steamDenyFailed.
  ///
  /// In en, this message translates to:
  /// **'Steam did not deny the confirmation'**
  String get steamDenyFailed;

  /// No description provided for @steamSigninRejectedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Steam rejected the sign-in'**
  String get steamSigninRejectedGeneric;

  /// No description provided for @steamAddressRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam address was rejected'**
  String get steamAddressRejected;

  /// No description provided for @steamRedirectRejected.
  ///
  /// In en, this message translates to:
  /// **'Steam redirected away from the request'**
  String get steamRedirectRejected;

  /// No description provided for @steamNativeOnly.
  ///
  /// In en, this message translates to:
  /// **'Steam enrollment, confirmations, and QR sign-in run in the phone and desktop apps'**
  String get steamNativeOnly;

  /// No description provided for @steamServerMessage.
  ///
  /// In en, this message translates to:
  /// **'{detail}'**
  String steamServerMessage(String detail);

  /// No description provided for @steamResponseTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Steam response was too large'**
  String get steamResponseTooLarge;

  /// No description provided for @steamUnreachableGeneric.
  ///
  /// In en, this message translates to:
  /// **'Steam could not be reached'**
  String get steamUnreachableGeneric;

  /// No description provided for @steamAccountGone.
  ///
  /// In en, this message translates to:
  /// **'That Steam account is no longer in the vault'**
  String get steamAccountGone;

  /// No description provided for @syncErrNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Sync is turned off'**
  String get syncErrNotEnabled;

  /// No description provided for @syncErrLocked.
  ///
  /// In en, this message translates to:
  /// **'Unlock the vault to sync'**
  String get syncErrLocked;

  /// No description provided for @syncErrNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'No network is available'**
  String get syncErrNoNetwork;

  /// No description provided for @syncErrNetworkNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This network is not trusted for sync'**
  String get syncErrNetworkNotAllowed;

  /// No description provided for @syncErrPeerNotFound.
  ///
  /// In en, this message translates to:
  /// **'The other device was not found'**
  String get syncErrPeerNotFound;

  /// No description provided for @syncErrPeerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The other device could not be reached'**
  String get syncErrPeerUnreachable;

  /// No description provided for @syncErrAuthFailed.
  ///
  /// In en, this message translates to:
  /// **'The other device could not be verified'**
  String get syncErrAuthFailed;

  /// No description provided for @syncErrVersionMismatch.
  ///
  /// In en, this message translates to:
  /// **'The other device runs an incompatible version'**
  String get syncErrVersionMismatch;

  /// No description provided for @syncErrTimeout.
  ///
  /// In en, this message translates to:
  /// **'The sync timed out'**
  String get syncErrTimeout;

  /// No description provided for @syncErrTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The sync data was too large'**
  String get syncErrTooLarge;

  /// No description provided for @syncErrMergeNeedsConfirm.
  ///
  /// In en, this message translates to:
  /// **'The sync wants to delete many accounts'**
  String get syncErrMergeNeedsConfirm;

  /// No description provided for @syncErrPairingExpired.
  ///
  /// In en, this message translates to:
  /// **'The pairing code expired'**
  String get syncErrPairingExpired;

  /// No description provided for @syncErrPairingFailed.
  ///
  /// In en, this message translates to:
  /// **'The pairing code did not match'**
  String get syncErrPairingFailed;

  /// No description provided for @syncErrCancelled.
  ///
  /// In en, this message translates to:
  /// **'The sync was cancelled'**
  String get syncErrCancelled;

  /// No description provided for @syncErrInternal.
  ///
  /// In en, this message translates to:
  /// **'The sync failed'**
  String get syncErrInternal;

  /// No description provided for @syncHintNetworkNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Trust this network below, or connect to a trusted one'**
  String get syncHintNetworkNotAllowed;

  /// No description provided for @syncHintNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'Join a wifi or ethernet network'**
  String get syncHintNoNetwork;

  /// No description provided for @syncPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get syncPaused;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @syncLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String syncLastSync(String time);

  /// No description provided for @syncNoSyncYet.
  ///
  /// In en, this message translates to:
  /// **'No sync yet'**
  String get syncNoSyncYet;

  /// No description provided for @comfortAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask every time'**
  String get comfortAsk;

  /// No description provided for @comfortActive.
  ///
  /// In en, this message translates to:
  /// **'Only while Sigilbox is open and active'**
  String get comfortActive;

  /// No description provided for @comfortUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Whenever the vault is unlocked'**
  String get comfortUnlocked;

  /// No description provided for @comfortAskSub.
  ///
  /// In en, this message translates to:
  /// **'Every code request shows an approval prompt here'**
  String get comfortAskSub;

  /// No description provided for @comfortActiveSub.
  ///
  /// In en, this message translates to:
  /// **'Linked sites are answered automatically while the app is in front'**
  String get comfortActiveSub;

  /// No description provided for @comfortUnlockedSub.
  ///
  /// In en, this message translates to:
  /// **'Linked sites are answered even in the background. Only use this for a browser you fully trust'**
  String get comfortUnlockedSub;

  /// No description provided for @brAuditCodeServed.
  ///
  /// In en, this message translates to:
  /// **'code served'**
  String get brAuditCodeServed;

  /// No description provided for @brAuditLinkDenied.
  ///
  /// In en, this message translates to:
  /// **'link denied'**
  String get brAuditLinkDenied;

  /// No description provided for @brAuditLinked.
  ///
  /// In en, this message translates to:
  /// **'linked'**
  String get brAuditLinked;

  /// No description provided for @brAuditDeniedLocked.
  ///
  /// In en, this message translates to:
  /// **'denied, vault locked'**
  String get brAuditDeniedLocked;

  /// No description provided for @brAuditDeniedDeclined.
  ///
  /// In en, this message translates to:
  /// **'denied, declined'**
  String get brAuditDeniedDeclined;

  /// No description provided for @brAuditDeniedInactive.
  ///
  /// In en, this message translates to:
  /// **'denied, inactive'**
  String get brAuditDeniedInactive;

  /// No description provided for @brAuditDeniedUnlinked.
  ///
  /// In en, this message translates to:
  /// **'denied, site not linked'**
  String get brAuditDeniedUnlinked;

  /// No description provided for @brAuditDeniedRate.
  ///
  /// In en, this message translates to:
  /// **'denied, rate limited'**
  String get brAuditDeniedRate;

  /// No description provided for @brAuditDeniedUnsupported.
  ///
  /// In en, this message translates to:
  /// **'denied, unsupported'**
  String get brAuditDeniedUnsupported;

  /// No description provided for @wordNumber.
  ///
  /// In en, this message translates to:
  /// **'word {n}'**
  String wordNumber(int n);

  /// No description provided for @pairingWith.
  ///
  /// In en, this message translates to:
  /// **'with {name}'**
  String pairingWith(String name);

  /// No description provided for @promptAccount.
  ///
  /// In en, this message translates to:
  /// **'Account: {label}'**
  String promptAccount(String label);

  /// No description provided for @brWantsLink.
  ///
  /// In en, this message translates to:
  /// **'{browser} wants to link this account to:'**
  String brWantsLink(String browser);

  /// No description provided for @brAsksCode.
  ///
  /// In en, this message translates to:
  /// **'{browser} asks for the current code for use on:'**
  String brAsksCode(String browser);

  /// No description provided for @brAuditLine.
  ///
  /// In en, this message translates to:
  /// **'{host} · {result}'**
  String brAuditLine(String host, String result);

  /// No description provided for @brAuditSub.
  ///
  /// In en, this message translates to:
  /// **'{browser} · {time}'**
  String brAuditSub(String browser, String time);

  /// No description provided for @brPortUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Port {port} is not available on this device'**
  String brPortUnavailable(int port);

  /// No description provided for @brLanBindFailed.
  ///
  /// In en, this message translates to:
  /// **'The LAN listener could not bind on this network'**
  String get brLanBindFailed;

  /// No description provided for @disguiseSearchEvents.
  ///
  /// In en, this message translates to:
  /// **'Search events'**
  String get disguiseSearchEvents;

  /// No description provided for @stfAccountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get stfAccountNameLabel;

  /// No description provided for @synDeviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get synDeviceName;

  /// No description provided for @synTrustNetworkAutoSync.
  ///
  /// In en, this message translates to:
  /// **'Trust this network for auto sync?'**
  String get synTrustNetworkAutoSync;

  /// No description provided for @brTurnOnBridge.
  ///
  /// In en, this message translates to:
  /// **'Turn on the browser bridge?'**
  String get brTurnOnBridge;

  /// No description provided for @brRelayAddress.
  ///
  /// In en, this message translates to:
  /// **'Relay address'**
  String get brRelayAddress;

  /// No description provided for @brPairedBrowsers.
  ///
  /// In en, this message translates to:
  /// **'Paired browsers'**
  String get brPairedBrowsers;

  /// No description provided for @brRecentRequests.
  ///
  /// In en, this message translates to:
  /// **'Recent requests'**
  String get brRecentRequests;

  /// Per-peer sync status line. details is empty or a localized suffix like error or merge summary, already punctuated.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}{details}'**
  String syncLastSyncFull(String time, String details);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# added} other{# added}}'**
  String synMergeAdded(int count);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# updated} other{# updated}}'**
  String synMergeUpdated(int count);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# removed} other{# removed}}'**
  String synMergeRemoved(int count);

  /// No description provided for @synNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get synNoChanges;

  /// No description provided for @synJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get synJustNow;

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# min ago} other{# min ago}}'**
  String synMinutesAgo(int count);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# h ago} other{# h ago}}'**
  String synHoursAgo(int count);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# d ago} other{# d ago}}'**
  String synDaysAgo(int count);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The other device deleted # account. Apply the same deletions here, or ignore them.} other{The other device deleted # accounts. Apply the same deletions here, or ignore them.}}'**
  String synDeletedAccountsApply(int count);

  /// No description provided for @synPairedDevicesHeader.
  ///
  /// In en, this message translates to:
  /// **'Paired devices'**
  String get synPairedDevicesHeader;

  /// No description provided for @synAllowedNetworks.
  ///
  /// In en, this message translates to:
  /// **'Allowed networks'**
  String get synAllowedNetworks;

  /// No description provided for @synNetworkAlreadyTrusted.
  ///
  /// In en, this message translates to:
  /// **'This network is already trusted'**
  String get synNetworkAlreadyTrusted;

  /// No description provided for @synAutoSyncOnlyTrusted.
  ///
  /// In en, this message translates to:
  /// **'Auto sync only runs on trusted networks'**
  String get synAutoSyncOnlyTrusted;

  /// No description provided for @synOnlyWifiEthernet.
  ///
  /// In en, this message translates to:
  /// **'Only available on wifi or ethernet, never on cellular or VPN'**
  String get synOnlyWifiEthernet;

  /// No description provided for @synNetworkFallback.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get synNetworkFallback;

  /// No description provided for @synCurrentNetwork.
  ///
  /// In en, this message translates to:
  /// **'Current network'**
  String get synCurrentNetwork;

  /// No description provided for @synTrusted.
  ///
  /// In en, this message translates to:
  /// **'Trusted'**
  String get synTrusted;

  /// No description provided for @synTurnOffHeader.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get synTurnOffHeader;

  /// No description provided for @synReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get synReady;

  /// No description provided for @synLookingForOther.
  ///
  /// In en, this message translates to:
  /// **'Looking for the other device'**
  String get synLookingForOther;

  /// No description provided for @synSyncingState.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get synSyncingState;

  /// No description provided for @synOnTrustedNetwork.
  ///
  /// In en, this message translates to:
  /// **'On a trusted network'**
  String get synOnTrustedNetwork;

  /// No description provided for @synPairingWorksNoTrust.
  ///
  /// In en, this message translates to:
  /// **'Pairing works on this network. Auto sync needs trust.'**
  String get synPairingWorksNoTrust;

  /// No description provided for @synBothDevicesOpen.
  ///
  /// In en, this message translates to:
  /// **'Both devices must be open, unlocked and on the same network'**
  String get synBothDevicesOpen;

  /// No description provided for @synRemoveTrustedNetworkQ.
  ///
  /// In en, this message translates to:
  /// **'Remove trusted network?'**
  String get synRemoveTrustedNetworkQ;

  /// No description provided for @synAutoSyncNoLongerRuns.
  ///
  /// In en, this message translates to:
  /// **'Automatic sync will no longer run on this network.'**
  String get synAutoSyncNoLongerRuns;

  /// No description provided for @synForgetAllDevicesQ.
  ///
  /// In en, this message translates to:
  /// **'Forget all devices?'**
  String get synForgetAllDevicesQ;

  /// No description provided for @synTurnOffSyncQ.
  ///
  /// In en, this message translates to:
  /// **'Turn off sync?'**
  String get synTurnOffSyncQ;

  /// No description provided for @synEveryPairingRemoved.
  ///
  /// In en, this message translates to:
  /// **'Every pairing is removed. Devices will need to pair again.'**
  String get synEveryPairingRemoved;

  /// No description provided for @synSyncStopsPairingsKept.
  ///
  /// In en, this message translates to:
  /// **'Sync stops. Pairings are kept for next time.'**
  String get synSyncStopsPairingsKept;

  /// No description provided for @synForgetAll.
  ///
  /// In en, this message translates to:
  /// **'Forget all'**
  String get synForgetAll;

  /// No description provided for @synTurnOffAction.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get synTurnOffAction;

  /// No description provided for @synWordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Those words do not match any pairing code'**
  String get synWordsDoNotMatch;

  /// No description provided for @synEnterAllSixWords.
  ///
  /// In en, this message translates to:
  /// **'Enter all six words, separated by spaces'**
  String get synEnterAllSixWords;

  /// No description provided for @synShowPairingCode.
  ///
  /// In en, this message translates to:
  /// **'Show pairing code'**
  String get synShowPairingCode;

  /// No description provided for @synEnterPairingCode.
  ///
  /// In en, this message translates to:
  /// **'Enter pairing code'**
  String get synEnterPairingCode;

  /// No description provided for @synOrTypeSixWords.
  ///
  /// In en, this message translates to:
  /// **'Or type the six words, separated by spaces'**
  String get synOrTypeSixWords;

  /// No description provided for @synHostPortExample.
  ///
  /// In en, this message translates to:
  /// **'host:port, for example 192.168.1.20:48312'**
  String get synHostPortExample;

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'Expires in {seconds}s. The code works once.'**
  String synExpiresInSeconds(int seconds);

  /// No description provided for @brTurnOnBody.
  ///
  /// In en, this message translates to:
  /// **'A paired browser extension can then ask this app for codes of accounts you link to a website. Only a code for a linked site ever leaves the app, to a browser you paired, inside an encrypted channel. Nothing else is shared.'**
  String get brTurnOnBody;

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'When may {name} get codes?'**
  String brWhenMayGetCodes(String name);

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'Forget {name}?'**
  String brForgetBrowserQ(String name);

  /// No description provided for @brBrowserUnpairedBody.
  ///
  /// In en, this message translates to:
  /// **'The browser is unpaired immediately and must pair again to ask for codes.'**
  String get brBrowserUnpairedBody;

  /// No description provided for @brBridgeIntroBody.
  ///
  /// In en, this message translates to:
  /// **'The Sigilbox browser extension can ask this app for the current code of an account you linked to a website. Only a code for a linked site ever leaves the app, only to a browser you paired, inside an encrypted channel. Secrets, accounts and websites are never sent.'**
  String get brBridgeIntroBody;

  /// No description provided for @brRelaySetAddressFirst.
  ///
  /// In en, this message translates to:
  /// **'Through a relay server you host. Set the address first'**
  String get brRelaySetAddressFirst;

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'Through {url}'**
  String brThroughRelayUrl(String url);

  /// No description provided for @brNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get brNotSet;

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'Enter these in the extension. Expires in {seconds}s. The code works once.'**
  String brEnterInExtension(int seconds);

  /// No description provided for @brLinkWebsiteQ.
  ///
  /// In en, this message translates to:
  /// **'Link a website?'**
  String get brLinkWebsiteQ;

  /// No description provided for @brSendCodeQ.
  ///
  /// In en, this message translates to:
  /// **'Send a code?'**
  String get brSendCodeQ;

  /// No description provided for @brLinkAction.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get brLinkAction;

  /// No description provided for @brSendOnce.
  ///
  /// In en, this message translates to:
  /// **'Send once'**
  String get brSendOnce;

  /// No description provided for @brPortHint.
  ///
  /// In en, this message translates to:
  /// **'1024 to 65535, default 47892'**
  String get brPortHint;

  /// No description provided for @setNewPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get setNewPin;

  /// No description provided for @setRemovePassphraseBody.
  ///
  /// In en, this message translates to:
  /// **'The vault will no longer need a passphrase on this device. Anyone who can open the app storage may be able to open the vault.'**
  String get setRemovePassphraseBody;

  /// No description provided for @setRemoveHardwareBody.
  ///
  /// In en, this message translates to:
  /// **'The hardware key will no longer protect this vault. Only the passphrase will be needed.'**
  String get setRemoveHardwareBody;

  /// No description provided for @setRemoveDuressBody.
  ///
  /// In en, this message translates to:
  /// **'The duress PIN will stop working. This does not delete the vault.'**
  String get setRemoveDuressBody;

  /// No description provided for @setupPinWeakBody.
  ///
  /// In en, this message translates to:
  /// **'A PIN can be guessed quickly by anyone who copies the vault file. A password or a hardware key is much stronger.'**
  String get setupPinWeakBody;

  /// UI string
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{# account ready to import} other{# accounts ready to import}}'**
  String setupImportReadyCount(int count);

  /// No description provided for @stfSignInToSteam.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Steam'**
  String get stfSignInToSteam;

  /// No description provided for @stfSteamGuardCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Steam Guard code'**
  String get stfSteamGuardCodeLabel;

  /// No description provided for @stfWaitingForSteam.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Steam'**
  String get stfWaitingForSteam;

  /// No description provided for @stfConfirmBySms.
  ///
  /// In en, this message translates to:
  /// **'Confirm by SMS'**
  String get stfConfirmBySms;

  /// No description provided for @stfSteamGuardIsOn.
  ///
  /// In en, this message translates to:
  /// **'Steam Guard is on'**
  String get stfSteamGuardIsOn;

  /// No description provided for @stfWebCannotCall.
  ///
  /// In en, this message translates to:
  /// **'The browser cannot call Steam. Use the phone or desktop app to enroll Steam Guard and to allow confirmations. Codes already in the vault still work here.'**
  String get stfWebCannotCall;

  /// No description provided for @stfMoveSteamGuardBody.
  ///
  /// In en, this message translates to:
  /// **'This moves Steam Guard onto this device. Steam may ask for an email code, a code from the current authenticator, or an approval in the Steam app. The password is sent to Steam and is not stored.'**
  String get stfMoveSteamGuardBody;

  /// No description provided for @stfSignInLoadBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to load confirmations for this account. The password is sent to Steam and is not stored.'**
  String get stfSignInLoadBody;

  /// No description provided for @stfHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get stfHidePassword;

  /// No description provided for @stfShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get stfShowPassword;

  /// No description provided for @stfEnterEmailCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code Steam emailed you.'**
  String get stfEnterEmailCode;

  /// No description provided for @stfEnterAuthCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from the authenticator that is active now.'**
  String get stfEnterAuthCode;

  /// No description provided for @stfWriteRevocation.
  ///
  /// In en, this message translates to:
  /// **'Write down the revocation code before you enter the SMS code. Steam uses it if you lose this device. The authenticator is already saved in the vault.'**
  String get stfWriteRevocation;

  /// No description provided for @stfSmsCode.
  ///
  /// In en, this message translates to:
  /// **'SMS code'**
  String get stfSmsCode;

  /// No description provided for @stfSteamNoCode.
  ///
  /// In en, this message translates to:
  /// **'Steam did not return a code'**
  String get stfSteamNoCode;

  /// No description provided for @stfSetupGone.
  ///
  /// In en, this message translates to:
  /// **'The Steam setup is no longer in the vault'**
  String get stfSetupGone;

  /// No description provided for @stcCannotConfirmYet.
  ///
  /// In en, this message translates to:
  /// **'This account can make codes, and it cannot confirm trades yet. Enroll Steam Guard, or import a maFile that includes the identity secret and device id.'**
  String get stcCannotConfirmYet;

  /// No description provided for @stcConfirmationsForGuard.
  ///
  /// In en, this message translates to:
  /// **'Confirmations are for Steam Guard accounts.'**
  String get stcConfirmationsForGuard;

  /// No description provided for @stcSignInOnceConfirmations.
  ///
  /// In en, this message translates to:
  /// **'Sign in once so Sigilbox can ask Steam what is waiting. The session stays in the vault.'**
  String get stcSignInOnceConfirmations;

  /// No description provided for @stqSignInOnceApprove.
  ///
  /// In en, this message translates to:
  /// **'Sign in once so Sigilbox can approve this sign-in.'**
  String get stqSignInOnceApprove;

  /// No description provided for @stqSharedSecretMissing.
  ///
  /// In en, this message translates to:
  /// **'Shared secret is missing'**
  String get stqSharedSecretMissing;

  /// No description provided for @stqSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign-in link'**
  String get stqSignInLink;

  /// No description provided for @stqCanFinish.
  ///
  /// In en, this message translates to:
  /// **'Steam can finish signing in on that device.'**
  String get stqCanFinish;

  /// No description provided for @stqDenied.
  ///
  /// In en, this message translates to:
  /// **'That sign-in was denied.'**
  String get stqDenied;

  /// No description provided for @stqLocationMismatch.
  ///
  /// In en, this message translates to:
  /// **'The sign-in location does not match this device.'**
  String get stqLocationMismatch;

  /// No description provided for @stqManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Steam has seen a lot of sign-in attempts on this request.'**
  String get stqManyAttempts;

  /// No description provided for @stqNetworkNew.
  ///
  /// In en, this message translates to:
  /// **'This network has not signed in before.'**
  String get stqNetworkNew;

  /// No description provided for @stqSteamSignIn.
  ///
  /// In en, this message translates to:
  /// **'Steam sign-in'**
  String get stqSteamSignIn;

  /// No description provided for @stqSteamClient.
  ///
  /// In en, this message translates to:
  /// **'Steam client'**
  String get stqSteamClient;

  /// No description provided for @stqMobileApp.
  ///
  /// In en, this message translates to:
  /// **'Mobile app'**
  String get stqMobileApp;

  /// No description provided for @stqUnknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown device'**
  String get stqUnknownDevice;

  /// No description provided for @bioUnlockSigilbox.
  ///
  /// In en, this message translates to:
  /// **'Unlock Sigilbox'**
  String get bioUnlockSigilbox;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
