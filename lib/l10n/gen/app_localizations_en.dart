// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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

  @override
  String get vaultFileUnreadable => 'The vault file could not be read';

  @override
  String get passphraseRequiredBrowser =>
      'A passphrase is required in the browser';

  @override
  String get vaultCreateFailed => 'Could not create the vault';

  @override
  String get fileOpenFailed => 'That file could not be opened';

  @override
  String get fileSaveFailed => 'The file could not be saved';

  @override
  String get unlockFirst => 'Unlock the vault first';

  @override
  String get setPinOrPasswordFirst => 'Set a PIN or password first';

  @override
  String get deviceNoHardwareKey => 'This device cannot talk to a hardware key';

  @override
  String get touchCurrentHardwareKey => 'Touch the current hardware key';

  @override
  String get noHardwareEnrolled => 'No hardware key is enrolled';

  @override
  String get typeEraseConfirm => 'Type ERASE to confirm';

  @override
  String get vaultMissing => 'Vault is missing';

  @override
  String get currentPassphraseMismatch => 'Current passphrase did not match';

  @override
  String get browserVaultNeedsPassphrase =>
      'The browser vault needs a passphrase';

  @override
  String get noPassphraseSet => 'No passphrase is set';

  @override
  String get removeHardwareFirst => 'Remove the hardware key first';

  @override
  String get setVaultPinFirst => 'Set a vault PIN first';

  @override
  String get duressPinLength => 'Duress PIN must be 4 to 12 digits';

  @override
  String get duressPinDifferent =>
      'Choose a PIN that is different from the vault PIN';

  @override
  String get duressPinAlreadySet => 'That duress PIN is already set';

  @override
  String get setPinBeforeDisguise => 'Set a PIN before disguising the app';

  @override
  String get calculatorNeedsNumericPin =>
      'Calculator disguise needs a numeric PIN';

  @override
  String get passwordLengthError => 'Password must be 8 to 128 characters';

  @override
  String get saveFailedKeepsMemory =>
      'Could not save your changes. They are kept in memory until the vault can be written. Try again or export a backup.';

  @override
  String get steamConfirmationTitle => 'Steam confirmation';

  @override
  String get browserApprovalAlert => 'A paired browser is asking for approval';

  @override
  String steamConfirmationWaiting(String who) {
    return 'A confirmation is waiting for $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Steam confirmations are waiting.',
      one: '# Steam confirmation is waiting.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'The vault key is missing. Import a backup to restore it';

  @override
  String get vaultUnreadableRestore =>
      'The vault file could not be read. Import a backup to restore it.';

  @override
  String get backupErrorFolderMissing => 'The backup folder is missing';

  @override
  String get backupErrorPermission =>
      'The app lost permission to write in the backup folder';

  @override
  String get backupErrorVerify =>
      'The backup could not be verified after writing';

  @override
  String get backupErrorWrite => 'The backup could not be written';

  @override
  String get importTooMany => 'That file has too many accounts';

  @override
  String get importUnreadable => 'That file could not be read';

  @override
  String get importFileTooLarge => 'That file is too large';

  @override
  String get importNeedsHardwareKey =>
      'That backup needs the hardware key it was written with';

  @override
  String get importWrongPassword => 'That password did not open the backup';

  @override
  String get importFileEmpty => 'That file is empty';

  @override
  String get importImageTooLarge => 'That image is too large';

  @override
  String get importNoQr => 'No QR code was found in that image';

  @override
  String get importQrNotAccount => 'That QR code is not an account link';

  @override
  String get importBackupNoAccounts => 'Backup has no accounts';

  @override
  String get importFormatUnsupported => 'That file format is not supported';

  @override
  String get importNoLinks => 'No account links were found';

  @override
  String get importNoAccounts => 'No accounts were found';

  @override
  String get importMigrationNoData => 'Migration link had no data';

  @override
  String get importNotOtpauth => 'Link is not an otpauth link';

  @override
  String get importNoSecret => 'Link has no secret';

  @override
  String get importMigrationNoAccounts => 'Migration link had no accounts';

  @override
  String get importMigrationNoSecret => 'Migration entry had no secret';

  @override
  String get importAegisIncomplete => 'That Aegis file is incomplete';

  @override
  String get importAegisNoSlot => 'That Aegis file has no password slot';

  @override
  String get importAegisUnsupported =>
      'That Aegis file uses unsupported parameters';

  @override
  String get importAegisNoAccounts => 'That Aegis file has no accounts';

  @override
  String get importTwofasIncomplete => 'That 2FAS file is incomplete';

  @override
  String get importTwofasNoAccounts => 'That 2FAS file has no accounts';

  @override
  String get importBitwardenLocked =>
      'This Bitwarden export is locked to its account. Export a password protected file instead';

  @override
  String get importBitwardenUnsupported =>
      'That Bitwarden file uses unsupported parameters';

  @override
  String get importBitwardenUnknownKdf =>
      'That Bitwarden file uses an unknown key derivation';

  @override
  String get importBitwardenIncomplete => 'That Bitwarden file is incomplete';

  @override
  String get importBitwardenNoCodes =>
      'That Bitwarden file has no accounts with codes';

  @override
  String get importBitwardenEncType =>
      'That Bitwarden file uses an unsupported encryption type';

  @override
  String get importTruncated => 'That file is truncated';

  @override
  String get importProtonNoAccounts => 'That Proton backup has no accounts';

  @override
  String get importProtonIncomplete => 'That Proton backup is incomplete';

  @override
  String get importProtonVersion =>
      'That Proton backup version is not supported';

  @override
  String get importLinkSkipped => 'Skipped a link that could not be read';

  @override
  String get importFmtSigilbox => 'Sigilbox backups and seed files';

  @override
  String get importFmtAegis => 'Aegis, plain and encrypted';

  @override
  String get importFmtAndotp => 'andOTP, plain and encrypted';

  @override
  String get importFmtTwofas => '2FAS, plain and encrypted';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), plain and encrypted';

  @override
  String get importFmtProton => 'Proton Authenticator, plain and encrypted';

  @override
  String get importFmtBitwarden =>
      'Bitwarden JSON, plain and password protected';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Google Authenticator migration links';

  @override
  String get importFmtSteam => 'Steam maFiles';

  @override
  String get importFmtOtpauth =>
      'otpauth links and plain text lists (ente Auth, WinAuth and others)';

  @override
  String get importFmtQr =>
      'QR code images (screenshots and photos of setup codes)';

  @override
  String get stfIfSteamAskedYouTo =>
      'If Steam asked you to approve this sign-in, accept it in the Steam app. Sigilbox waits here until Steam answers.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard now lives in Sigilbox. The previous authenticator will stop making codes. Keep the revocation code somewhere else.';

  @override
  String get stfRevocationCode => 'Revocation code';

  @override
  String get stfRevocationCodeCopied => 'Revocation code copied';

  @override
  String get stcConfirmations => 'Confirmations';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam still needs the SMS code before this authenticator is finished. The revocation code is on the setup screen.';

  @override
  String get stcFinishSetup => 'Finish setup';

  @override
  String get stcSetUpSteamGuard => 'Set up Steam Guard';

  @override
  String get stcSignIn => 'Sign in';

  @override
  String get stcSignInAgain => 'Sign in again';

  @override
  String get stcAllow => 'Allow';

  @override
  String get stcDeny => 'Deny';

  @override
  String get stcThatAccountIsNoLonger =>
      'That account is no longer in the vault';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'The browser cannot call Steam. Open Sigilbox on a phone or desktop to allow or deny confirmations. Codes still work here.';

  @override
  String get stcNothingIsWaiting => 'Nothing is waiting.';

  @override
  String get stcRefresh => 'Refresh';

  @override
  String get stqApproveASignIn => 'Approve a sign-in';

  @override
  String get stqScanQr => 'Scan QR';

  @override
  String get stqLookUpSignIn => 'Look up sign-in';

  @override
  String get stqApproveAnother => 'Approve another';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'The browser cannot call Steam. Open Sigilbox on a phone or desktop to approve a QR sign-in. Codes still work here.';

  @override
  String get stqThisNetworkHasSignedIn => 'This network has signed in before.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Allow or deny what Steam is waiting on for $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Scan the QR code Steam shows on the other device. This signs $account in there. Check the place before you allow it.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Sign in once so Sigilbox can approve a QR sign-in for $account. The password is sent to Steam and is not stored.';
  }

  @override
  String get synScanTheQrCode => 'Scan the QR code';

  @override
  String get synPair => 'Pair';

  @override
  String get synSyncNow => 'Sync now';

  @override
  String get synNameForExampleHome => 'Name, for example Home';

  @override
  String get synPairedTheFirstSyncIs => 'Paired. The first sync is running.';

  @override
  String get synApply => 'Apply';

  @override
  String get synNoPairedDevicesYet => 'No paired devices yet';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Turns off sync and removes every pairing';

  @override
  String get synNumbersMatch => 'Numbers match';

  @override
  String get synShownToDevicesYouPair => 'Shown to devices you pair with';

  @override
  String get synItWillNeedToPair =>
      'It will need to pair again before it can sync.';

  @override
  String get synForgetDevice => 'Forget device?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'Sync copies your whole vault, including Steam login tokens, to devices you pair. It is encrypted end to end over your local network. There are no servers and no cloud. Sync only runs while the app is open and the vault is unlocked.';

  @override
  String get synAutoSync => 'Auto sync';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Your whole vault, including Steam login tokens, will go to devices you pair. Encrypted end to end over your local network. No servers, no cloud.';

  @override
  String get synSyncIsNotAvailableIn =>
      'Sync is not available in the browser. Use the Android, Linux or desktop app.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Does this number match on both devices?';

  @override
  String get synSync => 'Sync';

  @override
  String get synWhileAPairedDeviceIs => 'While a paired device is reachable';

  @override
  String get synRemove => 'Remove';

  @override
  String get synShowCodeOnThisDevice => 'Show code on this device';

  @override
  String get synTurnOnSync => 'Turn on sync?';

  @override
  String get synIgnore => 'Ignore';

  @override
  String get synConnectByAddress => 'Connect by address';

  @override
  String get synTurnOffSync => 'Turn off sync';

  @override
  String get synShowACodeOrEnter => 'Show a code or enter one';

  @override
  String get synTrustThisNetwork => 'Trust this network';

  @override
  String get synForgetAllDevices => 'Forget all devices';

  @override
  String get synApplyDeletions => 'Apply deletions?';

  @override
  String get synNameOrLeaveEmptyTo => 'Name, or leave empty to skip';

  @override
  String get synEnterACode => 'Enter a code';

  @override
  String get synForget => 'Forget';

  @override
  String get synTurnOn => 'Turn on';

  @override
  String get synPairADevice => 'Pair a device';

  @override
  String get synPairedDevicesAreKept => 'Paired devices are kept';

  @override
  String get brsForget => 'Forget';

  @override
  String get brsDoesThisNumberMatchIn =>
      'Does this number match in the extension?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Paired. The browser can now ask for codes.';

  @override
  String get brsSixWordsOrAQr => 'Six words or a QR code, works once';

  @override
  String get brsRelayAddress => 'Relay address';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Browsers on this device reach the app at 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Only the current code is sent, inside the encrypted channel. The secret never leaves the vault.';

  @override
  String get brsPort => 'Port';

  @override
  String get brsThisHostNameIsShown =>
      'This host name is shown as punycode because it contains characters that can imitate other letters. Check it carefully.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'The browser bridge needs a local server, which the web build cannot run. Use the desktop or mobile app.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Nothing yet. Requests show here while the app runs.';

  @override
  String get brsBrowserBridge => 'Browser bridge';

  @override
  String get brsLocal => 'Local';

  @override
  String get brsNoBrowsersPairedYet => 'No browsers paired yet';

  @override
  String get brsDecline => 'Decline';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry => 'Pairing did not finish. Try again.';

  @override
  String get brsBrowserExtension => 'Browser extension';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Browsers on your trusted sync networks can reach the app. Never on cellular or VPN';

  @override
  String get brsPairABrowser => 'Pair a browser';

  @override
  String get brsTrustedNetworks => 'Trusted networks';

  @override
  String get synTurnOnSyncAction => 'Turn on sync';

  @override
  String get steamAccountInvalid => 'Account name is not valid';

  @override
  String get steamPasswordInvalid => 'Password is not valid';

  @override
  String get steamGuardCodeInvalid => 'Steam Guard code is not valid';

  @override
  String get steamDeviceIdInvalid => 'Device id is not valid';

  @override
  String get steamSmsCodeInvalid => 'SMS code is not valid';

  @override
  String get steamSmsRejected => 'That SMS code was not accepted';

  @override
  String get steamActivateFailed => 'Steam did not activate the authenticator';

  @override
  String get steamTimeMissing => 'Steam did not return the time';

  @override
  String get steamQrNotSignin => 'That QR code is not a Steam sign-in.';

  @override
  String get steamSigninRejected => 'Steam did not accept that sign-in.';

  @override
  String get steamConfirmationInvalid => 'Confirmation is not valid';

  @override
  String get steamSigninNotStarted => 'Sign-in has not started';

  @override
  String get steamSharedSecretMissing => 'Shared secret is missing';

  @override
  String get steamIdInvalid => 'Steam ID is not valid';

  @override
  String get steamIdentitySecretMissing => 'Identity secret is missing';

  @override
  String get steamTimeInvalid => 'Time is not valid';

  @override
  String get steamSessionMissing => 'Steam session is missing';

  @override
  String get steamKeyRejected => 'Steam rejected the sign-in key';

  @override
  String get steamPasswordTooLong => 'Password is too long';

  @override
  String get steamEncryptionFailed => 'Password encryption failed';

  @override
  String get steamRefreshFailed => 'Steam did not refresh the session';

  @override
  String get steamQrRejected => 'Steam rejected that sign-in QR.';

  @override
  String get steamResponseRejected => 'Steam response was rejected';

  @override
  String get steamAuthResponseRejected =>
      'Steam authenticator response was rejected';

  @override
  String get steamSigninAgain => 'Sign in again to load confirmations.';

  @override
  String get steamSigninUnfinished => 'Steam did not finish the sign-in';

  @override
  String get steamUnreachable => 'Steam could not be reached';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam rejected the request ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'Steam already has an authenticator on this account. Remove it, or finish its SMS code, then try again.';

  @override
  String get steamAskedAgain =>
      'Steam asked for another authenticator code. Try the SMS code again.';

  @override
  String get steamDidNotAdd =>
      'Steam did not add the authenticator. Remove the old one, or finish its SMS code, then try again.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam did not finish the sign-in. Approve it in the Steam app, or try again.';

  @override
  String get steamNoConfirmations =>
      'Steam did not return confirmations. Sign in again.';

  @override
  String get steamRateLimitSetup =>
      'Steam is rate limiting authenticator setup. Wait and try again.';

  @override
  String get steamRateLimitApproval =>
      'Steam is rate limiting sign-in approval. Wait and try again.';

  @override
  String get steamQrExpired =>
      'That sign-in QR expired. Refresh it on the other device and scan again.';

  @override
  String get steamSessionExpiredSms =>
      'The Steam session expired. Sign in again, then finish the SMS code.';

  @override
  String get steamSessionExpiredQr =>
      'The Steam session expired. Sign in again, then scan the QR code.';

  @override
  String get steamRequestUnfinished => 'Steam could not finish that request';

  @override
  String get steamAuthRejected => 'Steam rejected the authenticator request';

  @override
  String get steamCodeMismatch =>
      'The authenticator code did not match. Try again.';

  @override
  String get steamAllowFailed => 'Steam did not allow the confirmation';

  @override
  String get steamDenyFailed => 'Steam did not deny the confirmation';

  @override
  String get steamSigninRejectedGeneric => 'Steam rejected the sign-in';

  @override
  String get steamAddressRejected => 'Steam address was rejected';

  @override
  String get steamRedirectRejected => 'Steam redirected away from the request';

  @override
  String get steamNativeOnly =>
      'Steam enrollment, confirmations, and QR sign-in run in the phone and desktop apps';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Steam response was too large';

  @override
  String get steamUnreachableGeneric => 'Steam could not be reached';

  @override
  String get steamAccountGone => 'That Steam account is no longer in the vault';

  @override
  String get syncErrNotEnabled => 'Sync is turned off';

  @override
  String get syncErrLocked => 'Unlock the vault to sync';

  @override
  String get syncErrNoNetwork => 'No network is available';

  @override
  String get syncErrNetworkNotAllowed => 'This network is not trusted for sync';

  @override
  String get syncErrPeerNotFound => 'The other device was not found';

  @override
  String get syncErrPeerUnreachable => 'The other device could not be reached';

  @override
  String get syncErrAuthFailed => 'The other device could not be verified';

  @override
  String get syncErrVersionMismatch =>
      'The other device runs an incompatible version';

  @override
  String get syncErrTimeout => 'The sync timed out';

  @override
  String get syncErrTooLarge => 'The sync data was too large';

  @override
  String get syncErrMergeNeedsConfirm =>
      'The sync wants to delete many accounts';

  @override
  String get syncErrPairingExpired => 'The pairing code expired';

  @override
  String get syncErrPairingFailed => 'The pairing code did not match';

  @override
  String get syncErrCancelled => 'The sync was cancelled';

  @override
  String get syncErrInternal => 'The sync failed';

  @override
  String get syncHintNetworkNotAllowed =>
      'Trust this network below, or connect to a trusted one';

  @override
  String get syncHintNoNetwork => 'Join a wifi or ethernet network';

  @override
  String get syncPaused => 'Paused';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String syncLastSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String get syncNoSyncYet => 'No sync yet';

  @override
  String get comfortAsk => 'Ask every time';

  @override
  String get comfortActive => 'Only while Sigilbox is open and active';

  @override
  String get comfortUnlocked => 'Whenever the vault is unlocked';

  @override
  String get comfortAskSub =>
      'Every code request shows an approval prompt here';

  @override
  String get comfortActiveSub =>
      'Linked sites are answered automatically while the app is in front';

  @override
  String get comfortUnlockedSub =>
      'Linked sites are answered even in the background. Only use this for a browser you fully trust';

  @override
  String get brAuditCodeServed => 'code served';

  @override
  String get brAuditLinkDenied => 'link denied';

  @override
  String get brAuditLinked => 'linked';

  @override
  String get brAuditDeniedLocked => 'denied, vault locked';

  @override
  String get brAuditDeniedDeclined => 'denied, declined';

  @override
  String get brAuditDeniedInactive => 'denied, inactive';

  @override
  String get brAuditDeniedUnlinked => 'denied, site not linked';

  @override
  String get brAuditDeniedRate => 'denied, rate limited';

  @override
  String get brAuditDeniedUnsupported => 'denied, unsupported';

  @override
  String wordNumber(int n) {
    return 'word $n';
  }

  @override
  String pairingWith(String name) {
    return 'with $name';
  }

  @override
  String promptAccount(String label) {
    return 'Account: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser wants to link this account to:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser asks for the current code for use on:';
  }

  @override
  String brAuditLine(String host, String result) {
    return '$host · $result';
  }

  @override
  String brAuditSub(String browser, String time) {
    return '$browser · $time';
  }

  @override
  String brPortUnavailable(int port) {
    return 'Port $port is not available on this device';
  }

  @override
  String get brLanBindFailed =>
      'The LAN listener could not bind on this network';

  @override
  String get disguiseSearchEvents => 'Search events';

  @override
  String get stfAccountNameLabel => 'Account name';

  @override
  String get synDeviceName => 'Device name';

  @override
  String get synTrustNetworkAutoSync => 'Trust this network for auto sync?';

  @override
  String get brTurnOnBridge => 'Turn on the browser bridge?';

  @override
  String get brRelayAddress => 'Relay address';

  @override
  String get brPairedBrowsers => 'Paired browsers';

  @override
  String get brRecentRequests => 'Recent requests';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Last sync: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# added',
      one: '# added',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# updated',
      one: '# updated',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# removed',
      one: '# removed',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'No changes';

  @override
  String get synJustNow => 'Just now';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# min ago',
      one: '# min ago',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# h ago',
      one: '# h ago',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# d ago',
      one: '# d ago',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The other device deleted # accounts. Apply the same deletions here, or ignore them.',
      one: 'The other device deleted # account. Apply the same deletions here, or ignore them.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Paired devices';

  @override
  String get synAllowedNetworks => 'Allowed networks';

  @override
  String get synNetworkAlreadyTrusted => 'This network is already trusted';

  @override
  String get synAutoSyncOnlyTrusted =>
      'Auto sync only runs on trusted networks';

  @override
  String get synOnlyWifiEthernet =>
      'Only available on wifi or ethernet, never on cellular or VPN';

  @override
  String get synNetworkFallback => 'Network';

  @override
  String get synCurrentNetwork => 'Current network';

  @override
  String get synTrusted => 'Trusted';

  @override
  String get synTurnOffHeader => 'Turn off';

  @override
  String get synReady => 'Ready';

  @override
  String get synLookingForOther => 'Looking for the other device';

  @override
  String get synSyncingState => 'Syncing';

  @override
  String get synOnTrustedNetwork => 'On a trusted network';

  @override
  String get synPairingWorksNoTrust =>
      'Pairing works on this network. Auto sync needs trust.';

  @override
  String get synBothDevicesOpen =>
      'Both devices must be open, unlocked and on the same network';

  @override
  String get synRemoveTrustedNetworkQ => 'Remove trusted network?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'Automatic sync will no longer run on this network.';

  @override
  String get synForgetAllDevicesQ => 'Forget all devices?';

  @override
  String get synTurnOffSyncQ => 'Turn off sync?';

  @override
  String get synEveryPairingRemoved =>
      'Every pairing is removed. Devices will need to pair again.';

  @override
  String get synSyncStopsPairingsKept =>
      'Sync stops. Pairings are kept for next time.';

  @override
  String get synForgetAll => 'Forget all';

  @override
  String get synTurnOffAction => 'Turn off';

  @override
  String get synWordsDoNotMatch => 'Those words do not match any pairing code';

  @override
  String get synEnterAllSixWords => 'Enter all six words, separated by spaces';

  @override
  String get synShowPairingCode => 'Show pairing code';

  @override
  String get synEnterPairingCode => 'Enter pairing code';

  @override
  String get synOrTypeSixWords => 'Or type the six words, separated by spaces';

  @override
  String get synHostPortExample => 'host:port, for example 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Expires in ${seconds}s. The code works once.';
  }

  @override
  String get brTurnOnBody =>
      'A paired browser extension can then ask this app for codes of accounts you link to a website. Only a code for a linked site ever leaves the app, to a browser you paired, inside an encrypted channel. Nothing else is shared.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'When may $name get codes?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return 'Forget $name?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'The browser is unpaired immediately and must pair again to ask for codes.';

  @override
  String get brBridgeIntroBody =>
      'The Sigilbox browser extension can ask this app for the current code of an account you linked to a website. Only a code for a linked site ever leaves the app, only to a browser you paired, inside an encrypted channel. Secrets, accounts and websites are never sent.';

  @override
  String get brRelaySetAddressFirst =>
      'Through a relay server you host. Set the address first';

  @override
  String brThroughRelayUrl(String url) {
    return 'Through $url';
  }

  @override
  String get brNotSet => 'Not set';

  @override
  String brEnterInExtension(int seconds) {
    return 'Enter these in the extension. Expires in ${seconds}s. The code works once.';
  }

  @override
  String get brLinkWebsiteQ => 'Link a website?';

  @override
  String get brSendCodeQ => 'Send a code?';

  @override
  String get brLinkAction => 'Link';

  @override
  String get brSendOnce => 'Send once';

  @override
  String get brPortHint => '1024 to 65535, default 47892';

  @override
  String get setNewPin => 'New PIN';

  @override
  String get setRemovePassphraseBody =>
      'The vault will no longer need a passphrase on this device. Anyone who can open the app storage may be able to open the vault.';

  @override
  String get setRemoveHardwareBody =>
      'The hardware key will no longer protect this vault. Only the passphrase will be needed.';

  @override
  String get setRemoveDuressBody =>
      'The duress PIN will stop working. This does not delete the vault.';

  @override
  String get setupPinWeakBody =>
      'A PIN can be guessed quickly by anyone who copies the vault file. A password or a hardware key is much stronger.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# accounts ready to import',
      one: '# account ready to import',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Sign in to Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Steam Guard code';

  @override
  String get stfWaitingForSteam => 'Waiting for Steam';

  @override
  String get stfConfirmBySms => 'Confirm by SMS';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard is on';

  @override
  String get stfWebCannotCall =>
      'The browser cannot call Steam. Use the phone or desktop app to enroll Steam Guard and to allow confirmations. Codes already in the vault still work here.';

  @override
  String get stfMoveSteamGuardBody =>
      'This moves Steam Guard onto this device. Steam may ask for an email code, a code from the current authenticator, or an approval in the Steam app. The password is sent to Steam and is not stored.';

  @override
  String get stfSignInLoadBody =>
      'Sign in to load confirmations for this account. The password is sent to Steam and is not stored.';

  @override
  String get stfHidePassword => 'Hide password';

  @override
  String get stfShowPassword => 'Show password';

  @override
  String get stfEnterEmailCode => 'Enter the code Steam emailed you.';

  @override
  String get stfEnterAuthCode =>
      'Enter the code from the authenticator that is active now.';

  @override
  String get stfWriteRevocation =>
      'Write down the revocation code before you enter the SMS code. Steam uses it if you lose this device. The authenticator is already saved in the vault.';

  @override
  String get stfSmsCode => 'SMS code';

  @override
  String get stfSteamNoCode => 'Steam did not return a code';

  @override
  String get stfSetupGone => 'The Steam setup is no longer in the vault';

  @override
  String get stcCannotConfirmYet =>
      'This account can make codes, and it cannot confirm trades yet. Enroll Steam Guard, or import a maFile that includes the identity secret and device id.';

  @override
  String get stcConfirmationsForGuard =>
      'Confirmations are for Steam Guard accounts.';

  @override
  String get stcSignInOnceConfirmations =>
      'Sign in once so Sigilbox can ask Steam what is waiting. The session stays in the vault.';

  @override
  String get stqSignInOnceApprove =>
      'Sign in once so Sigilbox can approve this sign-in.';

  @override
  String get stqSharedSecretMissing => 'Shared secret is missing';

  @override
  String get stqSignInLink => 'Sign-in link';

  @override
  String get stqCanFinish => 'Steam can finish signing in on that device.';

  @override
  String get stqDenied => 'That sign-in was denied.';

  @override
  String get stqLocationMismatch =>
      'The sign-in location does not match this device.';

  @override
  String get stqManyAttempts =>
      'Steam has seen a lot of sign-in attempts on this request.';

  @override
  String get stqNetworkNew => 'This network has not signed in before.';

  @override
  String get stqSteamSignIn => 'Steam sign-in';

  @override
  String get stqSteamClient => 'Steam client';

  @override
  String get stqMobileApp => 'Mobile app';

  @override
  String get stqUnknownDevice => 'Unknown device';

  @override
  String get bioUnlockSigilbox => 'Unlock Sigilbox';
}
