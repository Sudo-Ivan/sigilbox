// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get password => 'Password';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Enter your passphrase';

  @override
  String get useBiometrics => 'Use biometrics';

  @override
  String get useBiometricsUnlock => 'Use biometrics to unlock';

  @override
  String get biometricsLockedOut =>
      'Biometrics are locked out. Use your passphrase or try again later';

  @override
  String get biometricsFailed => 'Biometrics did not unlock the vault';

  @override
  String get hardwareKeyRequired => 'Hardware key required';

  @override
  String get hardwareKeyNotRead => 'Hardware key was not read';

  @override
  String get hardwareKeyTouch => 'Touch the hardware key';

  @override
  String get enterPasswordThenKey =>
      'Enter the password, then touch the hardware key';

  @override
  String get enterPinThenKey => 'Enter the PIN, then touch the hardware key';

  @override
  String get deviceCannotReadKey => 'This device cannot read the hardware key';

  @override
  String get hardwareKeyTransportHint =>
      'USB on Linux and Android. NFC on Android and iOS.';

  @override
  String get passphraseMismatch => 'Passphrase did not match';

  @override
  String get pinPadHint => 'Enter your PIN';

  @override
  String get setupWelcomeTitle => 'The vault is sealed';

  @override
  String get setupChooseLock => 'Choose a lock';

  @override
  String get setupSetLock => 'Set a lock';

  @override
  String get setupChoosePin => 'Choose a PIN';

  @override
  String get setupEnterPinAgain => 'Enter the PIN again';

  @override
  String get setupConfirmPassword => 'Confirm password';

  @override
  String get setupCreateVault => 'Create vault';

  @override
  String get setupPinsMismatch => 'PINs did not match';

  @override
  String get setupPasswordsMismatch => 'Passwords did not match';

  @override
  String get setupPinLength => 'PIN must be 6 to 12 digits';

  @override
  String get setupAddAccount => 'Add an account your way';

  @override
  String get setupCodesStayHere => 'Codes stay here';

  @override
  String get setupImportBackup => 'Import a backup or export';

  @override
  String get setupSkipForNow => 'Skip for now';

  @override
  String get setupStartAgain => 'Start again';

  @override
  String get importAccountsTitle => 'Import accounts';

  @override
  String get importAccountsBody =>
      'Add them to the vault, or replace every account already stored.';

  @override
  String get importFinished => 'Import finished.';

  @override
  String get importFileUnreadable => 'That file could not be read';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get chooseFile => 'Choose file';

  @override
  String get continueButton => 'Continue';

  @override
  String get replace => 'Replace';

  @override
  String get supportedFormats => 'Supported formats';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# accounts imported.',
      one: '# account imported.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# entries were skipped.',
      one: '# entry was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'Scan QR';

  @override
  String get cameraUnavailable =>
      'Camera is unavailable. Paste the link instead.';

  @override
  String get shareQrTitle => 'Share as QR';

  @override
  String get shareQrWarning =>
      'Anyone who scans this can generate your codes. Show it only to a device you own.';

  @override
  String get accountGone => 'That account is gone';

  @override
  String get vaultOpenError => 'The vault could not be opened';

  @override
  String get startFreshTitle => 'Start fresh?';

  @override
  String get startFresh => 'Start fresh';

  @override
  String get startFreshDelete => 'Delete and start fresh';

  @override
  String get startFreshFromBackup => 'Start over from a backup';

  @override
  String get addAccountTitle => 'Add account';

  @override
  String get addScanQr => 'Scan QR';

  @override
  String get addScanQrHint => 'Point the camera at a setup code';

  @override
  String get addManual => 'Enter manually';

  @override
  String get addManualHint => 'Type the secret and details yourself';

  @override
  String get addImportFile => 'Import a file';

  @override
  String get addImportFileHint => 'Bring accounts in from another app';

  @override
  String get addImportImage => 'Import a QR image';

  @override
  String get addImportImageHint =>
      'Read setup codes from a screenshot or photo';

  @override
  String get addPasteLink => 'Paste a link';

  @override
  String get addPasteLinkHint => 'Use an otpauth link from the clipboard';

  @override
  String get addSteam => 'Set up Steam Guard';

  @override
  String get addSteamHint => 'Move a Steam authenticator here';

  @override
  String get vaultBrokenBody =>
      'The broken vault file is deleted for good. Anything only stored in it cannot be recovered.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Closes in # seconds',
      one: 'Closes in # second',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'otpauth link';

  @override
  String get biometricInvalidated =>
      'Biometrics changed on this device. Unlock with your passphrase, then turn biometric unlock on again';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Try again in # seconds',
      one: 'Try again in # second',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Plug the key into a Linux or Android device, or hold it to an Android or iOS phone.';

  @override
  String get importPickFileBody =>
      'Pick an export file from another app. Encrypted files ask for their backup password. Sigilbox vault copies and backups open with the passphrase that was current when they were written.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Enter the $app backup password';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# accounts',
      one: '# account',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Add';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import finished. # entries were skipped.',
      one: 'Import finished. # entry was skipped.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get setupPinExplain =>
      'A PIN is 6 to 12 digits. A password is at least 8 characters. You can skip this on a phone or desktop. A browser vault always needs a passphrase.';

  @override
  String get setupRestoreExplain =>
      'Import a backup or a seed file, then choose a new lock. This device no longer has a readable vault.';

  @override
  String get setupAddExplain =>
      'Scan a QR code, paste an otpauth link, type a secret, import a backup, or enroll Steam Guard on the phone or desktop app.';

  @override
  String get setupVaultExplain =>
      'Secrets sit in an AES-256-GCM vault. A PIN or password wraps the key with Argon2id, and a YubiKey can be required as well. Android blocks screenshots, and copied codes can clear themselves.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox generates TOTP, HOTP, and Steam Guard codes on this device. Codes stay here. Steam enrollment, confirmations, and QR sign-in contact Steam only when you start them.';
}
