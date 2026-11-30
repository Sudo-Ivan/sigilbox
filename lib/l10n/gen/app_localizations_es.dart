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

  @override
  String get vaultEmptyTitle => 'No accounts yet';

  @override
  String get vaultEmptyBody => 'Add a TOTP, HOTP, or Steam Guard account.';

  @override
  String get vaultNoMatch => 'Nothing matches';

  @override
  String get vaultNoMatchHint => 'Try a different search or group.';

  @override
  String get vaultAllAccounts => 'All accounts';

  @override
  String get vaultFavorites => 'Favorites';

  @override
  String get vaultGroups => 'Groups';

  @override
  String get search => 'Search';

  @override
  String get searchShortcut => 'Search (Ctrl+F)';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get settings => 'Settings';

  @override
  String get sync => 'Sync';

  @override
  String get import => 'Import';

  @override
  String get lock => 'Lock';

  @override
  String get lockShortcut => 'Lock (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Add account (Ctrl+N)';

  @override
  String get lockNeedsPin => 'Lock is available after a PIN is set';

  @override
  String get moreActions => 'More actions';

  @override
  String get edit => 'Edit';

  @override
  String get shareAccount => 'Share this account';

  @override
  String get showQrCode => 'Show QR code';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody => 'This removes the secret from the vault.';

  @override
  String get shareQrBody =>
      'The QR code carries the account secret. Anyone who scans it can generate your codes.';

  @override
  String get pinToTop => 'Pin to top';

  @override
  String get unpin => 'Unpin';

  @override
  String get nextCode => 'Next code';

  @override
  String get confirmations => 'Confirmations';

  @override
  String get approveSignIn => 'Approve a sign-in';

  @override
  String get finishSteamSetup => 'Finish Steam setup';

  @override
  String get signInWithQr => 'Sign in with QR';

  @override
  String get linkedWebsites => 'Linked websites';

  @override
  String get confirmPassphrase => 'Confirm passphrase';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get retry => 'Retry';

  @override
  String backupFailing(String error) {
    return 'Automatic backups are failing. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'A paired browser can ask for this account\'s code on:\n\n$domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'code expires in # seconds',
      one: 'code expires in # second',
    );
    return '$_temp0';
  }

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get chooseIcon => 'Choose an icon';

  @override
  String get searchIcons => 'Search icons';

  @override
  String get iconAuto => 'Auto';

  @override
  String get iconLetter => 'Letter';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# seconds',
      one: '# second',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# minutes',
      one: '# minute',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'Immediately';

  @override
  String get autoLockNever => 'Never';

  @override
  String get sortIssuer => 'Issuer';

  @override
  String get sortAccountName => 'Account name';

  @override
  String get sortManual => 'Manual';

  @override
  String get launcherCalculator => 'Calculator';

  @override
  String get launcherCalendar => 'Calendar';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get secDisplay => 'Display';

  @override
  String get secSecurity => 'Security';

  @override
  String get secBackup => 'Backup and import';

  @override
  String get secSync => 'Sync';

  @override
  String get secBrowser => 'Browser extension';

  @override
  String get secAbout => 'About';

  @override
  String get appearanceTile => 'Appearance';

  @override
  String get appearanceSubtitle => 'Theme, accent, fonts, and sizes';

  @override
  String get sortTile => 'Sort';

  @override
  String get hideCodesTile => 'Hide codes until tap';

  @override
  String get keepAwakeTile => 'Keep the screen awake';

  @override
  String get vaultPassphrase => 'Vault passphrase';

  @override
  String get passphraseType => 'Passphrase type';

  @override
  String get changePassphrase => 'Change passphrase';

  @override
  String get removePassphrase => 'Remove passphrase';

  @override
  String get passphraseUpdated => 'Passphrase updated';

  @override
  String get passphraseRemoved => 'Passphrase removed';

  @override
  String get currentPassphrase => 'Current passphrase';

  @override
  String get newPassword => 'New password';

  @override
  String get atLeast8 => 'At least 8 characters';

  @override
  String get pinDigits => '4 to 12 digits';

  @override
  String get pinWeakWarning =>
      'A PIN can be guessed quickly by anyone who copies the vault file. A password or a hardware key is much stronger.';

  @override
  String get passwordsMismatch => 'Passwords did not match';

  @override
  String get entriesMismatch => 'Entries did not match';

  @override
  String get confirmMismatch => 'Confirmation did not match';

  @override
  String get repeat => 'Repeat';

  @override
  String get current => 'Current';

  @override
  String get autoLockTile => 'Auto lock';

  @override
  String get biometricUnlock => 'Biometric unlock';

  @override
  String get biometricSubtitle =>
      'Unlocks with your fingerprint or face. The key stays in the Android Keystore';

  @override
  String get biometricStoreKey => 'Stores a vault key in secure storage';

  @override
  String get biometricHardwareConflict =>
      'Turn the hardware key off before using biometrics';

  @override
  String get noBiometrics => 'No biometrics on this device';

  @override
  String get hardwareKeyEnroll => 'Enroll a hardware key';

  @override
  String get hardwareKeyEnrolled => 'Hardware key enrolled';

  @override
  String get hardwareKeyRemoved => 'Hardware key removed';

  @override
  String get hardwareKeyRemove => 'Remove hardware key';

  @override
  String get hardwareKeyReplace => 'Replace hardware key';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 on slot 2, over USB or NFC, in addition to the PIN or password';

  @override
  String get hardwareKeyTransport =>
      'USB on Linux and Android. NFC on Android and iOS';

  @override
  String get blockScreenshots => 'Block screenshots';

  @override
  String get blockScreenshotsAndroid =>
      'Android blocks screenshots and screen recording';

  @override
  String get blockScreenshotsOther =>
      'Android only. Other platforms cover codes in the app switcher';

  @override
  String get clipboardTile => 'Clear clipboard';

  @override
  String get clipboardSection => 'Clipboard';

  @override
  String get duressPin => 'Duress PIN';

  @override
  String get duressPinSet => 'Set duress PIN';

  @override
  String get duressPinChange => 'Change duress PIN';

  @override
  String get duressPinRemove => 'Remove duress PIN';

  @override
  String get duressPinSaved => 'Duress PIN saved';

  @override
  String get duressPinWipes => 'Duress PIN wipes the vault';

  @override
  String get duressScreen => 'Duress screen';

  @override
  String get duressKeepDisguise =>
      'The disguise stays. Restore only from a backup';

  @override
  String get disguiseTile => 'Disguise';

  @override
  String get disguiseSubtitle => 'Opens the disguise and does not show codes';

  @override
  String get launcherIcon => 'Launcher icon';

  @override
  String launcherAppliedNote(String label) {
    return '$label. Home screen updates can take a moment';
  }

  @override
  String get needsPinFirst => 'Set a PIN or password first';

  @override
  String get lockTile => 'Lock';

  @override
  String get processSandbox => 'Process sandbox';

  @override
  String get autoBackups => 'Automatic backups';

  @override
  String get backupCopyNote =>
      'Copies of the encrypted vault, protected by your passphrase';

  @override
  String get backupNoPassphraseNote =>
      'Backups copy the encrypted vault, so they are only readable with a passphrase. This vault has none.';

  @override
  String get backupNeedFolder =>
      'Automatic backups need a folder the app can write to. Use Export on this platform.';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupVerified => 'Backup written and verified';

  @override
  String get backupFolderHint =>
      'Choose a folder under Documents, Downloads or Desktop because of the sandbox';

  @override
  String get folderBad => 'That folder could not be used';

  @override
  String get folderTile => 'Folder';

  @override
  String get frequencyTile => 'Frequency';

  @override
  String get freqAfterChange => 'After every change';

  @override
  String get freqDaily => 'Daily';

  @override
  String get freqWeekly => 'Weekly';

  @override
  String get backupsToKeep => 'Backups to keep';

  @override
  String get lastBackup => 'Last backup';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'No backup written yet';

  @override
  String get notChosen => 'Not chosen';

  @override
  String get exportEncrypted => 'Export encrypted backup';

  @override
  String get exportSeed => 'Export seed file';

  @override
  String get seedSavedNote => 'Seed file saved. It is not encrypted';

  @override
  String get exportCancelled => 'Export cancelled';

  @override
  String get confirmExportTitle => 'Confirm export';

  @override
  String get confirmEraseTitle => 'Confirm erase';

  @override
  String get confirmWipeTitle => 'Confirm wipe';

  @override
  String get typeExport => 'Type EXPORT';

  @override
  String get typeErase => 'Type ERASE';

  @override
  String get typeWipe => 'Type WIPE';

  @override
  String get wipeNotEnabled => 'Wipe was not enabled';

  @override
  String get notEncryptedConfirm => 'Not encrypted. Confirm before saving';

  @override
  String get eraseVault => 'Erase vault';

  @override
  String get eraseVaultSubtitle =>
      'Deletes every account and shows setup again';

  @override
  String get eraseConfirmBody =>
      'This deletes every account on this device. Backups you already saved are not deleted. There is no undo.';

  @override
  String get erase => 'Erase';

  @override
  String get importTile => 'Import';

  @override
  String get syncOff => 'Off. Pair devices over your local network';

  @override
  String get syncOn => 'On. Devices pair over your local network';

  @override
  String get bridgeTile => 'Browser bridge';

  @override
  String get bridgeOff => 'Off. Let a paired browser ask for codes';

  @override
  String get bridgeOn => 'On. Paired browsers can ask for linked codes';

  @override
  String get steamAlerts => 'Steam confirmation alerts';

  @override
  String get steamAlertsSubtitle =>
      'Notifies while the vault is unlocked. Checks stop when it locks.';

  @override
  String get needsAttention => 'Needs your attention';

  @override
  String get checking => 'Checking';

  @override
  String get livePreviewNote => 'Live preview, applies everywhere';

  @override
  String aboutVersion(String version) {
    return 'Version $version. Apache License 2.0. Codes are generated on device.';
  }

  @override
  String get noneSet => 'None set';

  @override
  String get notAvailableBrowser => 'Not available in the browser';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# bytes',
      one: '# byte',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => 'Enroll hardware key';

  @override
  String get whileAppOpen => 'While Sigilbox is open';

  @override
  String get themeSigilDark => 'Sigil dark';

  @override
  String get themeAmoled => 'Amoled black';

  @override
  String get themePaperLight => 'Paper light';

  @override
  String get themeDusk => 'Dusk';

  @override
  String get themeContrast => 'High contrast';

  @override
  String get themeSystem => 'System';

  @override
  String get accentCopper => 'Copper';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentAzure => 'Azure';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentGreen => 'Green';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentGraphite => 'Graphite';

  @override
  String get accentCustom => 'Custom';

  @override
  String get fontSameAsInterface => 'Same as the interface';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityComfortable => 'Comfortable';

  @override
  String get densitySpacious => 'Spacious';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeMedium => 'Medium';

  @override
  String get sizeLarge => 'Large';

  @override
  String get sizeXlarge => 'Extra large';

  @override
  String get cornerSharp => 'Sharp';

  @override
  String get cornerRounded => 'Rounded';

  @override
  String get cornerRound => 'Round';

  @override
  String get motionSystem => 'System';

  @override
  String get motionReduce => 'Reduce';

  @override
  String get motionFull => 'Full';

  @override
  String get appearancePreview => 'Preview';

  @override
  String get appearancePreviewNote =>
      'Your codes and settings use these colors and fonts everywhere, including the lock screen.';

  @override
  String get accentAdjusted => 'Adjusted for readability';

  @override
  String get themeSection => 'Theme';

  @override
  String get accentSection => 'Accent';

  @override
  String get interfaceFont => 'Interface font';

  @override
  String get codeFontTile => 'Code font';

  @override
  String textSize(int percent) {
    return 'Text size $percent%';
  }

  @override
  String get reset => 'Reset';

  @override
  String get densityTile => 'Density';

  @override
  String get codeSizeTile => 'Code size';

  @override
  String get cornersTile => 'Corners';

  @override
  String get motionTile => 'Motion';

  @override
  String get countdownRings => 'Countdown rings';

  @override
  String get resetAppearance => 'Reset appearance';

  @override
  String get resetAppearanceBody =>
      'Theme, accent, fonts, sizes, and density go back to the defaults.';

  @override
  String themeSwatchSemantics(String name) {
    return '$name theme';
  }

  @override
  String get formAccount => 'Account';

  @override
  String get formAddWebsite => 'Add website';

  @override
  String get formAlgorithm => 'Algorithm';

  @override
  String get formAlreadyListed => 'Already listed';

  @override
  String get formMaxWebsites => 'At most 5 websites per account';

  @override
  String get formCounter => 'Counter';

  @override
  String get formDeviceId => 'Device id';

  @override
  String get formDigits => 'Digits';

  @override
  String get formEditTitle => 'Edit account';

  @override
  String get formGroup => 'Group';

  @override
  String get formWebsitesHint =>
      'Hosts a paired browser may use, like example.com';

  @override
  String get formIdentitySecret => 'Identity secret';

  @override
  String get formIssuer => 'Issuer';

  @override
  String get formDeviceIdHint => 'Looks like android: and a UUID';

  @override
  String get formIconHint => 'Matched from the name, or choose a letter';

  @override
  String get formNeededForConfirmations => 'Needed for confirmations';

  @override
  String get formNote => 'Note';

  @override
  String get formPeriod => 'Period';

  @override
  String get formRevocationCode => 'Revocation code';

  @override
  String get formSecret => 'Secret';

  @override
  String get formSharedSecret => 'Shared secret';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'That is not a valid host name';

  @override
  String get formType => 'Type';

  @override
  String get formWebsites => 'Websites';

  @override
  String formAutoService(String service) {
    return 'Auto, $service';
  }

  @override
  String get formAutoLetter => 'Auto, letter';

  @override
  String get iconLetterShort => 'Letter';

  @override
  String get hexColor => 'Hex color';

  @override
  String get hexColorHint => 'Use six hex digits, like d7a15e';

  @override
  String get useThisColor => 'Use this color';

  @override
  String get lightness => 'Lightness';

  @override
  String accentSemantics(String label) {
    return '$label accent';
  }
}
