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
