// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'Conferma';

  @override
  String get back => 'Indietro';

  @override
  String get next => 'Avanti';

  @override
  String get password => 'Password';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get copy => 'Copia';

  @override
  String get copied => 'Copiato';

  @override
  String get close => 'Chiudi';

  @override
  String get done => 'Fatto';

  @override
  String get unlock => 'Sblocca';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Inserisci la tua passphrase';

  @override
  String get useBiometrics => 'Usa la biometria';

  @override
  String get useBiometricsUnlock => 'Usa la biometria per sbloccare';

  @override
  String get biometricsLockedOut =>
      'La biometria è bloccata. Usa la tua passphrase o riprova più tardi';

  @override
  String get biometricsFailed => 'La biometria non ha sbloccato la cassaforte';

  @override
  String get hardwareKeyRequired => 'Chiave hardware richiesta';

  @override
  String get hardwareKeyNotRead => 'Chiave hardware non letta';

  @override
  String get hardwareKeyTouch => 'Tocca la chiave hardware';

  @override
  String get enterPasswordThenKey =>
      'Inserisci la password, poi tocca la chiave hardware';

  @override
  String get enterPinThenKey =>
      'Inserisci il PIN, poi tocca la chiave hardware';

  @override
  String get deviceCannotReadKey =>
      'Questo dispositivo non può leggere la chiave hardware';

  @override
  String get hardwareKeyTransportHint =>
      'USB su Linux e Android. NFC su Android e iOS.';

  @override
  String get passphraseMismatch => 'La passphrase non corrisponde';

  @override
  String get pinPadHint => 'Inserisci il tuo PIN';

  @override
  String get setupWelcomeTitle => 'La cassaforte è sigillata';

  @override
  String get setupChooseLock => 'Scegli un blocco';

  @override
  String get setupSetLock => 'Imposta un blocco';

  @override
  String get setupChoosePin => 'Scegli un PIN';

  @override
  String get setupEnterPinAgain => 'Inserisci di nuovo il PIN';

  @override
  String get setupConfirmPassword => 'Conferma password';

  @override
  String get setupCreateVault => 'Crea cassaforte';

  @override
  String get setupPinsMismatch => 'I PIN non corrispondono';

  @override
  String get setupPasswordsMismatch => 'Le password non corrispondono';

  @override
  String get setupPinLength => 'Il PIN deve avere da 6 a 12 cifre';

  @override
  String get setupAddAccount => 'Aggiungi un account a modo tuo';

  @override
  String get setupCodesStayHere => 'I codici restano qui';

  @override
  String get setupImportBackup => 'Importa un backup o un export';

  @override
  String get setupSkipForNow => 'Salta per ora';

  @override
  String get setupStartAgain => 'Ricomincia';

  @override
  String get importAccountsTitle => 'Importa account';

  @override
  String get importAccountsBody =>
      'Aggiungili alla cassaforte o sostituisci tutti gli account già salvati.';

  @override
  String get importFinished => 'Importazione completata.';

  @override
  String get importFileUnreadable => 'Impossibile leggere quel file';

  @override
  String get backupPassword => 'Password del backup';

  @override
  String get chooseFile => 'Scegli file';

  @override
  String get continueButton => 'Continua';

  @override
  String get replace => 'Sostituisci';

  @override
  String get supportedFormats => 'Formati supportati';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# account importati.',
      one: '# account importato.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# voci saltate.',
      one: '# voce saltata.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'Scansiona QR';

  @override
  String get cameraUnavailable =>
      'Fotocamera non disponibile. Incolla invece il link.';

  @override
  String get shareQrTitle => 'Condividi come QR';

  @override
  String get shareQrWarning =>
      'Chiunque lo scansioni può generare i tuoi codici. Mostralo solo a un dispositivo tuo.';

  @override
  String get accountGone => 'Quell\'account non c\'è più';

  @override
  String get vaultOpenError => 'Impossibile aprire la cassaforte';

  @override
  String get startFreshTitle => 'Ripartire da zero?';

  @override
  String get startFresh => 'Riparti da zero';

  @override
  String get startFreshDelete => 'Cancella e riparti da zero';

  @override
  String get startFreshFromBackup => 'Riparti da un backup';

  @override
  String get addAccountTitle => 'Aggiungi account';

  @override
  String get addScanQr => 'Scansiona QR';

  @override
  String get addScanQrHint =>
      'Punta la fotocamera su un codice di configurazione';

  @override
  String get addManual => 'Inserisci manualmente';

  @override
  String get addManualHint => 'Scrivi tu stesso il segreto e i dettagli';

  @override
  String get addImportFile => 'Importa un file';

  @override
  String get addImportFileHint => 'Porta account da un\'altra app';

  @override
  String get addImportImage => 'Importa un\'immagine QR';

  @override
  String get addImportImageHint =>
      'Leggi codici di configurazione da uno screenshot o una foto';

  @override
  String get addPasteLink => 'Incolla un link';

  @override
  String get addPasteLinkHint => 'Usa un link otpauth dagli appunti';

  @override
  String get addSteam => 'Configura Steam Guard';

  @override
  String get addSteamHint => 'Sposta qui un autenticatore Steam';

  @override
  String get vaultBrokenBody =>
      'Il file della cassaforte danneggiato viene eliminato per sempre. Ciò che era solo lì dentro non può essere recuperato.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Si chiude tra # secondi',
      one: 'Si chiude tra # secondo',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'link otpauth';

  @override
  String get biometricInvalidated =>
      'La biometria è cambiata su questo dispositivo. Sblocca con la tua passphrase, poi riattiva lo sblocco biometrico';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Riprova tra # secondi',
      one: 'Riprova tra # secondo',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Collega la chiave a un dispositivo Linux o Android, o avvicinala a un telefono Android o iOS.';

  @override
  String get importPickFileBody =>
      'Scegli un file esportato da un\'altra app. I file cifrati chiedono la loro password di backup. Copie e backup della cassaforte Sigilbox si aprono con la passphrase in vigore quando sono stati scritti.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Inserisci la password del backup di $app';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# account',
      one: '# account',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Aggiungi';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importazione completata. # voci saltate.',
      one: 'Importazione completata. # voce saltata.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Lingua';

  @override
  String get systemDefault => 'Lingua di sistema';

  @override
  String get setupPinExplain =>
      'Un PIN ha da 6 a 12 cifre. Una password ha almeno 8 caratteri. Puoi saltarlo su un telefono o desktop. Una cassaforte da browser richiede sempre una passphrase.';

  @override
  String get setupRestoreExplain =>
      'Importa un backup o un file seed, poi scegli un nuovo blocco. Questo dispositivo non ha più una cassaforte leggibile.';

  @override
  String get setupAddExplain =>
      'Scansiona un codice QR, incolla un link otpauth, scrivi un segreto, importa un backup o registra Steam Guard nell\'app per telefono o desktop.';

  @override
  String get setupVaultExplain =>
      'I segreti stanno in una cassaforte AES-256-GCM. Un PIN o una password avvolge la chiave con Argon2id, e si può richiedere anche una YubiKey. Android blocca gli screenshot e i codici copiati possono cancellarsi da soli.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox genera codici TOTP, HOTP e Steam Guard su questo dispositivo. I codici restano qui. Registrazione Steam, conferme e accesso con QR contattano Steam solo quando li avvii tu.';

  @override
  String get vaultEmptyTitle => 'Nessun account ancora';

  @override
  String get vaultEmptyBody => 'Aggiungi un account TOTP, HOTP o Steam Guard.';

  @override
  String get vaultNoMatch => 'Nessuna corrispondenza';

  @override
  String get vaultNoMatchHint => 'Prova una ricerca o un gruppo diverso.';

  @override
  String get vaultAllAccounts => 'Tutti gli account';

  @override
  String get vaultFavorites => 'Preferiti';

  @override
  String get vaultGroups => 'Gruppi';

  @override
  String get search => 'Cerca';

  @override
  String get searchShortcut => 'Cerca (Ctrl+F)';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get settings => 'Impostazioni';

  @override
  String get sync => 'Sincronizza';

  @override
  String get import => 'Importa';

  @override
  String get lock => 'Blocca';

  @override
  String get lockShortcut => 'Blocca (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Aggiungi account (Ctrl+N)';

  @override
  String get lockNeedsPin =>
      'Il blocco è disponibile dopo aver impostato un PIN';

  @override
  String get moreActions => 'Altre azioni';

  @override
  String get edit => 'Modifica';

  @override
  String get shareAccount => 'Condividi questo account';

  @override
  String get showQrCode => 'Mostra codice QR';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountBody => 'Questo rimuove il segreto dalla cassaforte.';

  @override
  String get shareQrBody =>
      'Il codice QR contiene il segreto dell\'account. Chiunque lo scansioni può generare i tuoi codici.';

  @override
  String get pinToTop => 'Fissa in alto';

  @override
  String get unpin => 'Rimuovi fissaggio';

  @override
  String get nextCode => 'Codice successivo';

  @override
  String get confirmations => 'Conferme';

  @override
  String get approveSignIn => 'Approva un accesso';

  @override
  String get finishSteamSetup => 'Completa configurazione Steam';

  @override
  String get signInWithQr => 'Accedi con QR';

  @override
  String get linkedWebsites => 'Siti collegati';

  @override
  String get confirmPassphrase => 'Conferma passphrase';

  @override
  String get passphrase => 'Passphrase';

  @override
  String get retry => 'Riprova';

  @override
  String backupFailing(String error) {
    return 'I backup automatici stanno fallendo. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Un browser associato può chiedere il codice di questo account su:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'il codice scade tra # secondi',
      one: 'il codice scade tra # secondo',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Attivo';

  @override
  String get off => 'Disattivo';

  @override
  String get chooseIcon => 'Scegli un\'icona';

  @override
  String get searchIcons => 'Cerca icone';

  @override
  String get iconAuto => 'Auto';

  @override
  String get iconLetter => 'Lettera';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# secondi',
      one: '# secondo',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# minuti',
      one: '# minuto',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'Subito';

  @override
  String get autoLockNever => 'Mai';

  @override
  String get sortIssuer => 'Emittente';

  @override
  String get sortAccountName => 'Nome account';

  @override
  String get sortManual => 'Manuale';

  @override
  String get launcherCalculator => 'Calcolatrice';

  @override
  String get launcherCalendar => 'Calendario';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get secDisplay => 'Schermo';

  @override
  String get secSecurity => 'Sicurezza';

  @override
  String get secBackup => 'Backup e importazione';

  @override
  String get secSync => 'Sincronizzazione';

  @override
  String get secBrowser => 'Estensione browser';

  @override
  String get secAbout => 'Informazioni';

  @override
  String get appearanceTile => 'Aspetto';

  @override
  String get appearanceSubtitle => 'Tema, accento, font e dimensioni';

  @override
  String get sortTile => 'Ordinamento';

  @override
  String get hideCodesTile => 'Nascondi i codici fino al tocco';

  @override
  String get keepAwakeTile => 'Mantieni lo schermo acceso';

  @override
  String get vaultPassphrase => 'Passphrase della cassaforte';

  @override
  String get passphraseType => 'Tipo di passphrase';

  @override
  String get changePassphrase => 'Cambia passphrase';

  @override
  String get removePassphrase => 'Rimuovi passphrase';

  @override
  String get passphraseUpdated => 'Passphrase aggiornata';

  @override
  String get passphraseRemoved => 'Passphrase rimossa';

  @override
  String get currentPassphrase => 'Passphrase attuale';

  @override
  String get newPassword => 'Nuova password';

  @override
  String get atLeast8 => 'Almeno 8 caratteri';

  @override
  String get pinDigits => 'Da 4 a 12 cifre';

  @override
  String get pinWeakWarning =>
      'Un PIN può essere indovinato in fretta da chiunque copi il file della cassaforte. Una password o una chiave hardware è molto più forte.';

  @override
  String get passwordsMismatch => 'Le password non corrispondono';

  @override
  String get entriesMismatch => 'Le voci non corrispondono';

  @override
  String get confirmMismatch => 'La conferma non corrisponde';

  @override
  String get repeat => 'Ripeti';

  @override
  String get current => 'Attuale';

  @override
  String get autoLockTile => 'Blocco automatico';

  @override
  String get biometricUnlock => 'Sblocco biometrico';

  @override
  String get biometricSubtitle =>
      'Sblocca con impronta o volto. La chiave resta nell\'Android Keystore';

  @override
  String get biometricStoreKey =>
      'Conserva una chiave della cassaforte in archiviazione sicura';

  @override
  String get biometricHardwareConflict =>
      'Disattiva la chiave hardware prima di usare la biometria';

  @override
  String get noBiometrics => 'Nessuna biometria su questo dispositivo';

  @override
  String get hardwareKeyEnroll => 'Registra una chiave hardware';

  @override
  String get hardwareKeyEnrolled => 'Chiave hardware registrata';

  @override
  String get hardwareKeyRemoved => 'Chiave hardware rimossa';

  @override
  String get hardwareKeyRemove => 'Rimuovi chiave hardware';

  @override
  String get hardwareKeyReplace => 'Sostituisci chiave hardware';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 sullo slot 2, via USB o NFC, oltre al PIN o alla password';

  @override
  String get hardwareKeyTransport =>
      'USB su Linux e Android. NFC su Android e iOS';

  @override
  String get blockScreenshots => 'Blocca screenshot';

  @override
  String get blockScreenshotsAndroid =>
      'Android blocca screenshot e registrazione dello schermo';

  @override
  String get blockScreenshotsOther =>
      'Solo Android. Le altre piattaforme coprono i codici nel selettore di app';

  @override
  String get clipboardTile => 'Svuota appunti';

  @override
  String get clipboardSection => 'Appunti';

  @override
  String get duressPin => 'PIN di coercizione';

  @override
  String get duressPinSet => 'Imposta PIN di coercizione';

  @override
  String get duressPinChange => 'Cambia PIN di coercizione';

  @override
  String get duressPinRemove => 'Rimuovi PIN di coercizione';

  @override
  String get duressPinSaved => 'PIN di coercizione salvato';

  @override
  String get duressPinWipes => 'Il PIN di coercizione cancella la cassaforte';

  @override
  String get duressScreen => 'Schermata di coercizione';

  @override
  String get duressKeepDisguise =>
      'Il travestimento resta. Ripristina solo da un backup';

  @override
  String get disguiseTile => 'Travestimento';

  @override
  String get disguiseSubtitle => 'Apre il travestimento e non mostra i codici';

  @override
  String get launcherIcon => 'Icona di avvio';

  @override
  String launcherAppliedNote(String label) {
    return '$label. La schermata home può impiegare un momento ad aggiornarsi';
  }

  @override
  String get needsPinFirst => 'Imposta prima un PIN o una password';

  @override
  String get lockTile => 'Blocco';

  @override
  String get processSandbox => 'Sandbox dei processi';

  @override
  String get autoBackups => 'Backup automatici';

  @override
  String get backupCopyNote =>
      'Copie della cassaforte cifrata, protette dalla tua passphrase';

  @override
  String get backupNoPassphraseNote =>
      'I backup copiano la cassaforte cifrata, quindi sono leggibili solo con una passphrase. Questa cassaforte non ne ha una.';

  @override
  String get backupNeedFolder =>
      'I backup automatici hanno bisogno di una cartella in cui l\'app possa scrivere. Usa Esporta su questa piattaforma.';

  @override
  String get backupNow => 'Esegui backup ora';

  @override
  String get backupSaved => 'Backup salvato';

  @override
  String get backupVerified => 'Backup scritto e verificato';

  @override
  String get backupFolderHint =>
      'Scegli una cartella in Documenti, Download o Desktop a causa della sandbox';

  @override
  String get folderBad => 'Impossibile usare quella cartella';

  @override
  String get folderTile => 'Cartella';

  @override
  String get frequencyTile => 'Frequenza';

  @override
  String get freqAfterChange => 'Dopo ogni modifica';

  @override
  String get freqDaily => 'Ogni giorno';

  @override
  String get freqWeekly => 'Ogni settimana';

  @override
  String get backupsToKeep => 'Backup da conservare';

  @override
  String get lastBackup => 'Ultimo backup';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Nessun backup ancora scritto';

  @override
  String get notChosen => 'Non scelta';

  @override
  String get exportEncrypted => 'Esporta backup cifrato';

  @override
  String get exportSeed => 'Esporta file seed';

  @override
  String get seedSavedNote => 'File seed salvato. Non è cifrato';

  @override
  String get exportCancelled => 'Esportazione annullata';

  @override
  String get confirmExportTitle => 'Conferma esportazione';

  @override
  String get confirmEraseTitle => 'Conferma cancellazione';

  @override
  String get confirmWipeTitle => 'Conferma distruzione';

  @override
  String get typeExport => 'Scrivi EXPORT';

  @override
  String get typeErase => 'Scrivi ERASE';

  @override
  String get typeWipe => 'Scrivi WIPE';

  @override
  String get wipeNotEnabled => 'La distruzione non era attivata';

  @override
  String get notEncryptedConfirm => 'Non cifrato. Conferma prima di salvare';

  @override
  String get eraseVault => 'Cancella cassaforte';

  @override
  String get eraseVaultSubtitle =>
      'Elimina tutti gli account e mostra di nuovo la configurazione';

  @override
  String get eraseConfirmBody =>
      'Questo elimina tutti gli account su questo dispositivo. I backup già salvati non vengono eliminati. Non si può annullare.';

  @override
  String get erase => 'Cancella';

  @override
  String get importTile => 'Importa';

  @override
  String get syncOff => 'Disattiva. Associa dispositivi sulla tua rete locale';

  @override
  String get syncOn =>
      'Attiva. I dispositivi si associano sulla tua rete locale';

  @override
  String get bridgeTile => 'Ponte browser';

  @override
  String get bridgeOff =>
      'Disattivo. Lascia che un browser associato chieda i codici';

  @override
  String get bridgeOn =>
      'Attivo. I browser associati possono chiedere i codici dei siti collegati';

  @override
  String get steamAlerts => 'Avvisi di conferme Steam';

  @override
  String get steamAlertsSubtitle =>
      'Avvisa mentre la cassaforte è sbloccata. I controlli si fermano quando si blocca.';

  @override
  String get needsAttention => 'Richiede la tua attenzione';

  @override
  String get checking => 'Controllo in corso';

  @override
  String get livePreviewNote => 'Anteprima dal vivo, si applica ovunque';

  @override
  String aboutVersion(String version) {
    return 'Versione $version. Apache License 2.0. I codici sono generati sul dispositivo.';
  }

  @override
  String get noneSet => 'Niente impostato';

  @override
  String get notAvailableBrowser => 'Non disponibile nel browser';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# byte',
      one: '# byte',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => 'Registra chiave hardware';

  @override
  String get whileAppOpen => 'Mentre Sigilbox è aperto';

  @override
  String get themeSigilDark => 'Sigil scuro';

  @override
  String get themeAmoled => 'Nero amoled';

  @override
  String get themePaperLight => 'Carta chiara';

  @override
  String get themeDusk => 'Crepuscolo';

  @override
  String get themeContrast => 'Alto contrasto';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get accentCopper => 'Rame';

  @override
  String get accentAmber => 'Ambra';

  @override
  String get accentRose => 'Rosa';

  @override
  String get accentViolet => 'Viola';

  @override
  String get accentIndigo => 'Indaco';

  @override
  String get accentAzure => 'Azzurro';

  @override
  String get accentTeal => 'Petrolio';

  @override
  String get accentGreen => 'Verde';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentGraphite => 'Grafite';

  @override
  String get accentCustom => 'Personalizzato';

  @override
  String get fontSameAsInterface => 'Come l\'interfaccia';

  @override
  String get densityCompact => 'Compatta';

  @override
  String get densityComfortable => 'Comoda';

  @override
  String get densitySpacious => 'Ampia';

  @override
  String get sizeSmall => 'Piccolo';

  @override
  String get sizeMedium => 'Medio';

  @override
  String get sizeLarge => 'Grande';

  @override
  String get sizeXlarge => 'Extra grande';

  @override
  String get cornerSharp => 'Squadrati';

  @override
  String get cornerRounded => 'Arrotondati';

  @override
  String get cornerRound => 'Circolari';

  @override
  String get motionSystem => 'Sistema';

  @override
  String get motionReduce => 'Ridotte';

  @override
  String get motionFull => 'Complete';

  @override
  String get appearancePreview => 'Anteprima';

  @override
  String get appearancePreviewNote =>
      'I tuoi codici e le impostazioni usano questi colori e font ovunque, compresa la schermata di blocco.';

  @override
  String get accentAdjusted => 'Adattato per la leggibilità';

  @override
  String get themeSection => 'Tema';

  @override
  String get accentSection => 'Accento';

  @override
  String get interfaceFont => 'Font dell\'interfaccia';

  @override
  String get codeFontTile => 'Font dei codici';

  @override
  String textSize(int percent) {
    return 'Dimensione testo $percent%';
  }

  @override
  String get reset => 'Ripristina';

  @override
  String get densityTile => 'Densità';

  @override
  String get codeSizeTile => 'Dimensione codice';

  @override
  String get cornersTile => 'Angoli';

  @override
  String get motionTile => 'Animazioni';

  @override
  String get countdownRings => 'Anelli di conto alla rovescia';

  @override
  String get resetAppearance => 'Ripristina aspetto';

  @override
  String get resetAppearanceBody =>
      'Tema, accento, font, dimensioni e densità tornano ai valori predefiniti.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Tema $name';
  }

  @override
  String get formAccount => 'Account';

  @override
  String get formAddWebsite => 'Aggiungi sito';

  @override
  String get formAlgorithm => 'Algoritmo';

  @override
  String get formAlreadyListed => 'Già presente nell\'elenco';

  @override
  String get formMaxWebsites => 'Massimo 5 siti per account';

  @override
  String get formCounter => 'Contatore';

  @override
  String get formDeviceId => 'ID dispositivo';

  @override
  String get formDigits => 'Cifre';

  @override
  String get formEditTitle => 'Modifica account';

  @override
  String get formGroup => 'Gruppo';

  @override
  String get formWebsitesHint =>
      'Host che un browser associato può usare, come example.com';

  @override
  String get formIdentitySecret => 'Segreto identità';

  @override
  String get formIssuer => 'Emittente';

  @override
  String get formDeviceIdHint => 'Assomiglia a android: seguito da un UUID';

  @override
  String get formIconHint => 'Scelto dal nome, oppure scegli una lettera';

  @override
  String get formNeededForConfirmations => 'Necessario per le conferme';

  @override
  String get formNote => 'Nota';

  @override
  String get formPeriod => 'Periodo';

  @override
  String get formRevocationCode => 'Codice di revoca';

  @override
  String get formSecret => 'Segreto';

  @override
  String get formSharedSecret => 'Segreto condiviso';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Non è un nome host valido';

  @override
  String get formType => 'Tipo';

  @override
  String get formWebsites => 'Siti';

  @override
  String formAutoService(String service) {
    return 'Auto, $service';
  }

  @override
  String get formAutoLetter => 'Auto, lettera';

  @override
  String get iconLetterShort => 'Lettera';

  @override
  String get hexColor => 'Colore esadecimale';

  @override
  String get hexColorHint => 'Usa sei cifre esadecimali, come d7a15e';

  @override
  String get useThisColor => 'Usa questo colore';

  @override
  String get lightness => 'Luminosità';

  @override
  String accentSemantics(String label) {
    return 'Accento $label';
  }

  @override
  String get vaultFileUnreadable =>
      'Impossibile leggere il file della cassaforte';

  @override
  String get passphraseRequiredBrowser => 'Nel browser serve una passphrase';

  @override
  String get vaultCreateFailed => 'Impossibile creare la cassaforte';

  @override
  String get fileOpenFailed => 'Impossibile aprire quel file';

  @override
  String get fileSaveFailed => 'Impossibile salvare il file';

  @override
  String get unlockFirst => 'Sblocca prima la cassaforte';

  @override
  String get setPinOrPasswordFirst => 'Imposta prima un PIN o una password';

  @override
  String get deviceNoHardwareKey =>
      'Questo dispositivo non può comunicare con una chiave hardware';

  @override
  String get touchCurrentHardwareKey => 'Tocca la chiave hardware attuale';

  @override
  String get noHardwareEnrolled => 'Nessuna chiave hardware registrata';

  @override
  String get typeEraseConfirm => 'Scrivi ERASE per confermare';

  @override
  String get vaultMissing => 'La cassaforte manca';

  @override
  String get currentPassphraseMismatch =>
      'La passphrase attuale non corrisponde';

  @override
  String get browserVaultNeedsPassphrase =>
      'La cassaforte del browser richiede una passphrase';

  @override
  String get noPassphraseSet => 'Nessuna passphrase impostata';

  @override
  String get removeHardwareFirst => 'Rimuovi prima la chiave hardware';

  @override
  String get setVaultPinFirst => 'Imposta prima un PIN della cassaforte';

  @override
  String get duressPinLength =>
      'Il PIN di coercizione deve avere da 4 a 12 cifre';

  @override
  String get duressPinDifferent =>
      'Scegli un PIN diverso da quello della cassaforte';

  @override
  String get duressPinAlreadySet => 'Quel PIN di coercizione è già impostato';

  @override
  String get setPinBeforeDisguise =>
      'Imposta un PIN prima di travestire l\'app';

  @override
  String get calculatorNeedsNumericPin =>
      'Il travestimento da calcolatrice richiede un PIN numerico';

  @override
  String get passwordLengthError =>
      'La password deve avere da 8 a 128 caratteri';

  @override
  String get saveFailedKeepsMemory =>
      'Impossibile salvare le modifiche. Restano in memoria finché la cassaforte non può essere scritta. Riprova o esporta un backup.';

  @override
  String get steamConfirmationTitle => 'Conferma Steam';

  @override
  String get browserApprovalAlert =>
      'Un browser associato sta chiedendo approvazione';

  @override
  String steamConfirmationWaiting(String who) {
    return 'Una conferma è in attesa per $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# conferme Steam in attesa.',
      one: '# conferma Steam in attesa.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'La chiave della cassaforte manca. Importa un backup per ripristinarla';

  @override
  String get vaultUnreadableRestore =>
      'Impossibile leggere il file della cassaforte. Importa un backup per ripristinarlo.';

  @override
  String get backupErrorFolderMissing => 'La cartella di backup manca';

  @override
  String get backupErrorPermission =>
      'L\'app ha perso il permesso di scrivere nella cartella di backup';

  @override
  String get backupErrorVerify =>
      'Il backup non ha potuto essere verificato dopo la scrittura';

  @override
  String get backupErrorWrite => 'Impossibile scrivere il backup';

  @override
  String get importTooMany => 'Quel file ha troppi account';

  @override
  String get importUnreadable => 'Impossibile leggere quel file';

  @override
  String get importFileTooLarge => 'Quel file è troppo grande';

  @override
  String get importNeedsHardwareKey =>
      'Quel backup richiede la chiave hardware con cui è stato scritto';

  @override
  String get importWrongPassword => 'Quella password non ha aperto il backup';

  @override
  String get importFileEmpty => 'Quel file è vuoto';

  @override
  String get importImageTooLarge => 'Quell\'immagine è troppo grande';

  @override
  String get importNoQr => 'Nessun codice QR trovato in quell\'immagine';

  @override
  String get importQrNotAccount => 'Quel codice QR non è un link di account';

  @override
  String get importBackupNoAccounts => 'Il backup non contiene account';

  @override
  String get importFormatUnsupported => 'Quel formato di file non è supportato';

  @override
  String get importNoLinks => 'Nessun link di account trovato';

  @override
  String get importNoAccounts => 'Nessun account trovato';

  @override
  String get importMigrationNoData =>
      'Il link di migrazione non conteneva dati';

  @override
  String get importNotOtpauth => 'Il link non è un link otpauth';

  @override
  String get importNoSecret => 'Il link non contiene un segreto';

  @override
  String get importMigrationNoAccounts =>
      'Il link di migrazione non conteneva account';

  @override
  String get importMigrationNoSecret =>
      'La voce di migrazione non conteneva un segreto';

  @override
  String get importAegisIncomplete => 'Quel file Aegis è incompleto';

  @override
  String get importAegisNoSlot => 'Quel file Aegis non ha uno slot password';

  @override
  String get importAegisUnsupported =>
      'Quel file Aegis usa parametri non supportati';

  @override
  String get importAegisNoAccounts => 'Quel file Aegis non contiene account';

  @override
  String get importTwofasIncomplete => 'Quel file 2FAS è incompleto';

  @override
  String get importTwofasNoAccounts => 'Quel file 2FAS non contiene account';

  @override
  String get importBitwardenLocked =>
      'Questo export Bitwarden è legato al suo account. Esporta invece un file protetto da password';

  @override
  String get importBitwardenUnsupported =>
      'Quel file Bitwarden usa parametri non supportati';

  @override
  String get importBitwardenUnknownKdf =>
      'Quel file Bitwarden usa una derivazione di chiave sconosciuta';

  @override
  String get importBitwardenIncomplete => 'Quel file Bitwarden è incompleto';

  @override
  String get importBitwardenNoCodes =>
      'Quel file Bitwarden non contiene account con codici';

  @override
  String get importBitwardenEncType =>
      'Quel file Bitwarden usa un tipo di cifratura non supportato';

  @override
  String get importTruncated => 'Quel file è troncato';

  @override
  String get importProtonNoAccounts =>
      'Quel backup Proton non contiene account';

  @override
  String get importProtonIncomplete => 'Quel backup Proton è incompleto';

  @override
  String get importProtonVersion =>
      'Quella versione di backup Proton non è supportata';

  @override
  String get importLinkSkipped => 'Un link illeggibile è stato saltato';

  @override
  String get importFmtSigilbox => 'Backup e file seed di Sigilbox';

  @override
  String get importFmtAegis => 'Aegis, in chiaro e cifrato';

  @override
  String get importFmtAndotp => 'andOTP, in chiaro e cifrato';

  @override
  String get importFmtTwofas => '2FAS, in chiaro e cifrato';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), in chiaro e cifrato';

  @override
  String get importFmtProton => 'Proton Authenticator, in chiaro e cifrato';

  @override
  String get importFmtBitwarden =>
      'Bitwarden JSON, in chiaro e protetto da password';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Link di migrazione di Google Authenticator';

  @override
  String get importFmtSteam => 'maFiles di Steam';

  @override
  String get importFmtOtpauth =>
      'Link otpauth ed elenchi in testo semplice (ente Auth, WinAuth e altri)';

  @override
  String get importFmtQr =>
      'Immagini di codici QR (screenshot e foto di codici di configurazione)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Se Steam ti ha chiesto di approvare questo accesso, approva nell\'app Steam. Sigilbox aspetta qui finché Steam non risponde.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard ora vive in Sigilbox. Il vecchio autenticatore smetterà di generare codici. Conserva il codice di revoca altrove.';

  @override
  String get stfRevocationCode => 'Codice di revoca';

  @override
  String get stfRevocationCodeCopied => 'Codice di revoca copiato';

  @override
  String get stcConfirmations => 'Conferme';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam ha ancora bisogno del codice SMS prima di completare questo autenticatore. Il codice di revoca è sulla schermata di configurazione.';

  @override
  String get stcFinishSetup => 'Completa configurazione';

  @override
  String get stcSetUpSteamGuard => 'Configura Steam Guard';

  @override
  String get stcSignIn => 'Accedi';

  @override
  String get stcSignInAgain => 'Accedi di nuovo';

  @override
  String get stcAllow => 'Consenti';

  @override
  String get stcDeny => 'Nega';

  @override
  String get stcThatAccountIsNoLonger =>
      'Quell\'account non è più nella cassaforte';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'Il browser non può contattare Steam. Apri Sigilbox su un telefono o desktop per consentire o negare le conferme. I codici continuano a funzionare qui.';

  @override
  String get stcNothingIsWaiting => 'Niente in attesa.';

  @override
  String get stcRefresh => 'Aggiorna';

  @override
  String get stqApproveASignIn => 'Approva un accesso';

  @override
  String get stqScanQr => 'Scansiona QR';

  @override
  String get stqLookUpSignIn => 'Cerca accesso';

  @override
  String get stqApproveAnother => 'Approva un altro';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'Il browser non può contattare Steam. Apri Sigilbox su un telefono o desktop per approvare un accesso con QR. I codici continuano a funzionare qui.';

  @override
  String get stqThisNetworkHasSignedIn => 'Questa rete ha già fatto accesso.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Consenti o nega ciò che Steam aspetta per $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Scansiona il codice QR che Steam mostra sull\'altro dispositivo. Questo fa accedere $account laggiù. Controlla il luogo prima di consentire.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Accedi una volta perché Sigilbox possa approvare un accesso con QR di $account. La password va a Steam e non viene conservata.';
  }

  @override
  String get synScanTheQrCode => 'Scansiona il codice QR';

  @override
  String get synPair => 'Associa';

  @override
  String get synSyncNow => 'Sincronizza ora';

  @override
  String get synNameForExampleHome => 'Nome, per esempio Casa';

  @override
  String get synPairedTheFirstSyncIs =>
      'Associato. La prima sincronizzazione è in corso.';

  @override
  String get synApply => 'Applica';

  @override
  String get synNoPairedDevicesYet => 'Nessun dispositivo associato ancora';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Disattiva la sincronizzazione e rimuove tutte le associazioni';

  @override
  String get synNumbersMatch => 'I numeri corrispondono';

  @override
  String get synShownToDevicesYouPair => 'Mostrato ai dispositivi che associ';

  @override
  String get synItWillNeedToPair =>
      'Dovrà essere associato di nuovo prima di poter sincronizzare.';

  @override
  String get synForgetDevice => 'Dimenticare il dispositivo?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'La sincronizzazione copia tutta la tua cassaforte, inclusi i token di accesso Steam, sui dispositivi che associ. È cifrata end-to-end sulla tua rete locale. Nessun server, nessun cloud. Funziona solo mentre l\'app è aperta e la cassaforte sbloccata.';

  @override
  String get synAutoSync => 'Sincronizzazione automatica';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Tutta la tua cassaforte, inclusi i token di accesso Steam, andrà ai dispositivi che associ. Cifrata end-to-end sulla tua rete locale. Nessun server, nessun cloud.';

  @override
  String get synSyncIsNotAvailableIn =>
      'La sincronizzazione non è disponibile nel browser. Usa l\'app Android, Linux o desktop.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Questo numero corrisponde su entrambi i dispositivi?';

  @override
  String get synSync => 'Sincronizzazione';

  @override
  String get synWhileAPairedDeviceIs =>
      'Mentre un dispositivo associato è raggiungibile';

  @override
  String get synRemove => 'Rimuovi';

  @override
  String get synShowCodeOnThisDevice =>
      'Mostra il codice su questo dispositivo';

  @override
  String get synTurnOnSync => 'Attivare la sincronizzazione?';

  @override
  String get synIgnore => 'Ignora';

  @override
  String get synConnectByAddress => 'Connetti per indirizzo';

  @override
  String get synTurnOffSync => 'Disattiva sincronizzazione';

  @override
  String get synShowACodeOrEnter => 'Mostra un codice o inseriscine uno';

  @override
  String get synTrustThisNetwork => 'Considera fidata questa rete';

  @override
  String get synForgetAllDevices => 'Dimentica tutti i dispositivi';

  @override
  String get synApplyDeletions => 'Applicare le eliminazioni?';

  @override
  String get synNameOrLeaveEmptyTo => 'Nome, o lascia vuoto per saltare';

  @override
  String get synEnterACode => 'Inserisci un codice';

  @override
  String get synForget => 'Dimentica';

  @override
  String get synTurnOn => 'Attiva';

  @override
  String get synPairADevice => 'Associa un dispositivo';

  @override
  String get synPairedDevicesAreKept =>
      'I dispositivi associati sono conservati';

  @override
  String get brsForget => 'Dimentica';

  @override
  String get brsDoesThisNumberMatchIn =>
      'Questo numero corrisponde nell\'estensione?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Associato. Il browser ora può chiedere i codici.';

  @override
  String get brsSixWordsOrAQr =>
      'Sei parole o un codice QR, validi una volta sola';

  @override
  String get brsRelayAddress => 'Indirizzo relay';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'I browser su questo dispositivo raggiungono l\'app su 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Solo il codice attuale viene inviato, dentro il canale cifrato. Il segreto non lascia mai la cassaforte.';

  @override
  String get brsPort => 'Porta';

  @override
  String get brsThisHostNameIsShown =>
      'Questo nome host è mostrato come punycode perché contiene caratteri che possono imitare altre lettere. Controlla con cura.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'Il ponte browser richiede un server locale, che la versione web non può eseguire. Usa l\'app desktop o mobile.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Niente ancora. Le richieste compaiono qui mentre l\'app è in esecuzione.';

  @override
  String get brsBrowserBridge => 'Ponte browser';

  @override
  String get brsLocal => 'Locale';

  @override
  String get brsNoBrowsersPairedYet => 'Nessun browser associato ancora';

  @override
  String get brsDecline => 'Rifiuta';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry =>
      'L\'associazione non è finita. Riprova.';

  @override
  String get brsBrowserExtension => 'Estensione browser';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'I browser sulle tue reti di sincronizzazione fidate possono raggiungere l\'app. Mai su dati mobili o VPN';

  @override
  String get brsPairABrowser => 'Associa un browser';

  @override
  String get brsTrustedNetworks => 'Reti fidate';

  @override
  String get synTurnOnSyncAction => 'Attiva sincronizzazione';

  @override
  String get steamAccountInvalid => 'Il nome dell\'account non è valido';

  @override
  String get steamPasswordInvalid => 'La password non è valida';

  @override
  String get steamGuardCodeInvalid => 'Il codice Steam Guard non è valido';

  @override
  String get steamDeviceIdInvalid => 'L\'ID dispositivo non è valido';

  @override
  String get steamSmsCodeInvalid => 'Il codice SMS non è valido';

  @override
  String get steamSmsRejected => 'Quel codice SMS non è stato accettato';

  @override
  String get steamActivateFailed => 'Steam non ha attivato l\'autenticatore';

  @override
  String get steamTimeMissing => 'Steam non ha restituito l\'ora';

  @override
  String get steamQrNotSignin => 'Quel codice QR non è un accesso Steam.';

  @override
  String get steamSigninRejected => 'Steam non ha accettato quell\'accesso.';

  @override
  String get steamConfirmationInvalid => 'La conferma non è valida';

  @override
  String get steamSigninNotStarted => 'L\'accesso non è iniziato';

  @override
  String get steamSharedSecretMissing => 'Il segreto condiviso manca';

  @override
  String get steamIdInvalid => 'Lo Steam ID non è valido';

  @override
  String get steamIdentitySecretMissing => 'Il segreto identità manca';

  @override
  String get steamTimeInvalid => 'L\'ora non è valida';

  @override
  String get steamSessionMissing => 'La sessione Steam manca';

  @override
  String get steamKeyRejected => 'Steam ha rifiutato la chiave di accesso';

  @override
  String get steamPasswordTooLong => 'La password è troppo lunga';

  @override
  String get steamEncryptionFailed => 'La cifratura della password è fallita';

  @override
  String get steamRefreshFailed => 'Steam non ha rinnovato la sessione';

  @override
  String get steamQrRejected => 'Steam ha rifiutato quel QR di accesso.';

  @override
  String get steamResponseRejected => 'La risposta di Steam è stata rifiutata';

  @override
  String get steamAuthResponseRejected =>
      'La risposta dell\'autenticatore Steam è stata rifiutata';

  @override
  String get steamSigninAgain => 'Accedi di nuovo per caricare le conferme.';

  @override
  String get steamSigninUnfinished => 'Steam non ha completato l\'accesso';

  @override
  String get steamUnreachable => 'Impossibile contattare Steam';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam ha rifiutato la richiesta ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'Steam ha già un autenticatore su questo account. Rimuovilo o completa il suo codice SMS e riprova.';

  @override
  String get steamAskedAgain =>
      'Steam ha chiesto un altro codice dell\'autenticatore. Riprova il codice SMS.';

  @override
  String get steamDidNotAdd =>
      'Steam non ha aggiunto l\'autenticatore. Rimuovi quello vecchio o completa il suo codice SMS e riprova.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam non ha completato l\'accesso. Approva nell\'app Steam o riprova.';

  @override
  String get steamNoConfirmations =>
      'Steam non ha restituito conferme. Accedi di nuovo.';

  @override
  String get steamRateLimitSetup =>
      'Steam sta limitando la configurazione dell\'autenticatore. Attendi e riprova.';

  @override
  String get steamRateLimitApproval =>
      'Steam sta limitando l\'approvazione degli accessi. Attendi e riprova.';

  @override
  String get steamQrExpired =>
      'Quel QR di accesso è scaduto. Aggiornalo sull\'altro dispositivo e scansiona di nuovo.';

  @override
  String get steamSessionExpiredSms =>
      'La sessione Steam è scaduta. Accedi di nuovo, poi completa il codice SMS.';

  @override
  String get steamSessionExpiredQr =>
      'La sessione Steam è scaduta. Accedi di nuovo, poi scansiona il codice QR.';

  @override
  String get steamRequestUnfinished =>
      'Steam non ha potuto completare quella richiesta';

  @override
  String get steamAuthRejected =>
      'Steam ha rifiutato la richiesta dell\'autenticatore';

  @override
  String get steamCodeMismatch =>
      'Il codice dell\'autenticatore non corrispondeva. Riprova.';

  @override
  String get steamAllowFailed => 'Steam non ha consentito la conferma';

  @override
  String get steamDenyFailed => 'Steam non ha negato la conferma';

  @override
  String get steamSigninRejectedGeneric => 'Steam ha rifiutato l\'accesso';

  @override
  String get steamAddressRejected => 'L\'indirizzo Steam è stato rifiutato';

  @override
  String get steamRedirectRejected =>
      'Steam ha reindirizzato fuori dalla richiesta';

  @override
  String get steamNativeOnly =>
      'Registrazione Steam, conferme e accesso con QR funzionano nelle app per telefono e desktop';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'La risposta di Steam era troppo grande';

  @override
  String get steamUnreachableGeneric => 'Impossibile contattare Steam';

  @override
  String get steamAccountGone =>
      'Quell\'account Steam non è più nella cassaforte';

  @override
  String get syncErrNotEnabled => 'La sincronizzazione è disattivata';

  @override
  String get syncErrLocked => 'Sblocca la cassaforte per sincronizzare';

  @override
  String get syncErrNoNetwork => 'Nessuna rete disponibile';

  @override
  String get syncErrNetworkNotAllowed =>
      'Questa rete non è fidata per la sincronizzazione';

  @override
  String get syncErrPeerNotFound => 'L\'altro dispositivo non è stato trovato';

  @override
  String get syncErrPeerUnreachable =>
      'Impossibile raggiungere l\'altro dispositivo';

  @override
  String get syncErrAuthFailed =>
      'L\'altro dispositivo non ha potuto essere verificato';

  @override
  String get syncErrVersionMismatch =>
      'L\'altro dispositivo esegue una versione incompatibile';

  @override
  String get syncErrTimeout => 'La sincronizzazione è scaduta';

  @override
  String get syncErrTooLarge =>
      'I dati di sincronizzazione erano troppo grandi';

  @override
  String get syncErrMergeNeedsConfirm =>
      'La sincronizzazione vuole eliminare molti account';

  @override
  String get syncErrPairingExpired => 'Il codice di associazione è scaduto';

  @override
  String get syncErrPairingFailed =>
      'Il codice di associazione non corrisponde';

  @override
  String get syncErrCancelled => 'La sincronizzazione è stata annullata';

  @override
  String get syncErrInternal => 'La sincronizzazione è fallita';

  @override
  String get syncHintNetworkNotAllowed =>
      'Considera fidata questa rete qui sotto o connettiti a una fidata';

  @override
  String get syncHintNoNetwork => 'Connettiti a una rete wifi o ethernet';

  @override
  String get syncPaused => 'In pausa';

  @override
  String get syncFailed => 'Sincronizzazione fallita';

  @override
  String syncLastSync(String time) {
    return 'Ultima sincronizzazione: $time';
  }

  @override
  String get syncNoSyncYet => 'Ancora non sincronizzato';

  @override
  String get comfortAsk => 'Chiedi ogni volta';

  @override
  String get comfortActive => 'Solo mentre Sigilbox è aperto e attivo';

  @override
  String get comfortUnlocked => 'Finché la cassaforte è sbloccata';

  @override
  String get comfortAskSub =>
      'Ogni richiesta di codice mostra un avviso di approvazione qui';

  @override
  String get comfortActiveSub =>
      'I siti collegati ricevono risposta automatica mentre l\'app è in primo piano';

  @override
  String get comfortUnlockedSub =>
      'I siti collegati ricevono risposta anche in background. Usalo solo per un browser di cui ti fidi completamente';

  @override
  String get brAuditCodeServed => 'codice servito';

  @override
  String get brAuditLinkDenied => 'associazione negata';

  @override
  String get brAuditLinked => 'associato';

  @override
  String get brAuditDeniedLocked => 'negato, cassaforte bloccata';

  @override
  String get brAuditDeniedDeclined => 'negato, rifiutato';

  @override
  String get brAuditDeniedInactive => 'negato, inattivo';

  @override
  String get brAuditDeniedUnlinked => 'negato, sito non collegato';

  @override
  String get brAuditDeniedRate => 'negato, limite di frequenza';

  @override
  String get brAuditDeniedUnsupported => 'negato, non supportato';

  @override
  String wordNumber(int n) {
    return 'parola $n';
  }

  @override
  String pairingWith(String name) {
    return 'con $name';
  }

  @override
  String promptAccount(String label) {
    return 'Account: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser vuole collegare questo account a:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser chiede il codice attuale da usare su:';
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
    return 'La porta $port non è disponibile su questo dispositivo';
  }

  @override
  String get brLanBindFailed =>
      'Il listener LAN non ha potuto aprirsi su questa rete';

  @override
  String get disguiseSearchEvents => 'Cerca eventi';

  @override
  String get stfAccountNameLabel => 'Nome account';

  @override
  String get synDeviceName => 'Nome dispositivo';

  @override
  String get synTrustNetworkAutoSync =>
      'Considerare fidata questa rete per la sincronizzazione automatica?';

  @override
  String get brTurnOnBridge => 'Attivare il ponte browser?';

  @override
  String get brRelayAddress => 'Indirizzo relay';

  @override
  String get brPairedBrowsers => 'Browser associati';

  @override
  String get brRecentRequests => 'Richieste recenti';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Ultima sincronizzazione: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# aggiunti',
      one: '# aggiunto',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# aggiornati',
      one: '# aggiornato',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# rimossi',
      one: '# rimosso',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Nessuna modifica';

  @override
  String get synJustNow => 'Proprio ora';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# min fa',
      one: '# min fa',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# h fa',
      one: '# h fa',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# g fa',
      one: '# g fa',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L\'altro dispositivo ha eliminato # account. Applica le stesse eliminazioni qui o ignorale.',
      one: 'L\'altro dispositivo ha eliminato # account. Applica le stesse eliminazioni qui o ignorale.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Dispositivi associati';

  @override
  String get synAllowedNetworks => 'Reti consentite';

  @override
  String get synNetworkAlreadyTrusted => 'Questa rete è già attendibile';

  @override
  String get synAutoSyncOnlyTrusted =>
      'La sincronizzazione automatica funziona solo su reti attendibili';

  @override
  String get synOnlyWifiEthernet =>
      'Disponibile solo su wifi o ethernet, mai su rete cellulare o VPN';

  @override
  String get synNetworkFallback => 'Rete';

  @override
  String get synCurrentNetwork => 'Rete attuale';

  @override
  String get synTrusted => 'Attendibile';

  @override
  String get synTurnOffHeader => 'Disattiva';

  @override
  String get synReady => 'Pronto';

  @override
  String get synLookingForOther => 'Ricerca dell\'altro dispositivo';

  @override
  String get synSyncingState => 'Sincronizzazione';

  @override
  String get synOnTrustedNetwork => 'Su una rete attendibile';

  @override
  String get synPairingWorksNoTrust =>
      'L\'associazione funziona su questa rete. La sincronizzazione automatica richiede attendibilità.';

  @override
  String get synBothDevicesOpen =>
      'Entrambi i dispositivi devono essere aperti, sbloccati e sulla stessa rete';

  @override
  String get synRemoveTrustedNetworkQ => 'Rimuovere la rete attendibile?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'La sincronizzazione automatica non funzionerà più su questa rete.';

  @override
  String get synForgetAllDevicesQ => 'Dimenticare tutti i dispositivi?';

  @override
  String get synTurnOffSyncQ => 'Disattivare la sincronizzazione?';

  @override
  String get synEveryPairingRemoved =>
      'Tutte le associazioni vengono rimosse. I dispositivi dovranno essere associati di nuovo.';

  @override
  String get synSyncStopsPairingsKept =>
      'La sincronizzazione si interrompe. Le associazioni sono conservate per la prossima volta.';

  @override
  String get synForgetAll => 'Dimentica tutto';

  @override
  String get synTurnOffAction => 'Disattiva';

  @override
  String get synWordsDoNotMatch =>
      'Queste parole non corrispondono a nessun codice di associazione';

  @override
  String get synEnterAllSixWords =>
      'Inserisci tutte e sei le parole separate da spazi';

  @override
  String get synShowPairingCode => 'Mostra codice di associazione';

  @override
  String get synEnterPairingCode => 'Inserisci codice di associazione';

  @override
  String get synOrTypeSixWords =>
      'Oppure digita le sei parole separate da spazi';

  @override
  String get synHostPortExample => 'host:porta, per esempio 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Scade tra $seconds s. Il codice funziona una sola volta.';
  }

  @override
  String get brTurnOnBody =>
      'Un\'estensione del browser associata può chiedere a questa app i codici degli account che colleghi a un sito web. Solo un codice per un sito collegato lascia l\'app, verso un browser che hai associato, dentro un canale cifrato. Nient\'altro viene condiviso.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'Quando può $name ottenere i codici?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return 'Dimenticare $name?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'Il browser viene dissociato subito e deve essere associato di nuovo per chiedere i codici.';

  @override
  String get brBridgeIntroBody =>
      'L\'estensione del browser di Sigilbox può chiedere a questa app il codice attuale di un account che hai collegato a un sito web. Solo un codice per un sito collegato lascia l\'app, solo verso un browser che hai associato, dentro un canale cifrato. Segreti, account e siti web non vengono mai inviati.';

  @override
  String get brRelaySetAddressFirst =>
      'Tramite un server relay che ospiti tu. Imposta prima l\'indirizzo';

  @override
  String brThroughRelayUrl(String url) {
    return 'Tramite $url';
  }

  @override
  String get brNotSet => 'Non impostato';

  @override
  String brEnterInExtension(int seconds) {
    return 'Inseriscili nell\'estensione. Scade tra $seconds s. Il codice funziona una sola volta.';
  }

  @override
  String get brLinkWebsiteQ => 'Collegare un sito web?';

  @override
  String get brSendCodeQ => 'Inviare un codice?';

  @override
  String get brLinkAction => 'Collega';

  @override
  String get brSendOnce => 'Invia una volta';

  @override
  String get brPortHint => 'da 1024 a 65535, predefinita 47892';

  @override
  String get setNewPin => 'Nuovo PIN';

  @override
  String get setRemovePassphraseBody =>
      'La cassaforte non richiederà più una passphrase su questo dispositivo. Chiunque possa aprire l\'archivio dell\'app potrebbe aprire la cassaforte.';

  @override
  String get setRemoveHardwareBody =>
      'La chiave hardware non proteggerà più questa cassaforte. Servirà solo la passphrase.';

  @override
  String get setRemoveDuressBody =>
      'Il PIN di costrizione smetterà di funzionare. Questo non elimina la cassaforte.';

  @override
  String get setupPinWeakBody =>
      'Chiunque copi il file della cassaforte può indovinare un PIN in fretta. Una password o una chiave hardware è molto più forte.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# account pronti per l\'importazione',
      one: '# account pronto per l\'importazione',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Accedi a Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Codice Steam Guard';

  @override
  String get stfWaitingForSteam => 'In attesa di Steam';

  @override
  String get stfConfirmBySms => 'Conferma via SMS';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard è attivo';

  @override
  String get stfWebCannotCall =>
      'Il browser non può chiamare Steam. Usa l\'app del telefono o del desktop per attivare Steam Guard e consentire le conferme. I codici già nella cassaforte continuano a funzionare qui.';

  @override
  String get stfMoveSteamGuardBody =>
      'Questo sposta Steam Guard su questo dispositivo. Steam può chiedere un codice e-mail, un codice dell\'autenticatore attuale o un\'approvazione nell\'app Steam. La password è inviata a Steam e non viene conservata.';

  @override
  String get stfSignInLoadBody =>
      'Accedi per caricare le conferme di questo account. La password è inviata a Steam e non viene conservata.';

  @override
  String get stfHidePassword => 'Nascondi password';

  @override
  String get stfShowPassword => 'Mostra password';

  @override
  String get stfEnterEmailCode =>
      'Inserisci il codice che Steam ti ha inviato per e-mail.';

  @override
  String get stfEnterAuthCode =>
      'Inserisci il codice dell\'autenticatore attivo in questo momento.';

  @override
  String get stfWriteRevocation =>
      'Annota il codice di revoca prima di inserire il codice SMS. Steam lo usa se perdi questo dispositivo. L\'autenticatore è già salvato nella cassaforte.';

  @override
  String get stfSmsCode => 'Codice SMS';

  @override
  String get stfSteamNoCode => 'Steam non ha restituito un codice';

  @override
  String get stfSetupGone =>
      'La configurazione di Steam non è più nella cassaforte';

  @override
  String get stcCannotConfirmYet =>
      'Questo account può generare codici, ma non può ancora confermare gli scambi. Attiva Steam Guard o importa un maFile che includa identity secret e device id.';

  @override
  String get stcConfirmationsForGuard =>
      'Le conferme sono per gli account Steam Guard.';

  @override
  String get stcSignInOnceConfirmations =>
      'Accedi una volta perché Sigilbox possa chiedere a Steam cosa è in attesa. La sessione resta nella cassaforte.';

  @override
  String get stqSignInOnceApprove =>
      'Accedi una volta perché Sigilbox possa approvare questo accesso.';

  @override
  String get stqSharedSecretMissing => 'Lo shared secret manca';

  @override
  String get stqSignInLink => 'Link di accesso';

  @override
  String get stqCanFinish =>
      'Steam può completare l\'accesso su quel dispositivo.';

  @override
  String get stqDenied => 'Quell\'accesso è stato negato.';

  @override
  String get stqLocationMismatch =>
      'La posizione dell\'accesso non corrisponde a questo dispositivo.';

  @override
  String get stqManyAttempts =>
      'Steam ha visto molti tentativi di accesso su questa richiesta.';

  @override
  String get stqNetworkNew =>
      'Questa rete non ha mai effettuato l\'accesso prima.';

  @override
  String get stqSteamSignIn => 'Accesso a Steam';

  @override
  String get stqSteamClient => 'Client Steam';

  @override
  String get stqMobileApp => 'App mobile';

  @override
  String get stqUnknownDevice => 'Dispositivo sconosciuto';

  @override
  String get bioUnlockSigilbox => 'Sblocca Sigilbox';
}
