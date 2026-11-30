// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get back => 'Zurück';

  @override
  String get next => 'Weiter';

  @override
  String get password => 'Passwort';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert';

  @override
  String get close => 'Schließen';

  @override
  String get done => 'Fertig';

  @override
  String get unlock => 'Entsperren';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Geben Sie Ihre Passphrase ein';

  @override
  String get useBiometrics => 'Biometrie verwenden';

  @override
  String get useBiometricsUnlock => 'Verwenden Sie Biometrie zum Entsperren';

  @override
  String get biometricsLockedOut =>
      'Die Biometrie ist gesperrt. Verwenden Sie Ihre Passphrase oder versuchen Sie es später erneut';

  @override
  String get biometricsFailed => 'Die Biometrie hat den Tresor nicht entsperrt';

  @override
  String get hardwareKeyRequired => 'Hardware-Schlüssel erforderlich';

  @override
  String get hardwareKeyNotRead => 'Hardware-Schlüssel wurde nicht gelesen';

  @override
  String get hardwareKeyTouch => 'Berühren Sie den Hardware-Schlüssel';

  @override
  String get enterPasswordThenKey =>
      'Geben Sie das Passwort ein und berühren Sie dann den Hardware-Schlüssel';

  @override
  String get enterPinThenKey =>
      'Geben Sie die PIN ein und berühren Sie dann den Hardware-Schlüssel';

  @override
  String get deviceCannotReadKey =>
      'Dieses Gerät kann den Hardware-Schlüssel nicht lesen';

  @override
  String get hardwareKeyTransportHint =>
      'USB unter Linux und Android. NFC unter Android und iOS.';

  @override
  String get passphraseMismatch => 'Die Passphrase stimmte nicht überein';

  @override
  String get pinPadHint => 'Geben Sie Ihre PIN ein';

  @override
  String get setupWelcomeTitle => 'Der Tresor ist versiegelt';

  @override
  String get setupChooseLock => 'Wählen Sie eine Sperre';

  @override
  String get setupSetLock => 'Sperre festlegen';

  @override
  String get setupChoosePin => 'Wählen Sie eine PIN';

  @override
  String get setupEnterPinAgain => 'PIN erneut eingeben';

  @override
  String get setupConfirmPassword => 'Passwort bestätigen';

  @override
  String get setupCreateVault => 'Tresor erstellen';

  @override
  String get setupPinsMismatch => 'Die PINs stimmten nicht überein';

  @override
  String get setupPasswordsMismatch => 'Die Passwörter stimmten nicht überein';

  @override
  String get setupPinLength => 'Die PIN muss 6 bis 12 Ziffern haben';

  @override
  String get setupAddAccount => 'Fügen Sie ein Konto auf Ihre Art hinzu';

  @override
  String get setupCodesStayHere => 'Codes bleiben hier';

  @override
  String get setupImportBackup => 'Backup oder Export importieren';

  @override
  String get setupSkipForNow => 'Vorerst überspringen';

  @override
  String get setupStartAgain => 'Von vorne beginnen';

  @override
  String get importAccountsTitle => 'Konten importieren';

  @override
  String get importAccountsBody =>
      'Fügen Sie sie dem Tresor hinzu oder ersetzen Sie alle gespeicherten Konten.';

  @override
  String get importFinished => 'Import abgeschlossen.';

  @override
  String get importFileUnreadable => 'Diese Datei konnte nicht gelesen werden';

  @override
  String get backupPassword => 'Backup-Passwort';

  @override
  String get chooseFile => 'Datei wählen';

  @override
  String get continueButton => 'Weiter';

  @override
  String get replace => 'Ersetzen';

  @override
  String get supportedFormats => 'Unterstützte Formate';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Konten importiert.',
      one: '# Konto importiert.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Einträge wurden übersprungen.',
      one: '# Eintrag wurde übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'QR scannen';

  @override
  String get cameraUnavailable =>
      'Die Kamera ist nicht verfügbar. Fügen Sie stattdessen den Link ein.';

  @override
  String get shareQrTitle => 'Als QR teilen';

  @override
  String get shareQrWarning =>
      'Jeder, der dies scannt, kann Ihre Codes erzeugen. Zeigen Sie ihn nur einem Gerät, das Ihnen gehört.';

  @override
  String get accountGone => 'Dieses Konto ist weg';

  @override
  String get vaultOpenError => 'Der Tresor konnte nicht geöffnet werden';

  @override
  String get startFreshTitle => 'Neu beginnen?';

  @override
  String get startFresh => 'Neu beginnen';

  @override
  String get startFreshDelete => 'Löschen und neu beginnen';

  @override
  String get startFreshFromBackup => 'Aus einem Backup neu beginnen';

  @override
  String get addAccountTitle => 'Konto hinzufügen';

  @override
  String get addScanQr => 'QR scannen';

  @override
  String get addScanQrHint =>
      'Richten Sie die Kamera auf einen Einrichtungscode';

  @override
  String get addManual => 'Manuell eingeben';

  @override
  String get addManualHint =>
      'Geben Sie das Geheimnis und die Details selbst ein';

  @override
  String get addImportFile => 'Datei importieren';

  @override
  String get addImportFileHint => 'Konten aus einer anderen App übernehmen';

  @override
  String get addImportImage => 'QR-Bild importieren';

  @override
  String get addImportImageHint =>
      'Einrichtungscodes aus einem Screenshot oder Foto lesen';

  @override
  String get addPasteLink => 'Link einfügen';

  @override
  String get addPasteLinkHint =>
      'Einen otpauth-Link aus der Zwischenablage verwenden';

  @override
  String get addSteam => 'Steam Guard einrichten';

  @override
  String get addSteamHint => 'Einen Steam-Authenticator hierher verschieben';

  @override
  String get vaultBrokenBody =>
      'Die beschädigte Tresordatei wird endgültig gelöscht. Was nur darin gespeichert war, kann nicht wiederhergestellt werden.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Schließt in # Sekunden',
      one: 'Schließt in # Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'otpauth-Link';

  @override
  String get biometricInvalidated =>
      'Die Biometrie hat sich auf diesem Gerät geändert. Entsperren Sie mit Ihrer Passphrase und aktivieren Sie dann die biometrische Entsperrung erneut';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Erneut versuchen in # Sekunden',
      one: 'Erneut versuchen in # Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Stecken Sie den Schlüssel in ein Linux- oder Android-Gerät oder halten Sie ihn an ein Android- oder iOS-Telefon.';

  @override
  String get importPickFileBody =>
      'Wählen Sie eine Exportdatei aus einer anderen App. Verschlüsselte Dateien fragen nach ihrem Backup-Passwort. Sigilbox-Tresorkopien und -Backups öffnen sich mit der Passphrase, die beim Schreiben aktuell war.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Geben Sie das $app-Backup-Passwort ein';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Konten',
      one: '# Konto',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Hinzufügen';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import abgeschlossen. # Einträge wurden übersprungen.',
      one: 'Import abgeschlossen. # Eintrag wurde übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Sprache';

  @override
  String get systemDefault => 'Systemsprache';

  @override
  String get setupPinExplain =>
      'Eine PIN hat 6 bis 12 Ziffern. Ein Passwort hat mindestens 8 Zeichen. Auf einem Telefon oder Desktop können Sie dies überspringen. Ein Browser-Tresor braucht immer eine Passphrase.';

  @override
  String get setupRestoreExplain =>
      'Importieren Sie ein Backup oder eine Seed-Datei und wählen Sie eine neue Sperre. Dieses Gerät hat keinen lesbaren Tresor mehr.';

  @override
  String get setupAddExplain =>
      'Scannen Sie einen QR-Code, fügen Sie einen otpauth-Link ein, geben Sie ein Geheimnis ein, importieren Sie ein Backup oder registrieren Sie Steam Guard in der Telefon- oder Desktop-App.';

  @override
  String get setupVaultExplain =>
      'Geheimnisse liegen in einem AES-256-GCM-Tresor. Eine PIN oder ein Passwort umhüllt den Schlüssel mit Argon2id, und eine YubiKey kann zusätzlich verlangt werden. Android blockiert Screenshots, und kopierte Codes können sich selbst löschen.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox erzeugt TOTP-, HOTP- und Steam-Guard-Codes auf diesem Gerät. Codes bleiben hier. Steam-Registrierung, Bestätigungen und QR-Anmeldung kontaktieren Steam nur, wenn Sie sie starten.';

  @override
  String get vaultEmptyTitle => 'Noch keine Konten';

  @override
  String get vaultEmptyBody =>
      'Fügen Sie ein TOTP-, HOTP- oder Steam-Guard-Konto hinzu.';

  @override
  String get vaultNoMatch => 'Nichts gefunden';

  @override
  String get vaultNoMatchHint => 'Versuchen Sie eine andere Suche oder Gruppe.';

  @override
  String get vaultAllAccounts => 'Alle Konten';

  @override
  String get vaultFavorites => 'Favoriten';

  @override
  String get vaultGroups => 'Gruppen';

  @override
  String get search => 'Suchen';

  @override
  String get searchShortcut => 'Suchen (Strg+F)';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get sync => 'Synchronisieren';

  @override
  String get import => 'Importieren';

  @override
  String get lock => 'Sperren';

  @override
  String get lockShortcut => 'Sperren (Strg+L)';

  @override
  String get addAccountShortcut => 'Konto hinzufügen (Strg+N)';

  @override
  String get lockNeedsPin =>
      'Das Sperren ist verfügbar, sobald eine PIN gesetzt ist';

  @override
  String get moreActions => 'Weitere Aktionen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get shareAccount => 'Dieses Konto teilen';

  @override
  String get showQrCode => 'QR-Code zeigen';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountBody => 'Dies entfernt das Geheimnis aus dem Tresor.';

  @override
  String get shareQrBody =>
      'Der QR-Code trägt das Kontogeheimnis. Jeder, der ihn scannt, kann Ihre Codes erzeugen.';

  @override
  String get pinToTop => 'Oben anheften';

  @override
  String get unpin => 'Loslösen';

  @override
  String get nextCode => 'Nächster Code';

  @override
  String get confirmations => 'Bestätigungen';

  @override
  String get approveSignIn => 'Anmeldung genehmigen';

  @override
  String get finishSteamSetup => 'Steam-Einrichtung abschließen';

  @override
  String get signInWithQr => 'Mit QR anmelden';

  @override
  String get linkedWebsites => 'Verknüpfte Websites';

  @override
  String get confirmPassphrase => 'Passphrase bestätigen';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String backupFailing(String error) {
    return 'Die automatischen Backups schlagen fehl. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Ein gekoppelter Browser kann den Code dieses Kontos anfordern auf:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Code läuft in # Sekunden ab',
      one: 'Code läuft in # Sekunde ab',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Ein';

  @override
  String get off => 'Aus';

  @override
  String get chooseIcon => 'Symbol wählen';

  @override
  String get searchIcons => 'Symbole suchen';

  @override
  String get iconAuto => 'Auto';

  @override
  String get iconLetter => 'Buchstabe';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Sekunden',
      one: '# Sekunde',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Minuten',
      one: '# Minute',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'Sofort';

  @override
  String get autoLockNever => 'Nie';

  @override
  String get sortIssuer => 'Aussteller';

  @override
  String get sortAccountName => 'Kontoname';

  @override
  String get sortManual => 'Manuell';

  @override
  String get launcherCalculator => 'Rechner';

  @override
  String get launcherCalendar => 'Kalender';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get secDisplay => 'Anzeige';

  @override
  String get secSecurity => 'Sicherheit';

  @override
  String get secBackup => 'Backup und Import';

  @override
  String get secSync => 'Synchronisation';

  @override
  String get secBrowser => 'Browser-Erweiterung';

  @override
  String get secAbout => 'Über';

  @override
  String get appearanceTile => 'Erscheinungsbild';

  @override
  String get appearanceSubtitle => 'Theme, Akzent, Schriften und Größen';

  @override
  String get sortTile => 'Sortierung';

  @override
  String get hideCodesTile => 'Codes bis zum Antippen verbergen';

  @override
  String get keepAwakeTile => 'Bildschirm wach halten';

  @override
  String get vaultPassphrase => 'Tresor-Passphrase';

  @override
  String get passphraseType => 'Passphrasentyp';

  @override
  String get changePassphrase => 'Passphrase ändern';

  @override
  String get removePassphrase => 'Passphrase entfernen';

  @override
  String get passphraseUpdated => 'Passphrase aktualisiert';

  @override
  String get passphraseRemoved => 'Passphrase entfernt';

  @override
  String get currentPassphrase => 'Aktuelle Passphrase';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get atLeast8 => 'Mindestens 8 Zeichen';

  @override
  String get pinDigits => '4 bis 12 Ziffern';

  @override
  String get pinWeakWarning =>
      'Eine PIN kann von jedem, der die Tresordatei kopiert, schnell erraten werden. Ein Passwort oder ein Hardware-Schlüssel ist viel stärker.';

  @override
  String get passwordsMismatch => 'Die Passwörter stimmten nicht überein';

  @override
  String get entriesMismatch => 'Die Eingaben stimmten nicht überein';

  @override
  String get confirmMismatch => 'Die Bestätigung stimmte nicht überein';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get current => 'Aktuell';

  @override
  String get autoLockTile => 'Automatische Sperre';

  @override
  String get biometricUnlock => 'Biometrische Entsperrung';

  @override
  String get biometricSubtitle =>
      'Entsperrt mit Ihrem Fingerabdruck oder Gesicht. Der Schlüssel bleibt im Android Keystore';

  @override
  String get biometricStoreKey =>
      'Speichert einen Tresorschlüssel im sicheren Speicher';

  @override
  String get biometricHardwareConflict =>
      'Schalten Sie den Hardware-Schlüssel aus, bevor Sie Biometrie verwenden';

  @override
  String get noBiometrics => 'Keine Biometrie auf diesem Gerät';

  @override
  String get hardwareKeyEnroll => 'Hardware-Schlüssel registrieren';

  @override
  String get hardwareKeyEnrolled => 'Hardware-Schlüssel registriert';

  @override
  String get hardwareKeyRemoved => 'Hardware-Schlüssel entfernt';

  @override
  String get hardwareKeyRemove => 'Hardware-Schlüssel entfernen';

  @override
  String get hardwareKeyReplace => 'Hardware-Schlüssel ersetzen';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 auf Slot 2, über USB oder NFC, zusätzlich zur PIN oder zum Passwort';

  @override
  String get hardwareKeyTransport =>
      'USB unter Linux und Android. NFC unter Android und iOS';

  @override
  String get blockScreenshots => 'Screenshots blockieren';

  @override
  String get blockScreenshotsAndroid =>
      'Android blockiert Screenshots und Bildschirmaufzeichnung';

  @override
  String get blockScreenshotsOther =>
      'Nur Android. Andere Plattformen verdecken Codes im App-Wechsler';

  @override
  String get clipboardTile => 'Zwischenablage leeren';

  @override
  String get clipboardSection => 'Zwischenablage';

  @override
  String get duressPin => 'Notfall-PIN';

  @override
  String get duressPinSet => 'Notfall-PIN festlegen';

  @override
  String get duressPinChange => 'Notfall-PIN ändern';

  @override
  String get duressPinRemove => 'Notfall-PIN entfernen';

  @override
  String get duressPinSaved => 'Notfall-PIN gespeichert';

  @override
  String get duressPinWipes => 'Die Notfall-PIN löscht den Tresor';

  @override
  String get duressScreen => 'Notfallbildschirm';

  @override
  String get duressKeepDisguise =>
      'Die Tarnung bleibt. Stellen Sie nur aus einem Backup wieder her';

  @override
  String get disguiseTile => 'Tarnung';

  @override
  String get disguiseSubtitle => 'Öffnet die Tarnung und zeigt keine Codes';

  @override
  String get launcherIcon => 'Startsymbol';

  @override
  String launcherAppliedNote(String label) {
    return '$label. Der Startbildschirm kann einen Moment brauchen';
  }

  @override
  String get needsPinFirst =>
      'Legen Sie zuerst eine PIN oder ein Passwort fest';

  @override
  String get lockTile => 'Sperre';

  @override
  String get processSandbox => 'Prozess-Sandbox';

  @override
  String get autoBackups => 'Automatische Backups';

  @override
  String get backupCopyNote =>
      'Kopien des verschlüsselten Tresors, geschützt durch Ihre Passphrase';

  @override
  String get backupNoPassphraseNote =>
      'Backups kopieren den verschlüsselten Tresor, sie sind also nur mit einer Passphrase lesbar. Dieser Tresor hat keine.';

  @override
  String get backupNeedFolder =>
      'Automatische Backups brauchen einen Ordner, in den die App schreiben kann. Verwenden Sie auf dieser Plattform Exportieren.';

  @override
  String get backupNow => 'Jetzt sichern';

  @override
  String get backupSaved => 'Backup gespeichert';

  @override
  String get backupVerified => 'Backup geschrieben und verifiziert';

  @override
  String get backupFolderHint =>
      'Wählen Sie wegen der Sandbox einen Ordner unter Dokumente, Downloads oder Desktop';

  @override
  String get folderBad => 'Dieser Ordner konnte nicht verwendet werden';

  @override
  String get folderTile => 'Ordner';

  @override
  String get frequencyTile => 'Häufigkeit';

  @override
  String get freqAfterChange => 'Nach jeder Änderung';

  @override
  String get freqDaily => 'Täglich';

  @override
  String get freqWeekly => 'Wöchentlich';

  @override
  String get backupsToKeep => 'Zu behaltende Backups';

  @override
  String get lastBackup => 'Letztes Backup';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Noch kein Backup geschrieben';

  @override
  String get notChosen => 'Nicht gewählt';

  @override
  String get exportEncrypted => 'Verschlüsseltes Backup exportieren';

  @override
  String get exportSeed => 'Seed-Datei exportieren';

  @override
  String get seedSavedNote =>
      'Seed-Datei gespeichert. Sie ist nicht verschlüsselt';

  @override
  String get exportCancelled => 'Export abgebrochen';

  @override
  String get confirmExportTitle => 'Export bestätigen';

  @override
  String get confirmEraseTitle => 'Löschen bestätigen';

  @override
  String get confirmWipeTitle => 'Vollständiges Löschen bestätigen';

  @override
  String get typeExport => 'Geben Sie EXPORT ein';

  @override
  String get typeErase => 'Geben Sie ERASE ein';

  @override
  String get typeWipe => 'Geben Sie WIPE ein';

  @override
  String get wipeNotEnabled => 'Vollständiges Löschen war nicht aktiviert';

  @override
  String get notEncryptedConfirm =>
      'Nicht verschlüsselt. Vor dem Speichern bestätigen';

  @override
  String get eraseVault => 'Tresor löschen';

  @override
  String get eraseVaultSubtitle =>
      'Löscht alle Konten und zeigt die Einrichtung erneut';

  @override
  String get eraseConfirmBody =>
      'Dies löscht alle Konten auf diesem Gerät. Bereits gespeicherte Backups werden nicht gelöscht. Es gibt kein Zurück.';

  @override
  String get erase => 'Löschen';

  @override
  String get importTile => 'Importieren';

  @override
  String get syncOff => 'Aus. Koppeln Sie Geräte in Ihrem lokalen Netzwerk';

  @override
  String get syncOn => 'Ein. Geräte koppeln sich in Ihrem lokalen Netzwerk';

  @override
  String get bridgeTile => 'Browser-Bridge';

  @override
  String get bridgeOff =>
      'Aus. Lassen Sie einen gekoppelten Browser Codes anfragen';

  @override
  String get bridgeOn =>
      'Ein. Gekoppelte Browser können Codes verknüpfter Seiten anfragen';

  @override
  String get steamAlerts => 'Steam-Bestätigungsalarme';

  @override
  String get steamAlertsSubtitle =>
      'Benachrichtigt, solange der Tresor entsperrt ist. Prüfungen stoppen beim Sperren.';

  @override
  String get needsAttention => 'Braucht Ihre Aufmerksamkeit';

  @override
  String get checking => 'Wird geprüft';

  @override
  String get livePreviewNote => 'Live-Vorschau, gilt überall';

  @override
  String aboutVersion(String version) {
    return 'Version $version. Apache License 2.0. Codes werden auf dem Gerät erzeugt.';
  }

  @override
  String get noneSet => 'Nichts gesetzt';

  @override
  String get notAvailableBrowser => 'Im Browser nicht verfügbar';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Bytes',
      one: '# Byte',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => 'Hardware-Schlüssel registrieren';

  @override
  String get whileAppOpen => 'Während Sigilbox offen ist';

  @override
  String get themeSigilDark => 'Sigil dunkel';

  @override
  String get themeAmoled => 'Amoled-Schwarz';

  @override
  String get themePaperLight => 'Papier hell';

  @override
  String get themeDusk => 'Dämmerung';

  @override
  String get themeContrast => 'Hoher Kontrast';

  @override
  String get themeSystem => 'System';

  @override
  String get accentCopper => 'Kupfer';

  @override
  String get accentAmber => 'Bernstein';

  @override
  String get accentRose => 'Rosa';

  @override
  String get accentViolet => 'Violett';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentAzure => 'Azur';

  @override
  String get accentTeal => 'Petrol';

  @override
  String get accentGreen => 'Grün';

  @override
  String get accentLime => 'Limette';

  @override
  String get accentGraphite => 'Graphit';

  @override
  String get accentCustom => 'Benutzerdefiniert';

  @override
  String get fontSameAsInterface => 'Wie die Oberfläche';

  @override
  String get densityCompact => 'Kompakt';

  @override
  String get densityComfortable => 'Komfortabel';

  @override
  String get densitySpacious => 'Großzügig';

  @override
  String get sizeSmall => 'Klein';

  @override
  String get sizeMedium => 'Mittel';

  @override
  String get sizeLarge => 'Groß';

  @override
  String get sizeXlarge => 'Extra groß';

  @override
  String get cornerSharp => 'Scharf';

  @override
  String get cornerRounded => 'Abgerundet';

  @override
  String get cornerRound => 'Rund';

  @override
  String get motionSystem => 'System';

  @override
  String get motionReduce => 'Reduzieren';

  @override
  String get motionFull => 'Voll';

  @override
  String get appearancePreview => 'Vorschau';

  @override
  String get appearancePreviewNote =>
      'Ihre Codes und Einstellungen verwenden diese Farben und Schriften überall, einschließlich des Sperrbildschirms.';

  @override
  String get accentAdjusted => 'Für Lesbarkeit angepasst';

  @override
  String get themeSection => 'Theme';

  @override
  String get accentSection => 'Akzent';

  @override
  String get interfaceFont => 'Oberflächenschrift';

  @override
  String get codeFontTile => 'Code-Schrift';

  @override
  String textSize(int percent) {
    return 'Textgröße $percent%';
  }

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get densityTile => 'Dichte';

  @override
  String get codeSizeTile => 'Code-Größe';

  @override
  String get cornersTile => 'Ecken';

  @override
  String get motionTile => 'Animationen';

  @override
  String get countdownRings => 'Countdown-Ringe';

  @override
  String get resetAppearance => 'Erscheinungsbild zurücksetzen';

  @override
  String get resetAppearanceBody =>
      'Theme, Akzent, Schriften, Größen und Dichte kehren zu den Standardwerten zurück.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Theme $name';
  }

  @override
  String get formAccount => 'Konto';

  @override
  String get formAddWebsite => 'Website hinzufügen';

  @override
  String get formAlgorithm => 'Algorithmus';

  @override
  String get formAlreadyListed => 'Bereits aufgeführt';

  @override
  String get formMaxWebsites => 'Höchstens 5 Websites pro Konto';

  @override
  String get formCounter => 'Zähler';

  @override
  String get formDeviceId => 'Geräte-ID';

  @override
  String get formDigits => 'Ziffern';

  @override
  String get formEditTitle => 'Konto bearbeiten';

  @override
  String get formGroup => 'Gruppe';

  @override
  String get formWebsitesHint =>
      'Hosts, die ein gekoppelter Browser verwenden darf, wie example.com';

  @override
  String get formIdentitySecret => 'Identitätsgeheimnis';

  @override
  String get formIssuer => 'Aussteller';

  @override
  String get formDeviceIdHint =>
      'Sieht aus wie android: gefolgt von einer UUID';

  @override
  String get formIconHint =>
      'Wird aus dem Namen gewählt, oder wählen Sie einen Buchstaben';

  @override
  String get formNeededForConfirmations => 'Für Bestätigungen nötig';

  @override
  String get formNote => 'Notiz';

  @override
  String get formPeriod => 'Zeitraum';

  @override
  String get formRevocationCode => 'Widerrufscode';

  @override
  String get formSecret => 'Geheimnis';

  @override
  String get formSharedSecret => 'Geteiltes Geheimnis';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Das ist kein gültiger Hostname';

  @override
  String get formType => 'Typ';

  @override
  String get formWebsites => 'Websites';

  @override
  String formAutoService(String service) {
    return 'Auto, $service';
  }

  @override
  String get formAutoLetter => 'Auto, Buchstabe';

  @override
  String get iconLetterShort => 'Buchstabe';

  @override
  String get hexColor => 'Hex-Farbe';

  @override
  String get hexColorHint => 'Sechs Hex-Ziffern verwenden, wie d7a15e';

  @override
  String get useThisColor => 'Diese Farbe verwenden';

  @override
  String get lightness => 'Helligkeit';

  @override
  String accentSemantics(String label) {
    return 'Akzent $label';
  }

  @override
  String get vaultFileUnreadable =>
      'Die Tresordatei konnte nicht gelesen werden';

  @override
  String get passphraseRequiredBrowser =>
      'Im Browser ist eine Passphrase erforderlich';

  @override
  String get vaultCreateFailed => 'Der Tresor konnte nicht erstellt werden';

  @override
  String get fileOpenFailed => 'Diese Datei konnte nicht geöffnet werden';

  @override
  String get fileSaveFailed => 'Die Datei konnte nicht gespeichert werden';

  @override
  String get unlockFirst => 'Entsperren Sie zuerst den Tresor';

  @override
  String get setPinOrPasswordFirst =>
      'Legen Sie zuerst eine PIN oder ein Passwort fest';

  @override
  String get deviceNoHardwareKey =>
      'Dieses Gerät kann nicht mit einem Hardware-Schlüssel kommunizieren';

  @override
  String get touchCurrentHardwareKey =>
      'Berühren Sie den aktuellen Hardware-Schlüssel';

  @override
  String get noHardwareEnrolled => 'Kein Hardware-Schlüssel registriert';

  @override
  String get typeEraseConfirm => 'Geben Sie ERASE ein, um zu bestätigen';

  @override
  String get vaultMissing => 'Der Tresor fehlt';

  @override
  String get currentPassphraseMismatch =>
      'Die aktuelle Passphrase stimmte nicht überein';

  @override
  String get browserVaultNeedsPassphrase =>
      'Der Browser-Tresor braucht eine Passphrase';

  @override
  String get noPassphraseSet => 'Keine Passphrase gesetzt';

  @override
  String get removeHardwareFirst =>
      'Entfernen Sie zuerst den Hardware-Schlüssel';

  @override
  String get setVaultPinFirst => 'Legen Sie zuerst eine Tresor-PIN fest';

  @override
  String get duressPinLength => 'Die Notfall-PIN muss 4 bis 12 Ziffern haben';

  @override
  String get duressPinDifferent =>
      'Wählen Sie eine PIN, die sich von der Tresor-PIN unterscheidet';

  @override
  String get duressPinAlreadySet => 'Diese Notfall-PIN ist bereits gesetzt';

  @override
  String get setPinBeforeDisguise =>
      'Legen Sie eine PIN fest, bevor Sie die App tarnen';

  @override
  String get calculatorNeedsNumericPin =>
      'Die Rechner-Tarnung braucht eine numerische PIN';

  @override
  String get passwordLengthError => 'Das Passwort muss 8 bis 128 Zeichen haben';

  @override
  String get saveFailedKeepsMemory =>
      'Ihre Änderungen konnten nicht gespeichert werden. Sie bleiben im Speicher, bis der Tresor geschrieben werden kann. Versuchen Sie es erneut oder exportieren Sie ein Backup.';

  @override
  String get steamConfirmationTitle => 'Steam-Bestätigung';

  @override
  String get browserApprovalAlert =>
      'Ein gekoppelter Browser bittet um Genehmigung';

  @override
  String steamConfirmationWaiting(String who) {
    return 'Eine Bestätigung wartet auf $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Steam-Bestätigungen warten.',
      one: '# Steam-Bestätigung wartet.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'Der Tresorschlüssel fehlt. Importieren Sie ein Backup, um ihn wiederherzustellen';

  @override
  String get vaultUnreadableRestore =>
      'Die Tresordatei konnte nicht gelesen werden. Importieren Sie ein Backup, um sie wiederherzustellen.';

  @override
  String get backupErrorFolderMissing => 'Der Backup-Ordner fehlt';

  @override
  String get backupErrorPermission =>
      'Die App hat die Schreibberechtigung für den Backup-Ordner verloren';

  @override
  String get backupErrorVerify =>
      'Das Backup konnte nach dem Schreiben nicht verifiziert werden';

  @override
  String get backupErrorWrite => 'Das Backup konnte nicht geschrieben werden';

  @override
  String get importTooMany => 'Diese Datei enthält zu viele Konten';

  @override
  String get importUnreadable => 'Diese Datei konnte nicht gelesen werden';

  @override
  String get importFileTooLarge => 'Diese Datei ist zu groß';

  @override
  String get importNeedsHardwareKey =>
      'Dieses Backup braucht den Hardware-Schlüssel, mit dem es geschrieben wurde';

  @override
  String get importWrongPassword =>
      'Dieses Passwort hat das Backup nicht geöffnet';

  @override
  String get importFileEmpty => 'Diese Datei ist leer';

  @override
  String get importImageTooLarge => 'Dieses Bild ist zu groß';

  @override
  String get importNoQr => 'In diesem Bild wurde kein QR-Code gefunden';

  @override
  String get importQrNotAccount => 'Dieser QR-Code ist kein Kontolink';

  @override
  String get importBackupNoAccounts => 'Das Backup enthält keine Konten';

  @override
  String get importFormatUnsupported =>
      'Dieses Dateiformat wird nicht unterstützt';

  @override
  String get importNoLinks => 'Keine Kontolinks gefunden';

  @override
  String get importNoAccounts => 'Keine Konten gefunden';

  @override
  String get importMigrationNoData => 'Der Migrationslink enthielt keine Daten';

  @override
  String get importNotOtpauth => 'Der Link ist kein otpauth-Link';

  @override
  String get importNoSecret => 'Der Link hat kein Geheimnis';

  @override
  String get importMigrationNoAccounts =>
      'Der Migrationslink enthielt keine Konten';

  @override
  String get importMigrationNoSecret =>
      'Der Migrationseintrag enthielt kein Geheimnis';

  @override
  String get importAegisIncomplete => 'Diese Aegis-Datei ist unvollständig';

  @override
  String get importAegisNoSlot => 'Diese Aegis-Datei hat keinen Passwort-Slot';

  @override
  String get importAegisUnsupported =>
      'Diese Aegis-Datei verwendet nicht unterstützte Parameter';

  @override
  String get importAegisNoAccounts => 'Diese Aegis-Datei enthält keine Konten';

  @override
  String get importTwofasIncomplete => 'Diese 2FAS-Datei ist unvollständig';

  @override
  String get importTwofasNoAccounts => 'Diese 2FAS-Datei enthält keine Konten';

  @override
  String get importBitwardenLocked =>
      'Dieser Bitwarden-Export ist an sein Konto gebunden. Exportieren Sie stattdessen eine passwortgeschützte Datei';

  @override
  String get importBitwardenUnsupported =>
      'Diese Bitwarden-Datei verwendet nicht unterstützte Parameter';

  @override
  String get importBitwardenUnknownKdf =>
      'Diese Bitwarden-Datei verwendet eine unbekannte Schlüsselableitung';

  @override
  String get importBitwardenIncomplete =>
      'Diese Bitwarden-Datei ist unvollständig';

  @override
  String get importBitwardenNoCodes =>
      'Diese Bitwarden-Datei enthält keine Konten mit Codes';

  @override
  String get importBitwardenEncType =>
      'Diese Bitwarden-Datei verwendet einen nicht unterstützten Verschlüsselungstyp';

  @override
  String get importTruncated => 'Diese Datei ist abgeschnitten';

  @override
  String get importProtonNoAccounts =>
      'Dieses Proton-Backup enthält keine Konten';

  @override
  String get importProtonIncomplete => 'Dieses Proton-Backup ist unvollständig';

  @override
  String get importProtonVersion =>
      'Diese Proton-Backup-Version wird nicht unterstützt';

  @override
  String get importLinkSkipped =>
      'Ein Link, der nicht gelesen werden konnte, wurde übersprungen';

  @override
  String get importFmtSigilbox => 'Sigilbox-Backups und Seed-Dateien';

  @override
  String get importFmtAegis => 'Aegis, einfach und verschlüsselt';

  @override
  String get importFmtAndotp => 'andOTP, einfach und verschlüsselt';

  @override
  String get importFmtTwofas => '2FAS, einfach und verschlüsselt';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), einfach und verschlüsselt';

  @override
  String get importFmtProton =>
      'Proton Authenticator, einfach und verschlüsselt';

  @override
  String get importFmtBitwarden =>
      'Bitwarden JSON, einfach und passwortgeschützt';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Google-Authenticator-Migrationslinks';

  @override
  String get importFmtSteam => 'Steam-maFiles';

  @override
  String get importFmtOtpauth =>
      'otpauth-Links und Klartextlisten (ente Auth, WinAuth und andere)';

  @override
  String get importFmtQr =>
      'QR-Code-Bilder (Screenshots und Fotos von Einrichtungscodes)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Wenn Steam Sie gebeten hat, diese Anmeldung zu genehmigen, akzeptieren Sie sie in der Steam-App. Sigilbox wartet hier, bis Steam antwortet.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard lebt jetzt in Sigilbox. Der bisherige Authenticator wird keine Codes mehr erzeugen. Bewahren Sie den Widerrufscode woanders auf.';

  @override
  String get stfRevocationCode => 'Widerrufscode';

  @override
  String get stfRevocationCodeCopied => 'Widerrufscode kopiert';

  @override
  String get stcConfirmations => 'Bestätigungen';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam braucht noch den SMS-Code, bevor dieser Authenticator fertig ist. Der Widerrufscode steht auf dem Einrichtungsbildschirm.';

  @override
  String get stcFinishSetup => 'Einrichtung abschließen';

  @override
  String get stcSetUpSteamGuard => 'Steam Guard einrichten';

  @override
  String get stcSignIn => 'Anmelden';

  @override
  String get stcSignInAgain => 'Erneut anmelden';

  @override
  String get stcAllow => 'Erlauben';

  @override
  String get stcDeny => 'Ablehnen';

  @override
  String get stcThatAccountIsNoLonger =>
      'Dieses Konto ist nicht mehr im Tresor';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'Der Browser kann Steam nicht erreichen. Öffnen Sie Sigilbox auf einem Telefon oder Desktop, um Bestätigungen zu erlauben oder abzulehnen. Codes funktionieren hier weiterhin.';

  @override
  String get stcNothingIsWaiting => 'Nichts wartet.';

  @override
  String get stcRefresh => 'Aktualisieren';

  @override
  String get stqApproveASignIn => 'Anmeldung genehmigen';

  @override
  String get stqScanQr => 'QR scannen';

  @override
  String get stqLookUpSignIn => 'Anmeldung suchen';

  @override
  String get stqApproveAnother => 'Weitere genehmigen';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'Der Browser kann Steam nicht erreichen. Öffnen Sie Sigilbox auf einem Telefon oder Desktop, um eine QR-Anmeldung zu genehmigen. Codes funktionieren hier weiterhin.';

  @override
  String get stqThisNetworkHasSignedIn =>
      'Dieses Netzwerk hat sich schon einmal angemeldet.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Erlauben oder lehnen Sie ab, was Steam für $account erwartet.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Scannen Sie den QR-Code, den Steam auf dem anderen Gerät zeigt. Das meldet $account dort an. Prüfen Sie den Ort, bevor Sie es erlauben.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Melden Sie sich einmal an, damit Sigilbox eine QR-Anmeldung für $account genehmigen kann. Das Passwort wird an Steam gesendet und nicht gespeichert.';
  }

  @override
  String get synScanTheQrCode => 'Scannen Sie den QR-Code';

  @override
  String get synPair => 'Koppeln';

  @override
  String get synSyncNow => 'Jetzt synchronisieren';

  @override
  String get synNameForExampleHome => 'Name, zum Beispiel Zuhause';

  @override
  String get synPairedTheFirstSyncIs =>
      'Gekoppelt. Die erste Synchronisation läuft.';

  @override
  String get synApply => 'Anwenden';

  @override
  String get synNoPairedDevicesYet => 'Noch keine gekoppelten Geräte';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Schaltet die Synchronisation aus und entfernt alle Kopplungen';

  @override
  String get synNumbersMatch => 'Die Zahlen stimmen überein';

  @override
  String get synShownToDevicesYouPair =>
      'Wird Geräten gezeigt, die Sie koppeln';

  @override
  String get synItWillNeedToPair =>
      'Es muss sich erneut koppeln, bevor es synchronisieren kann.';

  @override
  String get synForgetDevice => 'Gerät vergessen?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'Die Synchronisation kopiert Ihren ganzen Tresor, einschließlich der Steam-Anmelde-Tokens, auf Geräte, die Sie koppeln. Sie ist Ende-zu-Ende-verschlüsselt in Ihrem lokalen Netzwerk. Es gibt keine Server und keine Cloud. Sie läuft nur, während die App offen und der Tresor entsperrt ist.';

  @override
  String get synAutoSync => 'Auto-Sync';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Ihr ganzer Tresor, einschließlich der Steam-Anmelde-Tokens, geht an Geräte, die Sie koppeln. Ende-zu-Ende-verschlüsselt in Ihrem lokalen Netzwerk. Keine Server, keine Cloud.';

  @override
  String get synSyncIsNotAvailableIn =>
      'Synchronisation ist im Browser nicht verfügbar. Verwenden Sie die Android-, Linux- oder Desktop-App.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Stimmt diese Zahl auf beiden Geräten überein?';

  @override
  String get synSync => 'Synchronisation';

  @override
  String get synWhileAPairedDeviceIs =>
      'Solange ein gekoppeltes Gerät erreichbar ist';

  @override
  String get synRemove => 'Entfernen';

  @override
  String get synShowCodeOnThisDevice => 'Code auf diesem Gerät zeigen';

  @override
  String get synTurnOnSync => 'Synchronisation aktivieren?';

  @override
  String get synIgnore => 'Ignorieren';

  @override
  String get synConnectByAddress => 'Über Adresse verbinden';

  @override
  String get synTurnOffSync => 'Synchronisation ausschalten';

  @override
  String get synShowACodeOrEnter =>
      'Zeigen Sie einen Code oder geben Sie einen ein';

  @override
  String get synTrustThisNetwork => 'Diesem Netzwerk vertrauen';

  @override
  String get synForgetAllDevices => 'Alle Geräte vergessen';

  @override
  String get synApplyDeletions => 'Löschungen anwenden?';

  @override
  String get synNameOrLeaveEmptyTo => 'Name, oder leer lassen zum Überspringen';

  @override
  String get synEnterACode => 'Geben Sie einen Code ein';

  @override
  String get synForget => 'Vergessen';

  @override
  String get synTurnOn => 'Aktivieren';

  @override
  String get synPairADevice => 'Gerät koppeln';

  @override
  String get synPairedDevicesAreKept => 'Gekoppelte Geräte bleiben erhalten';

  @override
  String get brsForget => 'Vergessen';

  @override
  String get brsDoesThisNumberMatchIn =>
      'Stimmt diese Zahl in der Erweiterung überein?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Gekoppelt. Der Browser kann jetzt Codes anfragen.';

  @override
  String get brsSixWordsOrAQr =>
      'Sechs Wörter oder ein QR-Code, einmalig gültig';

  @override
  String get brsRelayAddress => 'Relay-Adresse';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Browser auf diesem Gerät erreichen die App unter 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Nur der aktuelle Code wird gesendet, innerhalb des verschlüsselten Kanals. Das Geheimnis verlässt nie den Tresor.';

  @override
  String get brsPort => 'Port';

  @override
  String get brsThisHostNameIsShown =>
      'Dieser Hostname wird als Punycode gezeigt, weil er Zeichen enthält, die andere Buchstaben imitieren können. Prüfen Sie ihn sorgfältig.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'Die Browser-Bridge braucht einen lokalen Server, den die Web-Version nicht ausführen kann. Verwenden Sie die Desktop- oder Mobil-App.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Noch nichts. Anfragen erscheinen hier, solange die App läuft.';

  @override
  String get brsBrowserBridge => 'Browser-Bridge';

  @override
  String get brsLocal => 'Lokal';

  @override
  String get brsNoBrowsersPairedYet => 'Noch keine Browser gekoppelt';

  @override
  String get brsDecline => 'Ablehnen';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry =>
      'Die Kopplung wurde nicht abgeschlossen. Versuchen Sie es erneut.';

  @override
  String get brsBrowserExtension => 'Browser-Erweiterung';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Browser in Ihren vertrauenswürdigen Sync-Netzwerken können die App erreichen. Nie über Mobilfunk oder VPN';

  @override
  String get brsPairABrowser => 'Browser koppeln';

  @override
  String get brsTrustedNetworks => 'Vertrauenswürdige Netzwerke';

  @override
  String get synTurnOnSyncAction => 'Synchronisation aktivieren';

  @override
  String get steamAccountInvalid => 'Der Kontoname ist ungültig';

  @override
  String get steamPasswordInvalid => 'Das Passwort ist ungültig';

  @override
  String get steamGuardCodeInvalid => 'Der Steam-Guard-Code ist ungültig';

  @override
  String get steamDeviceIdInvalid => 'Die Geräte-ID ist ungültig';

  @override
  String get steamSmsCodeInvalid => 'Der SMS-Code ist ungültig';

  @override
  String get steamSmsRejected => 'Dieser SMS-Code wurde nicht akzeptiert';

  @override
  String get steamActivateFailed =>
      'Steam hat den Authenticator nicht aktiviert';

  @override
  String get steamTimeMissing => 'Steam hat die Zeit nicht zurückgegeben';

  @override
  String get steamQrNotSignin => 'Dieser QR-Code ist keine Steam-Anmeldung.';

  @override
  String get steamSigninRejected =>
      'Steam hat diese Anmeldung nicht akzeptiert.';

  @override
  String get steamConfirmationInvalid => 'Die Bestätigung ist ungültig';

  @override
  String get steamSigninNotStarted => 'Die Anmeldung hat nicht begonnen';

  @override
  String get steamSharedSecretMissing => 'Das geteilte Geheimnis fehlt';

  @override
  String get steamIdInvalid => 'Die Steam ID ist ungültig';

  @override
  String get steamIdentitySecretMissing => 'Das Identitätsgeheimnis fehlt';

  @override
  String get steamTimeInvalid => 'Die Zeit ist ungültig';

  @override
  String get steamSessionMissing => 'Die Steam-Sitzung fehlt';

  @override
  String get steamKeyRejected => 'Steam hat den Anmeldeschlüssel abgelehnt';

  @override
  String get steamPasswordTooLong => 'Das Passwort ist zu lang';

  @override
  String get steamEncryptionFailed =>
      'Die Passwortverschlüsselung ist fehlgeschlagen';

  @override
  String get steamRefreshFailed => 'Steam hat die Sitzung nicht erneuert';

  @override
  String get steamQrRejected => 'Steam hat diesen Anmelde-QR abgelehnt.';

  @override
  String get steamResponseRejected => 'Die Steam-Antwort wurde abgelehnt';

  @override
  String get steamAuthResponseRejected =>
      'Die Antwort des Steam-Authenticators wurde abgelehnt';

  @override
  String get steamSigninAgain =>
      'Melden Sie sich erneut an, um Bestätigungen zu laden.';

  @override
  String get steamSigninUnfinished =>
      'Steam hat die Anmeldung nicht abgeschlossen';

  @override
  String get steamUnreachable => 'Steam war nicht erreichbar';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam hat die Anfrage abgelehnt ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'Steam hat bereits einen Authenticator auf diesem Konto. Entfernen Sie ihn oder schließen Sie seinen SMS-Code ab und versuchen Sie es erneut.';

  @override
  String get steamAskedAgain =>
      'Steam hat nach einem weiteren Authenticator-Code gefragt. Versuchen Sie den SMS-Code erneut.';

  @override
  String get steamDidNotAdd =>
      'Steam hat den Authenticator nicht hinzugefügt. Entfernen Sie den alten oder schließen Sie seinen SMS-Code ab und versuchen Sie es erneut.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam hat die Anmeldung nicht abgeschlossen. Genehmigen Sie sie in der Steam-App oder versuchen Sie es erneut.';

  @override
  String get steamNoConfirmations =>
      'Steam hat keine Bestätigungen zurückgegeben. Melden Sie sich erneut an.';

  @override
  String get steamRateLimitSetup =>
      'Steam begrenzt die Authenticator-Einrichtung. Warten Sie und versuchen Sie es erneut.';

  @override
  String get steamRateLimitApproval =>
      'Steam begrenzt die Anmelde-Genehmigung. Warten Sie und versuchen Sie es erneut.';

  @override
  String get steamQrExpired =>
      'Dieser Anmelde-QR ist abgelaufen. Aktualisieren Sie ihn auf dem anderen Gerät und scannen Sie erneut.';

  @override
  String get steamSessionExpiredSms =>
      'Die Steam-Sitzung ist abgelaufen. Melden Sie sich erneut an und schließen Sie dann den SMS-Code ab.';

  @override
  String get steamSessionExpiredQr =>
      'Die Steam-Sitzung ist abgelaufen. Melden Sie sich erneut an und scannen Sie dann den QR-Code.';

  @override
  String get steamRequestUnfinished =>
      'Steam konnte diese Anfrage nicht abschließen';

  @override
  String get steamAuthRejected =>
      'Steam hat die Authenticator-Anfrage abgelehnt';

  @override
  String get steamCodeMismatch =>
      'Der Authenticator-Code stimmte nicht überein. Versuchen Sie es erneut.';

  @override
  String get steamAllowFailed => 'Steam hat die Bestätigung nicht erlaubt';

  @override
  String get steamDenyFailed => 'Steam hat die Bestätigung nicht abgelehnt';

  @override
  String get steamSigninRejectedGeneric => 'Steam hat die Anmeldung abgelehnt';

  @override
  String get steamAddressRejected => 'Die Steam-Adresse wurde abgelehnt';

  @override
  String get steamRedirectRejected =>
      'Steam hat von der Anfrage weg umgeleitet';

  @override
  String get steamNativeOnly =>
      'Steam-Registrierung, Bestätigungen und QR-Anmeldung laufen in den Telefon- und Desktop-Apps';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Die Steam-Antwort war zu groß';

  @override
  String get steamUnreachableGeneric => 'Steam war nicht erreichbar';

  @override
  String get steamAccountGone => 'Dieses Steam-Konto ist nicht mehr im Tresor';

  @override
  String get syncErrNotEnabled => 'Die Synchronisation ist ausgeschaltet';

  @override
  String get syncErrLocked => 'Entsperren Sie den Tresor zum Synchronisieren';

  @override
  String get syncErrNoNetwork => 'Kein Netzwerk verfügbar';

  @override
  String get syncErrNetworkNotAllowed =>
      'Diesem Netzwerk wird für Synchronisation nicht vertraut';

  @override
  String get syncErrPeerNotFound => 'Das andere Gerät wurde nicht gefunden';

  @override
  String get syncErrPeerUnreachable => 'Das andere Gerät war nicht erreichbar';

  @override
  String get syncErrAuthFailed =>
      'Das andere Gerät konnte nicht verifiziert werden';

  @override
  String get syncErrVersionMismatch =>
      'Das andere Gerät verwendet eine inkompatible Version';

  @override
  String get syncErrTimeout => 'Die Synchronisation lief ab';

  @override
  String get syncErrTooLarge => 'Die Synchronisationsdaten waren zu groß';

  @override
  String get syncErrMergeNeedsConfirm =>
      'Die Synchronisation will viele Konten löschen';

  @override
  String get syncErrPairingExpired => 'Der Kopplungscode ist abgelaufen';

  @override
  String get syncErrPairingFailed => 'Der Kopplungscode stimmte nicht überein';

  @override
  String get syncErrCancelled => 'Die Synchronisation wurde abgebrochen';

  @override
  String get syncErrInternal => 'Die Synchronisation ist fehlgeschlagen';

  @override
  String get syncHintNetworkNotAllowed =>
      'Vertrauen Sie unten diesem Netzwerk oder verbinden Sie sich mit einem vertrauenswürdigen';

  @override
  String get syncHintNoNetwork =>
      'Verbinden Sie sich mit einem WLAN- oder Ethernet-Netzwerk';

  @override
  String get syncPaused => 'Pausiert';

  @override
  String get syncFailed => 'Synchronisation fehlgeschlagen';

  @override
  String syncLastSync(String time) {
    return 'Letzte Synchronisation: $time';
  }

  @override
  String get syncNoSyncYet => 'Noch nicht synchronisiert';

  @override
  String get comfortAsk => 'Jedes Mal fragen';

  @override
  String get comfortActive => 'Nur während Sigilbox offen und aktiv ist';

  @override
  String get comfortUnlocked => 'Wann immer der Tresor entsperrt ist';

  @override
  String get comfortAskSub =>
      'Jede Code-Anfrage zeigt hier eine Genehmigungsaufforderung';

  @override
  String get comfortActiveSub =>
      'Verknüpfte Seiten werden automatisch beantwortet, solange die App im Vordergrund ist';

  @override
  String get comfortUnlockedSub =>
      'Verknüpfte Seiten werden sogar im Hintergrund beantwortet. Verwenden Sie dies nur für einen Browser, dem Sie voll vertrauen';

  @override
  String get brAuditCodeServed => 'Code ausgeliefert';

  @override
  String get brAuditLinkDenied => 'Verknüpfung abgelehnt';

  @override
  String get brAuditLinked => 'verknüpft';

  @override
  String get brAuditDeniedLocked => 'abgelehnt, Tresor gesperrt';

  @override
  String get brAuditDeniedDeclined => 'abgelehnt, verweigert';

  @override
  String get brAuditDeniedInactive => 'abgelehnt, inaktiv';

  @override
  String get brAuditDeniedUnlinked => 'abgelehnt, Seite nicht verknüpft';

  @override
  String get brAuditDeniedRate => 'abgelehnt, Ratenlimit';

  @override
  String get brAuditDeniedUnsupported => 'abgelehnt, nicht unterstützt';

  @override
  String wordNumber(int n) {
    return 'Wort $n';
  }

  @override
  String pairingWith(String name) {
    return 'mit $name';
  }

  @override
  String promptAccount(String label) {
    return 'Konto: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser möchte dieses Konto verknüpfen mit:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser fragt den aktuellen Code an für:';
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
    return 'Port $port ist auf diesem Gerät nicht verfügbar';
  }

  @override
  String get brLanBindFailed =>
      'Der LAN-Listener konnte in diesem Netzwerk nicht binden';

  @override
  String get disguiseSearchEvents => 'Termine suchen';

  @override
  String get stfAccountNameLabel => 'Kontoname';

  @override
  String get synDeviceName => 'Gerätename';

  @override
  String get synTrustNetworkAutoSync =>
      'Diesem Netzwerk für Auto-Sync vertrauen?';

  @override
  String get brTurnOnBridge => 'Browser-Bridge aktivieren?';

  @override
  String get brRelayAddress => 'Relay-Adresse';

  @override
  String get brPairedBrowsers => 'Gekoppelte Browser';

  @override
  String get brRecentRequests => 'Letzte Anfragen';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Letzte Synchronisation: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hinzugefügt',
      one: '# hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# aktualisiert',
      one: '# aktualisiert',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# entfernt',
      one: '# entfernt',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Keine Änderungen';

  @override
  String get synJustNow => 'Gerade eben';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor # Min.',
      one: 'vor # Min.',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor # Std.',
      one: 'vor # Std.',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor # T.',
      one: 'vor # T.',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Das andere Gerät hat # Konten gelöscht. Dieselben Löschungen hier übernehmen oder ignorieren.',
      one: 'Das andere Gerät hat # Konto gelöscht. Dieselben Löschungen hier übernehmen oder ignorieren.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Gekoppelte Geräte';

  @override
  String get synAllowedNetworks => 'Erlaubte Netzwerke';

  @override
  String get synNetworkAlreadyTrusted =>
      'Dieses Netzwerk ist bereits vertrauenswürdig';

  @override
  String get synAutoSyncOnlyTrusted =>
      'Automatische Synchronisation läuft nur in vertrauenswürdigen Netzwerken';

  @override
  String get synOnlyWifiEthernet =>
      'Nur über WLAN oder Ethernet verfügbar, nie über Mobilfunk oder VPN';

  @override
  String get synNetworkFallback => 'Netzwerk';

  @override
  String get synCurrentNetwork => 'Aktuelles Netzwerk';

  @override
  String get synTrusted => 'Vertrauenswürdig';

  @override
  String get synTurnOffHeader => 'Ausschalten';

  @override
  String get synReady => 'Bereit';

  @override
  String get synLookingForOther => 'Das andere Gerät wird gesucht';

  @override
  String get synSyncingState => 'Synchronisiert';

  @override
  String get synOnTrustedNetwork => 'In einem vertrauenswürdigen Netzwerk';

  @override
  String get synPairingWorksNoTrust =>
      'Kopplung funktioniert in diesem Netzwerk. Automatische Synchronisation braucht Vertrauen.';

  @override
  String get synBothDevicesOpen =>
      'Beide Geräte müssen geöffnet, entsperrt und im selben Netzwerk sein';

  @override
  String get synRemoveTrustedNetworkQ =>
      'Vertrauenswürdiges Netzwerk entfernen?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'Die automatische Synchronisation läuft in diesem Netzwerk nicht mehr.';

  @override
  String get synForgetAllDevicesQ => 'Alle Geräte vergessen?';

  @override
  String get synTurnOffSyncQ => 'Synchronisation ausschalten?';

  @override
  String get synEveryPairingRemoved =>
      'Jede Kopplung wird entfernt. Geräte müssen erneut gekoppelt werden.';

  @override
  String get synSyncStopsPairingsKept =>
      'Die Synchronisation stoppt. Kopplungen bleiben für das nächste Mal erhalten.';

  @override
  String get synForgetAll => 'Alle vergessen';

  @override
  String get synTurnOffAction => 'Ausschalten';

  @override
  String get synWordsDoNotMatch =>
      'Diese Wörter passen zu keinem Kopplungscode';

  @override
  String get synEnterAllSixWords =>
      'Alle sechs Wörter eingeben, durch Leerzeichen getrennt';

  @override
  String get synShowPairingCode => 'Kopplungscode anzeigen';

  @override
  String get synEnterPairingCode => 'Kopplungscode eingeben';

  @override
  String get synOrTypeSixWords =>
      'Oder die sechs Wörter eingeben, durch Leerzeichen getrennt';

  @override
  String get synHostPortExample => 'Host:Port, zum Beispiel 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Läuft in $seconds s ab. Der Code funktioniert nur einmal.';
  }

  @override
  String get brTurnOnBody =>
      'Eine gekoppelte Browsererweiterung kann diese App dann nach Codes für Konten fragen, die du mit einer Website verknüpfst. Nur ein Code für eine verknüpfte Seite verlässt die App, an einen Browser, den du gekoppelt hast, in einem verschlüsselten Kanal. Nichts anderes wird geteilt.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'Wann darf $name Codes erhalten?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return '$name vergessen?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'Der Browser wird sofort entkoppelt und muss erneut gekoppelt werden, um Codes anzufragen.';

  @override
  String get brBridgeIntroBody =>
      'Die Sigilbox-Browsererweiterung kann diese App nach dem aktuellen Code eines Kontos fragen, das du mit einer Website verknüpft hast. Nur ein Code für eine verknüpfte Seite verlässt die App, nur an einen Browser, den du gekoppelt hast, in einem verschlüsselten Kanal. Geheimnisse, Konten und Websites werden nie gesendet.';

  @override
  String get brRelaySetAddressFirst =>
      'Über einen Relay-Server, den du selbst betreibst. Lege zuerst die Adresse fest';

  @override
  String brThroughRelayUrl(String url) {
    return 'Über $url';
  }

  @override
  String get brNotSet => 'Nicht gesetzt';

  @override
  String brEnterInExtension(int seconds) {
    return 'In der Erweiterung eingeben. Läuft in $seconds s ab. Der Code funktioniert nur einmal.';
  }

  @override
  String get brLinkWebsiteQ => 'Website verknüpfen?';

  @override
  String get brSendCodeQ => 'Code senden?';

  @override
  String get brLinkAction => 'Verknüpfen';

  @override
  String get brSendOnce => 'Einmal senden';

  @override
  String get brPortHint => '1024 bis 65535, Standard 47892';

  @override
  String get setNewPin => 'Neue PIN';

  @override
  String get setRemovePassphraseBody =>
      'Der Tresor braucht auf diesem Gerät keine Passphrase mehr. Wer den App-Speicher öffnen kann, könnte den Tresor öffnen.';

  @override
  String get setRemoveHardwareBody =>
      'Der Hardware-Schlüssel schützt diesen Tresor nicht mehr. Nur die Passphrase wird benötigt.';

  @override
  String get setRemoveDuressBody =>
      'Die Notfall-PIN funktioniert dann nicht mehr. Der Tresor wird nicht gelöscht.';

  @override
  String get setupPinWeakBody =>
      'Wer die Tresordatei kopiert, kann eine PIN schnell erraten. Ein Passwort oder ein Hardware-Schlüssel ist deutlich stärker.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Konten bereit zum Import',
      one: '# Konto bereit zum Import',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Bei Steam anmelden';

  @override
  String get stfSteamGuardCodeLabel => 'Steam-Guard-Code';

  @override
  String get stfWaitingForSteam => 'Warten auf Steam';

  @override
  String get stfConfirmBySms => 'Per SMS bestätigen';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard ist aktiv';

  @override
  String get stfWebCannotCall =>
      'Der Browser kann Steam nicht aufrufen. Nutze die Handy- oder Desktop-App, um Steam Guard einzurichten und Bestätigungen zu erlauben. Codes, die bereits im Tresor sind, funktionieren hier weiter.';

  @override
  String get stfMoveSteamGuardBody =>
      'Dies überträgt Steam Guard auf dieses Gerät. Steam kann einen E-Mail-Code, einen Code des aktuellen Authenticators oder eine Bestätigung in der Steam-App verlangen. Das Passwort wird an Steam gesendet und nicht gespeichert.';

  @override
  String get stfSignInLoadBody =>
      'Melde dich an, um die Bestätigungen für dieses Konto zu laden. Das Passwort wird an Steam gesendet und nicht gespeichert.';

  @override
  String get stfHidePassword => 'Passwort verbergen';

  @override
  String get stfShowPassword => 'Passwort anzeigen';

  @override
  String get stfEnterEmailCode =>
      'Gib den Code ein, den Steam dir per E-Mail geschickt hat.';

  @override
  String get stfEnterAuthCode =>
      'Gib den Code des gerade aktiven Authenticators ein.';

  @override
  String get stfWriteRevocation =>
      'Notiere den Widerrufscode, bevor du den SMS-Code eingibst. Steam braucht ihn, wenn du dieses Gerät verlierst. Der Authenticator ist bereits im Tresor gespeichert.';

  @override
  String get stfSmsCode => 'SMS-Code';

  @override
  String get stfSteamNoCode => 'Steam hat keinen Code zurückgegeben';

  @override
  String get stfSetupGone => 'Die Steam-Einrichtung ist nicht mehr im Tresor';

  @override
  String get stcCannotConfirmYet =>
      'Dieses Konto kann Codes erzeugen, aber noch keine Handelsbestätigungen. Richte Steam Guard ein oder importiere eine maFile mit identity secret und device id.';

  @override
  String get stcConfirmationsForGuard =>
      'Bestätigungen sind für Steam-Guard-Konten.';

  @override
  String get stcSignInOnceConfirmations =>
      'Melde dich einmal an, damit Sigilbox Steam fragen kann, was aussteht. Die Sitzung bleibt im Tresor.';

  @override
  String get stqSignInOnceApprove =>
      'Melde dich einmal an, damit Sigilbox diese Anmeldung bestätigen kann.';

  @override
  String get stqSharedSecretMissing => 'Das shared secret fehlt';

  @override
  String get stqSignInLink => 'Anmeldelink';

  @override
  String get stqCanFinish =>
      'Steam kann die Anmeldung auf diesem Gerät abschließen.';

  @override
  String get stqDenied => 'Diese Anmeldung wurde abgelehnt.';

  @override
  String get stqLocationMismatch =>
      'Der Anmeldeort passt nicht zu diesem Gerät.';

  @override
  String get stqManyAttempts =>
      'Steam hat viele Anmeldeversuche zu dieser Anfrage gesehen.';

  @override
  String get stqNetworkNew => 'Dieses Netzwerk hat sich noch nie angemeldet.';

  @override
  String get stqSteamSignIn => 'Steam-Anmeldung';

  @override
  String get stqSteamClient => 'Steam-Client';

  @override
  String get stqMobileApp => 'Mobile App';

  @override
  String get stqUnknownDevice => 'Unbekanntes Gerät';

  @override
  String get bioUnlockSigilbox => 'Sigilbox entsperren';
}
