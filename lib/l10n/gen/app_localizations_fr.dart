// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get back => 'Retour';

  @override
  String get next => 'Suivant';

  @override
  String get password => 'Mot de passe';

  @override
  String get save => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié';

  @override
  String get close => 'Fermer';

  @override
  String get done => 'Terminé';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Saisissez votre phrase secrète';

  @override
  String get useBiometrics => 'Utiliser la biométrie';

  @override
  String get useBiometricsUnlock => 'Utilisez la biométrie pour déverrouiller';

  @override
  String get biometricsLockedOut =>
      'La biométrie est bloquée. Utilisez votre phrase secrète ou réessayez plus tard';

  @override
  String get biometricsFailed => 'La biométrie n\'a pas déverrouillé le coffre';

  @override
  String get hardwareKeyRequired => 'Clé physique requise';

  @override
  String get hardwareKeyNotRead => 'La clé physique n\'a pas été lue';

  @override
  String get hardwareKeyTouch => 'Touchez la clé physique';

  @override
  String get enterPasswordThenKey =>
      'Saisissez le mot de passe, puis touchez la clé physique';

  @override
  String get enterPinThenKey =>
      'Saisissez le PIN, puis touchez la clé physique';

  @override
  String get deviceCannotReadKey =>
      'Cet appareil ne peut pas lire la clé physique';

  @override
  String get hardwareKeyTransportHint =>
      'USB sur Linux et Android. NFC sur Android et iOS.';

  @override
  String get passphraseMismatch => 'La phrase secrète ne correspond pas';

  @override
  String get pinPadHint => 'Saisissez votre PIN';

  @override
  String get setupWelcomeTitle => 'Le coffre est scellé';

  @override
  String get setupChooseLock => 'Choisissez un verrou';

  @override
  String get setupSetLock => 'Définissez un verrou';

  @override
  String get setupChoosePin => 'Choisissez un PIN';

  @override
  String get setupEnterPinAgain => 'Saisissez le PIN à nouveau';

  @override
  String get setupConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get setupCreateVault => 'Créer le coffre';

  @override
  String get setupPinsMismatch => 'Les PIN ne correspondent pas';

  @override
  String get setupPasswordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get setupPinLength => 'Le PIN doit comporter 6 à 12 chiffres';

  @override
  String get setupAddAccount => 'Ajoutez un compte à votre façon';

  @override
  String get setupCodesStayHere => 'Les codes restent ici';

  @override
  String get setupImportBackup => 'Importer une sauvegarde ou un export';

  @override
  String get setupSkipForNow => 'Ignorer pour l\'instant';

  @override
  String get setupStartAgain => 'Recommencer';

  @override
  String get importAccountsTitle => 'Importer des comptes';

  @override
  String get importAccountsBody =>
      'Ajoutez-les au coffre ou remplacez tous les comptes déjà enregistrés.';

  @override
  String get importFinished => 'Importation terminée.';

  @override
  String get importFileUnreadable => 'Ce fichier n\'a pas pu être lu';

  @override
  String get backupPassword => 'Mot de passe de la sauvegarde';

  @override
  String get chooseFile => 'Choisir un fichier';

  @override
  String get continueButton => 'Continuer';

  @override
  String get replace => 'Remplacer';

  @override
  String get supportedFormats => 'Formats pris en charge';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# comptes importés.',
      one: '# compte importé.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# entrées ignorées.',
      one: '# entrée ignorée.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'Scanner un QR';

  @override
  String get cameraUnavailable =>
      'L\'appareil photo n\'est pas disponible. Collez le lien à la place.';

  @override
  String get shareQrTitle => 'Partager en QR';

  @override
  String get shareQrWarning =>
      'Quiconque scanne ce code peut générer vos codes. Ne le montrez qu\'à un appareil qui vous appartient.';

  @override
  String get accountGone => 'Ce compte a disparu';

  @override
  String get vaultOpenError => 'Le coffre n\'a pas pu être ouvert';

  @override
  String get startFreshTitle => 'Repartir à zéro ?';

  @override
  String get startFresh => 'Repartir à zéro';

  @override
  String get startFreshDelete => 'Supprimer et repartir à zéro';

  @override
  String get startFreshFromBackup => 'Repartir d\'une sauvegarde';

  @override
  String get addAccountTitle => 'Ajouter un compte';

  @override
  String get addScanQr => 'Scanner un QR';

  @override
  String get addScanQrHint =>
      'Pointez l\'appareil photo vers un code de configuration';

  @override
  String get addManual => 'Saisie manuelle';

  @override
  String get addManualHint => 'Saisissez vous-même le secret et les détails';

  @override
  String get addImportFile => 'Importer un fichier';

  @override
  String get addImportFileHint => 'Importez des comptes depuis une autre app';

  @override
  String get addImportImage => 'Importer une image QR';

  @override
  String get addImportImageHint =>
      'Lisez des codes de configuration depuis une capture ou une photo';

  @override
  String get addPasteLink => 'Coller un lien';

  @override
  String get addPasteLinkHint => 'Utilisez un lien otpauth du presse-papiers';

  @override
  String get addSteam => 'Configurer Steam Guard';

  @override
  String get addSteamHint => 'Déplacez un authentificateur Steam ici';

  @override
  String get vaultBrokenBody =>
      'Le fichier de coffre endommagé est supprimé définitivement. Ce qui n\'était stocké que dedans ne peut pas être récupéré.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Ferme dans # secondes',
      one: 'Ferme dans # seconde',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'lien otpauth';

  @override
  String get biometricInvalidated =>
      'La biométrie a changé sur cet appareil. Déverrouillez avec votre phrase secrète, puis réactivez le déverrouillage biométrique';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Réessayez dans # secondes',
      one: 'Réessayez dans # seconde',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Branchez la clé sur un appareil Linux ou Android, ou approchez-la d\'un téléphone Android ou iOS.';

  @override
  String get importPickFileBody =>
      'Choisissez un fichier exporté depuis une autre app. Les fichiers chiffrés demandent leur mot de passe de sauvegarde. Les copies de coffre Sigilbox s\'ouvrent avec la phrase secrète en vigueur lors de leur écriture.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Saisissez le mot de passe de sauvegarde $app';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# comptes',
      one: '# compte',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Ajouter';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importation terminée. # entrées ignorées.',
      one: 'Importation terminée. # entrée ignorée.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Langue';

  @override
  String get systemDefault => 'Langue du système';

  @override
  String get setupPinExplain =>
      'Un PIN comporte 6 à 12 chiffres. Un mot de passe comporte au moins 8 caractères. Vous pouvez l\'ignorer sur un téléphone ou un ordinateur. Un coffre de navigateur exige toujours une phrase secrète.';

  @override
  String get setupRestoreExplain =>
      'Importez une sauvegarde ou un fichier graine, puis choisissez un nouveau verrou. Cet appareil n\'a plus de coffre lisible.';

  @override
  String get setupAddExplain =>
      'Scannez un code QR, collez un lien otpauth, saisissez un secret, importez une sauvegarde ou enregistrez Steam Guard sur l\'app téléphone ou ordinateur.';

  @override
  String get setupVaultExplain =>
      'Les secrets sont dans un coffre AES-256-GCM. Un PIN ou un mot de passe enveloppe la clé avec Argon2id, et une YubiKey peut aussi être exigée. Android bloque les captures d\'écran et les codes copiés peuvent s\'effacer seuls.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox génère des codes TOTP, HOTP et Steam Guard sur cet appareil. Les codes restent ici. L\'enregistrement Steam, les confirmations et la connexion par QR ne contactent Steam que lorsque vous les lancez.';

  @override
  String get vaultEmptyTitle => 'Aucun compte pour l\'instant';

  @override
  String get vaultEmptyBody => 'Ajoutez un compte TOTP, HOTP ou Steam Guard.';

  @override
  String get vaultNoMatch => 'Aucun résultat';

  @override
  String get vaultNoMatchHint =>
      'Essayez une autre recherche ou un autre groupe.';

  @override
  String get vaultAllAccounts => 'Tous les comptes';

  @override
  String get vaultFavorites => 'Favoris';

  @override
  String get vaultGroups => 'Groupes';

  @override
  String get search => 'Rechercher';

  @override
  String get searchShortcut => 'Rechercher (Ctrl+F)';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get settings => 'Réglages';

  @override
  String get sync => 'Synchroniser';

  @override
  String get import => 'Importer';

  @override
  String get lock => 'Verrouiller';

  @override
  String get lockShortcut => 'Verrouiller (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Ajouter un compte (Ctrl+N)';

  @override
  String get lockNeedsPin =>
      'Le verrouillage est disponible après avoir défini un PIN';

  @override
  String get moreActions => 'Plus d\'actions';

  @override
  String get edit => 'Modifier';

  @override
  String get shareAccount => 'Partager ce compte';

  @override
  String get showQrCode => 'Afficher le code QR';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountBody => 'Cela retire le secret du coffre.';

  @override
  String get shareQrBody =>
      'Le code QR contient le secret du compte. Quiconque le scanne peut générer vos codes.';

  @override
  String get pinToTop => 'Épingler en haut';

  @override
  String get unpin => 'Désépingler';

  @override
  String get nextCode => 'Code suivant';

  @override
  String get confirmations => 'Confirmations';

  @override
  String get approveSignIn => 'Approuver une connexion';

  @override
  String get finishSteamSetup => 'Terminer la configuration Steam';

  @override
  String get signInWithQr => 'Se connecter avec un QR';

  @override
  String get linkedWebsites => 'Sites web liés';

  @override
  String get confirmPassphrase => 'Confirmer la phrase secrète';

  @override
  String get passphrase => 'Phrase secrète';

  @override
  String get retry => 'Réessayer';

  @override
  String backupFailing(String error) {
    return 'Les sauvegardes automatiques échouent. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Un navigateur associé peut demander le code de ce compte sur :  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'le code expire dans # secondes',
      one: 'le code expire dans # seconde',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Activé';

  @override
  String get off => 'Désactivé';

  @override
  String get chooseIcon => 'Choisir une icône';

  @override
  String get searchIcons => 'Rechercher des icônes';

  @override
  String get iconAuto => 'Auto';

  @override
  String get iconLetter => 'Lettre';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# secondes',
      one: '# seconde',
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
  String get autoLockImmediately => 'Immédiatement';

  @override
  String get autoLockNever => 'Jamais';

  @override
  String get sortIssuer => 'Émetteur';

  @override
  String get sortAccountName => 'Nom du compte';

  @override
  String get sortManual => 'Manuel';

  @override
  String get launcherCalculator => 'Calculatrice';

  @override
  String get launcherCalendar => 'Calendrier';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get secDisplay => 'Affichage';

  @override
  String get secSecurity => 'Sécurité';

  @override
  String get secBackup => 'Sauvegarde et importation';

  @override
  String get secSync => 'Synchronisation';

  @override
  String get secBrowser => 'Extension de navigateur';

  @override
  String get secAbout => 'À propos';

  @override
  String get appearanceTile => 'Apparence';

  @override
  String get appearanceSubtitle => 'Thème, accent, polices et tailles';

  @override
  String get sortTile => 'Tri';

  @override
  String get hideCodesTile => 'Masquer les codes jusqu\'au toucher';

  @override
  String get keepAwakeTile => 'Garder l\'écran allumé';

  @override
  String get vaultPassphrase => 'Phrase secrète du coffre';

  @override
  String get passphraseType => 'Type de phrase secrète';

  @override
  String get changePassphrase => 'Changer la phrase secrète';

  @override
  String get removePassphrase => 'Retirer la phrase secrète';

  @override
  String get passphraseUpdated => 'Phrase secrète mise à jour';

  @override
  String get passphraseRemoved => 'Phrase secrète retirée';

  @override
  String get currentPassphrase => 'Phrase secrète actuelle';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get atLeast8 => 'Au moins 8 caractères';

  @override
  String get pinDigits => '4 à 12 chiffres';

  @override
  String get pinWeakWarning =>
      'Un PIN peut être deviné vite par quiconque copie le fichier du coffre. Un mot de passe ou une clé physique est bien plus solide.';

  @override
  String get passwordsMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get entriesMismatch => 'Les saisies ne correspondent pas';

  @override
  String get confirmMismatch => 'La confirmation ne correspond pas';

  @override
  String get repeat => 'Répéter';

  @override
  String get current => 'Actuel';

  @override
  String get autoLockTile => 'Verrouillage automatique';

  @override
  String get biometricUnlock => 'Déverrouillage biométrique';

  @override
  String get biometricSubtitle =>
      'Déverrouille avec votre empreinte ou votre visage. La clé reste dans l\'Android Keystore';

  @override
  String get biometricStoreKey =>
      'Stocke une clé du coffre dans le stockage sécurisé';

  @override
  String get biometricHardwareConflict =>
      'Désactivez la clé physique avant d\'utiliser la biométrie';

  @override
  String get noBiometrics => 'Pas de biométrie sur cet appareil';

  @override
  String get hardwareKeyEnroll => 'Enregistrer une clé physique';

  @override
  String get hardwareKeyEnrolled => 'Clé physique enregistrée';

  @override
  String get hardwareKeyRemoved => 'Clé physique retirée';

  @override
  String get hardwareKeyRemove => 'Retirer la clé physique';

  @override
  String get hardwareKeyReplace => 'Remplacer la clé physique';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 sur le slot 2, en USB ou NFC, en plus du PIN ou du mot de passe';

  @override
  String get hardwareKeyTransport =>
      'USB sur Linux et Android. NFC sur Android et iOS';

  @override
  String get blockScreenshots => 'Bloquer les captures d\'écran';

  @override
  String get blockScreenshotsAndroid =>
      'Android bloque les captures et l\'enregistrement d\'écran';

  @override
  String get blockScreenshotsOther =>
      'Android seulement. Les autres plateformes masquent les codes dans le sélecteur d\'apps';

  @override
  String get clipboardTile => 'Vider le presse-papiers';

  @override
  String get clipboardSection => 'Presse-papiers';

  @override
  String get duressPin => 'PIN de contrainte';

  @override
  String get duressPinSet => 'Définir le PIN de contrainte';

  @override
  String get duressPinChange => 'Changer le PIN de contrainte';

  @override
  String get duressPinRemove => 'Retirer le PIN de contrainte';

  @override
  String get duressPinSaved => 'PIN de contrainte enregistré';

  @override
  String get duressPinWipes => 'Le PIN de contrainte efface le coffre';

  @override
  String get duressScreen => 'Écran de contrainte';

  @override
  String get duressKeepDisguise =>
      'Le déguisement reste. Ne restaurez que depuis une sauvegarde';

  @override
  String get disguiseTile => 'Déguisement';

  @override
  String get disguiseSubtitle =>
      'Ouvre le déguisement et n\'affiche pas les codes';

  @override
  String get launcherIcon => 'Icône de lancement';

  @override
  String launcherAppliedNote(String label) {
    return '$label. L\'écran d\'accueil peut mettre un moment à se mettre à jour';
  }

  @override
  String get needsPinFirst => 'Définissez d\'abord un PIN ou un mot de passe';

  @override
  String get lockTile => 'Verrouillage';

  @override
  String get processSandbox => 'Bac à sable des processus';

  @override
  String get autoBackups => 'Sauvegardes automatiques';

  @override
  String get backupCopyNote =>
      'Copies du coffre chiffré, protégées par votre phrase secrète';

  @override
  String get backupNoPassphraseNote =>
      'Les sauvegardes copient le coffre chiffré, elles ne sont donc lisibles qu\'avec une phrase secrète. Ce coffre n\'en a pas.';

  @override
  String get backupNeedFolder =>
      'Les sauvegardes automatiques ont besoin d\'un dossier accessible en écriture. Utilisez Exporter sur cette plateforme.';

  @override
  String get backupNow => 'Sauvegarder maintenant';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String get backupVerified => 'Sauvegarde écrite et vérifiée';

  @override
  String get backupFolderHint =>
      'Choisissez un dossier dans Documents, Téléchargements ou Bureau à cause du bac à sable';

  @override
  String get folderBad => 'Ce dossier n\'a pas pu être utilisé';

  @override
  String get folderTile => 'Dossier';

  @override
  String get frequencyTile => 'Fréquence';

  @override
  String get freqAfterChange => 'Après chaque modification';

  @override
  String get freqDaily => 'Chaque jour';

  @override
  String get freqWeekly => 'Chaque semaine';

  @override
  String get backupsToKeep => 'Sauvegardes à conserver';

  @override
  String get lastBackup => 'Dernière sauvegarde';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Aucune sauvegarde pour l\'instant';

  @override
  String get notChosen => 'Non choisi';

  @override
  String get exportEncrypted => 'Exporter une sauvegarde chiffrée';

  @override
  String get exportSeed => 'Exporter un fichier graine';

  @override
  String get seedSavedNote =>
      'Fichier graine enregistré. Il n\'est pas chiffré';

  @override
  String get exportCancelled => 'Exportation annulée';

  @override
  String get confirmExportTitle => 'Confirmer l\'exportation';

  @override
  String get confirmEraseTitle => 'Confirmer l\'effacement';

  @override
  String get confirmWipeTitle => 'Confirmer la destruction';

  @override
  String get typeExport => 'Tapez EXPORT';

  @override
  String get typeErase => 'Tapez ERASE';

  @override
  String get typeWipe => 'Tapez WIPE';

  @override
  String get wipeNotEnabled => 'La destruction n\'était pas activée';

  @override
  String get notEncryptedConfirm =>
      'Non chiffré. Confirmez avant d\'enregistrer';

  @override
  String get eraseVault => 'Effacer le coffre';

  @override
  String get eraseVaultSubtitle =>
      'Supprime tous les comptes et réaffiche la configuration';

  @override
  String get eraseConfirmBody =>
      'Cela supprime tous les comptes de cet appareil. Les sauvegardes déjà enregistrées ne sont pas supprimées. C\'est irréversible.';

  @override
  String get erase => 'Effacer';

  @override
  String get importTile => 'Importer';

  @override
  String get syncOff =>
      'Désactivée. Associez des appareils sur votre réseau local';

  @override
  String get syncOn =>
      'Activée. Les appareils s\'associent sur votre réseau local';

  @override
  String get bridgeTile => 'Pont navigateur';

  @override
  String get bridgeOff =>
      'Désactivé. Laissez un navigateur associé demander des codes';

  @override
  String get bridgeOn =>
      'Activé. Les navigateurs associés peuvent demander les codes des sites liés';

  @override
  String get steamAlerts => 'Alertes de confirmations Steam';

  @override
  String get steamAlertsSubtitle =>
      'Avertit tant que le coffre est déverrouillé. Les vérifications s\'arrêtent au verrouillage.';

  @override
  String get needsAttention => 'Nécessite votre attention';

  @override
  String get checking => 'Vérification';

  @override
  String get livePreviewNote => 'Aperçu en direct, appliqué partout';

  @override
  String aboutVersion(String version) {
    return 'Version $version. Apache License 2.0. Les codes sont générés sur l\'appareil.';
  }

  @override
  String get noneSet => 'Aucun défini';

  @override
  String get notAvailableBrowser => 'Non disponible dans le navigateur';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# octets',
      one: '# octet',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size Ko';
  }

  @override
  String get enrollHardwareKeyTitle => 'Enregistrer une clé physique';

  @override
  String get whileAppOpen => 'Pendant que Sigilbox est ouvert';

  @override
  String get themeSigilDark => 'Sigil sombre';

  @override
  String get themeAmoled => 'Noir amoled';

  @override
  String get themePaperLight => 'Papier clair';

  @override
  String get themeDusk => 'Crépuscule';

  @override
  String get themeContrast => 'Contraste élevé';

  @override
  String get themeSystem => 'Système';

  @override
  String get accentCopper => 'Cuivre';

  @override
  String get accentAmber => 'Ambre';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentAzure => 'Azur';

  @override
  String get accentTeal => 'Sarcelle';

  @override
  String get accentGreen => 'Vert';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentGraphite => 'Graphite';

  @override
  String get accentCustom => 'Personnalisé';

  @override
  String get fontSameAsInterface => 'Comme l\'interface';

  @override
  String get densityCompact => 'Compacte';

  @override
  String get densityComfortable => 'Confortable';

  @override
  String get densitySpacious => 'Espacée';

  @override
  String get sizeSmall => 'Petit';

  @override
  String get sizeMedium => 'Moyen';

  @override
  String get sizeLarge => 'Grand';

  @override
  String get sizeXlarge => 'Très grand';

  @override
  String get cornerSharp => 'Vif';

  @override
  String get cornerRounded => 'Arrondi';

  @override
  String get cornerRound => 'Rond';

  @override
  String get motionSystem => 'Système';

  @override
  String get motionReduce => 'Réduire';

  @override
  String get motionFull => 'Complet';

  @override
  String get appearancePreview => 'Aperçu';

  @override
  String get appearancePreviewNote =>
      'Vos codes et réglages utilisent ces couleurs et polices partout, y compris l\'écran de verrouillage.';

  @override
  String get accentAdjusted => 'Ajusté pour la lisibilité';

  @override
  String get themeSection => 'Thème';

  @override
  String get accentSection => 'Accent';

  @override
  String get interfaceFont => 'Police d\'interface';

  @override
  String get codeFontTile => 'Police des codes';

  @override
  String textSize(int percent) {
    return 'Taille du texte $percent%';
  }

  @override
  String get reset => 'Réinitialiser';

  @override
  String get densityTile => 'Densité';

  @override
  String get codeSizeTile => 'Taille des codes';

  @override
  String get cornersTile => 'Coins';

  @override
  String get motionTile => 'Animations';

  @override
  String get countdownRings => 'Anneaux de compte à rebours';

  @override
  String get resetAppearance => 'Réinitialiser l\'apparence';

  @override
  String get resetAppearanceBody =>
      'Thème, accent, polices, tailles et densité reviennent aux valeurs par défaut.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Thème $name';
  }

  @override
  String get formAccount => 'Compte';

  @override
  String get formAddWebsite => 'Ajouter un site web';

  @override
  String get formAlgorithm => 'Algorithme';

  @override
  String get formAlreadyListed => 'Déjà dans la liste';

  @override
  String get formMaxWebsites => '5 sites web maximum par compte';

  @override
  String get formCounter => 'Compteur';

  @override
  String get formDeviceId => 'ID d\'appareil';

  @override
  String get formDigits => 'Chiffres';

  @override
  String get formEditTitle => 'Modifier le compte';

  @override
  String get formGroup => 'Groupe';

  @override
  String get formWebsitesHint =>
      'Hôtes qu\'un navigateur associé peut utiliser, comme example.com';

  @override
  String get formIdentitySecret => 'Secret d\'identité';

  @override
  String get formIssuer => 'Émetteur';

  @override
  String get formDeviceIdHint => 'Ressemble à android: suivi d\'un UUID';

  @override
  String get formIconHint =>
      'Choisie d\'après le nom, ou choisissez une lettre';

  @override
  String get formNeededForConfirmations => 'Nécessaire pour les confirmations';

  @override
  String get formNote => 'Note';

  @override
  String get formPeriod => 'Période';

  @override
  String get formRevocationCode => 'Code de révocation';

  @override
  String get formSecret => 'Secret';

  @override
  String get formSharedSecret => 'Secret partagé';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Ce nom d\'hôte n\'est pas valide';

  @override
  String get formType => 'Type';

  @override
  String get formWebsites => 'Sites web';

  @override
  String formAutoService(String service) {
    return 'Auto, $service';
  }

  @override
  String get formAutoLetter => 'Auto, lettre';

  @override
  String get iconLetterShort => 'Lettre';

  @override
  String get hexColor => 'Couleur hexadécimale';

  @override
  String get hexColorHint => 'Utilisez six chiffres hex, comme d7a15e';

  @override
  String get useThisColor => 'Utiliser cette couleur';

  @override
  String get lightness => 'Luminosité';

  @override
  String accentSemantics(String label) {
    return 'Accent $label';
  }

  @override
  String get vaultFileUnreadable => 'Le fichier du coffre n\'a pas pu être lu';

  @override
  String get passphraseRequiredBrowser =>
      'Une phrase secrète est requise dans le navigateur';

  @override
  String get vaultCreateFailed => 'Le coffre n\'a pas pu être créé';

  @override
  String get fileOpenFailed => 'Ce fichier n\'a pas pu être ouvert';

  @override
  String get fileSaveFailed => 'Le fichier n\'a pas pu être enregistré';

  @override
  String get unlockFirst => 'Déverrouillez d\'abord le coffre';

  @override
  String get setPinOrPasswordFirst =>
      'Définissez d\'abord un PIN ou un mot de passe';

  @override
  String get deviceNoHardwareKey =>
      'Cet appareil ne peut pas communiquer avec une clé physique';

  @override
  String get touchCurrentHardwareKey => 'Touchez la clé physique actuelle';

  @override
  String get noHardwareEnrolled => 'Aucune clé physique enregistrée';

  @override
  String get typeEraseConfirm => 'Tapez ERASE pour confirmer';

  @override
  String get vaultMissing => 'Le coffre est manquant';

  @override
  String get currentPassphraseMismatch =>
      'La phrase secrète actuelle ne correspond pas';

  @override
  String get browserVaultNeedsPassphrase =>
      'Le coffre du navigateur a besoin d\'une phrase secrète';

  @override
  String get noPassphraseSet => 'Aucune phrase secrète définie';

  @override
  String get removeHardwareFirst => 'Retirez d\'abord la clé physique';

  @override
  String get setVaultPinFirst => 'Définissez d\'abord un PIN de coffre';

  @override
  String get duressPinLength =>
      'Le PIN de contrainte doit comporter 4 à 12 chiffres';

  @override
  String get duressPinDifferent =>
      'Choisissez un PIN différent du PIN du coffre';

  @override
  String get duressPinAlreadySet => 'Ce PIN de contrainte est déjà défini';

  @override
  String get setPinBeforeDisguise =>
      'Définissez un PIN avant de déguiser l\'app';

  @override
  String get calculatorNeedsNumericPin =>
      'Le déguisement calculatrice exige un PIN numérique';

  @override
  String get passwordLengthError =>
      'Le mot de passe doit comporter 8 à 128 caractères';

  @override
  String get saveFailedKeepsMemory =>
      'Vos modifications n\'ont pas pu être enregistrées. Elles sont gardées en mémoire jusqu\'à ce que le coffre puisse être écrit. Réessayez ou exportez une sauvegarde.';

  @override
  String get steamConfirmationTitle => 'Confirmation Steam';

  @override
  String get browserApprovalAlert =>
      'Un navigateur associé demande une approbation';

  @override
  String steamConfirmationWaiting(String who) {
    return 'Une confirmation attend pour $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# confirmations Steam en attente.',
      one: '# confirmation Steam en attente.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'La clé du coffre est manquante. Importez une sauvegarde pour la restaurer';

  @override
  String get vaultUnreadableRestore =>
      'Le fichier du coffre n\'a pas pu être lu. Importez une sauvegarde pour le restaurer.';

  @override
  String get backupErrorFolderMissing =>
      'Le dossier de sauvegarde est manquant';

  @override
  String get backupErrorPermission =>
      'L\'app a perdu la permission d\'écrire dans le dossier de sauvegarde';

  @override
  String get backupErrorVerify =>
      'La sauvegarde n\'a pas pu être vérifiée après écriture';

  @override
  String get backupErrorWrite => 'La sauvegarde n\'a pas pu être écrite';

  @override
  String get importTooMany => 'Ce fichier contient trop de comptes';

  @override
  String get importUnreadable => 'Ce fichier n\'a pas pu être lu';

  @override
  String get importFileTooLarge => 'Ce fichier est trop volumineux';

  @override
  String get importNeedsHardwareKey =>
      'Cette sauvegarde exige la clé physique avec laquelle elle a été écrite';

  @override
  String get importWrongPassword =>
      'Ce mot de passe n\'a pas ouvert la sauvegarde';

  @override
  String get importFileEmpty => 'Ce fichier est vide';

  @override
  String get importImageTooLarge => 'Cette image est trop volumineuse';

  @override
  String get importNoQr => 'Aucun code QR trouvé dans cette image';

  @override
  String get importQrNotAccount => 'Ce code QR n\'est pas un lien de compte';

  @override
  String get importBackupNoAccounts => 'La sauvegarde n\'a pas de comptes';

  @override
  String get importFormatUnsupported =>
      'Ce format de fichier n\'est pas pris en charge';

  @override
  String get importNoLinks => 'Aucun lien de compte trouvé';

  @override
  String get importNoAccounts => 'Aucun compte trouvé';

  @override
  String get importMigrationNoData =>
      'Le lien de migration n\'avait pas de données';

  @override
  String get importNotOtpauth => 'Le lien n\'est pas un lien otpauth';

  @override
  String get importNoSecret => 'Le lien n\'a pas de secret';

  @override
  String get importMigrationNoAccounts =>
      'Le lien de migration n\'avait pas de comptes';

  @override
  String get importMigrationNoSecret =>
      'L\'entrée de migration n\'avait pas de secret';

  @override
  String get importAegisIncomplete => 'Ce fichier Aegis est incomplet';

  @override
  String get importAegisNoSlot =>
      'Ce fichier Aegis n\'a pas de slot de mot de passe';

  @override
  String get importAegisUnsupported =>
      'Ce fichier Aegis utilise des paramètres non pris en charge';

  @override
  String get importAegisNoAccounts => 'Ce fichier Aegis n\'a pas de comptes';

  @override
  String get importTwofasIncomplete => 'Ce fichier 2FAS est incomplet';

  @override
  String get importTwofasNoAccounts => 'Ce fichier 2FAS n\'a pas de comptes';

  @override
  String get importBitwardenLocked =>
      'Cet export Bitwarden est lié à son compte. Exportez plutôt un fichier protégé par mot de passe';

  @override
  String get importBitwardenUnsupported =>
      'Ce fichier Bitwarden utilise des paramètres non pris en charge';

  @override
  String get importBitwardenUnknownKdf =>
      'Ce fichier Bitwarden utilise une dérivation de clé inconnue';

  @override
  String get importBitwardenIncomplete => 'Ce fichier Bitwarden est incomplet';

  @override
  String get importBitwardenNoCodes =>
      'Ce fichier Bitwarden n\'a pas de comptes avec des codes';

  @override
  String get importBitwardenEncType =>
      'Ce fichier Bitwarden utilise un type de chiffrement non pris en charge';

  @override
  String get importTruncated => 'Ce fichier est tronqué';

  @override
  String get importProtonNoAccounts =>
      'Cette sauvegarde Proton n\'a pas de comptes';

  @override
  String get importProtonIncomplete => 'Cette sauvegarde Proton est incomplète';

  @override
  String get importProtonVersion =>
      'Cette version de sauvegarde Proton n\'est pas prise en charge';

  @override
  String get importLinkSkipped => 'Un lien illisible a été ignoré';

  @override
  String get importFmtSigilbox => 'Sauvegardes et fichiers graines Sigilbox';

  @override
  String get importFmtAegis => 'Aegis, simple et chiffré';

  @override
  String get importFmtAndotp => 'andOTP, simple et chiffré';

  @override
  String get importFmtTwofas => '2FAS, simple et chiffré';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), simple et chiffré';

  @override
  String get importFmtProton => 'Proton Authenticator, simple et chiffré';

  @override
  String get importFmtBitwarden =>
      'Bitwarden JSON, simple et protégé par mot de passe';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Liens de migration Google Authenticator';

  @override
  String get importFmtSteam => 'maFiles Steam';

  @override
  String get importFmtOtpauth =>
      'Liens otpauth et listes en texte brut (ente Auth, WinAuth et autres)';

  @override
  String get importFmtQr =>
      'Images de codes QR (captures et photos de codes de configuration)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Si Steam vous a demandé d\'approuver cette connexion, acceptez-la dans l\'app Steam. Sigilbox attend ici la réponse de Steam.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard vit maintenant dans Sigilbox. L\'ancien authentificateur ne générera plus de codes. Gardez le code de révocation ailleurs.';

  @override
  String get stfRevocationCode => 'Code de révocation';

  @override
  String get stfRevocationCodeCopied => 'Code de révocation copié';

  @override
  String get stcConfirmations => 'Confirmations';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam a encore besoin du code SMS avant de terminer cet authentificateur. Le code de révocation est sur l\'écran de configuration.';

  @override
  String get stcFinishSetup => 'Terminer la configuration';

  @override
  String get stcSetUpSteamGuard => 'Configurer Steam Guard';

  @override
  String get stcSignIn => 'Se connecter';

  @override
  String get stcSignInAgain => 'Se reconnecter';

  @override
  String get stcAllow => 'Autoriser';

  @override
  String get stcDeny => 'Refuser';

  @override
  String get stcThatAccountIsNoLonger => 'Ce compte n\'est plus dans le coffre';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'Le navigateur ne peut pas contacter Steam. Ouvrez Sigilbox sur un téléphone ou un ordinateur pour autoriser ou refuser les confirmations. Les codes fonctionnent toujours ici.';

  @override
  String get stcNothingIsWaiting => 'Rien n\'attend.';

  @override
  String get stcRefresh => 'Actualiser';

  @override
  String get stqApproveASignIn => 'Approuver une connexion';

  @override
  String get stqScanQr => 'Scanner un QR';

  @override
  String get stqLookUpSignIn => 'Rechercher une connexion';

  @override
  String get stqApproveAnother => 'En approuver une autre';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'Le navigateur ne peut pas contacter Steam. Ouvrez Sigilbox sur un téléphone ou un ordinateur pour approuver une connexion par QR. Les codes fonctionnent toujours ici.';

  @override
  String get stqThisNetworkHasSignedIn => 'Ce réseau s\'est déjà connecté.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Autorisez ou refusez ce que Steam attend pour $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Scannez le code QR que Steam affiche sur l\'autre appareil. Cela y connecte $account. Vérifiez le lieu avant d\'autoriser.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Connectez-vous une fois pour que Sigilbox puisse approuver une connexion par QR de $account. Le mot de passe est envoyé à Steam et n\'est pas stocké.';
  }

  @override
  String get synScanTheQrCode => 'Scannez le code QR';

  @override
  String get synPair => 'Associer';

  @override
  String get synSyncNow => 'Synchroniser maintenant';

  @override
  String get synNameForExampleHome => 'Nom, par exemple Maison';

  @override
  String get synPairedTheFirstSyncIs =>
      'Associé. La première synchronisation est en cours.';

  @override
  String get synApply => 'Appliquer';

  @override
  String get synNoPairedDevicesYet => 'Aucun appareil associé pour l\'instant';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Désactive la synchronisation et retire toutes les associations';

  @override
  String get synNumbersMatch => 'Les nombres correspondent';

  @override
  String get synShownToDevicesYouPair =>
      'Montré aux appareils que vous associez';

  @override
  String get synItWillNeedToPair =>
      'Il devra s\'associer à nouveau avant de pouvoir synchroniser.';

  @override
  String get synForgetDevice => 'Oublier l\'appareil ?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'La synchronisation copie tout votre coffre, y compris les jetons de connexion Steam, vers les appareils que vous associez. Elle est chiffrée de bout en bout sur votre réseau local. Il n\'y a ni serveurs ni cloud. Elle ne fonctionne que pendant que l\'app est ouverte et le coffre déverrouillé.';

  @override
  String get synAutoSync => 'Synchronisation automatique';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Tout votre coffre, y compris les jetons de connexion Steam, ira vers les appareils que vous associez. Chiffré de bout en bout sur votre réseau local. Ni serveurs, ni cloud.';

  @override
  String get synSyncIsNotAvailableIn =>
      'La synchronisation n\'est pas disponible dans le navigateur. Utilisez l\'app Android, Linux ou ordinateur.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Ce nombre correspond-il sur les deux appareils ?';

  @override
  String get synSync => 'Synchronisation';

  @override
  String get synWhileAPairedDeviceIs =>
      'Tant qu\'un appareil associé est joignable';

  @override
  String get synRemove => 'Retirer';

  @override
  String get synShowCodeOnThisDevice => 'Afficher le code sur cet appareil';

  @override
  String get synTurnOnSync => 'Activer la synchronisation ?';

  @override
  String get synIgnore => 'Ignorer';

  @override
  String get synConnectByAddress => 'Se connecter par adresse';

  @override
  String get synTurnOffSync => 'Désactiver la synchronisation';

  @override
  String get synShowACodeOrEnter => 'Affichez un code ou saisissez-en un';

  @override
  String get synTrustThisNetwork => 'Faire confiance à ce réseau';

  @override
  String get synForgetAllDevices => 'Oublier tous les appareils';

  @override
  String get synApplyDeletions => 'Appliquer les suppressions ?';

  @override
  String get synNameOrLeaveEmptyTo => 'Nom, ou laissez vide pour ignorer';

  @override
  String get synEnterACode => 'Saisissez un code';

  @override
  String get synForget => 'Oublier';

  @override
  String get synTurnOn => 'Activer';

  @override
  String get synPairADevice => 'Associer un appareil';

  @override
  String get synPairedDevicesAreKept => 'Les appareils associés sont conservés';

  @override
  String get brsForget => 'Oublier';

  @override
  String get brsDoesThisNumberMatchIn =>
      'Ce nombre correspond-il dans l\'extension ?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Associé. Le navigateur peut maintenant demander des codes.';

  @override
  String get brsSixWordsOrAQr => 'Six mots ou un code QR, valable une fois';

  @override
  String get brsRelayAddress => 'Adresse du relais';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Les navigateurs de cet appareil joignent l\'app sur 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Seul le code actuel est envoyé, dans le canal chiffré. Le secret ne quitte jamais le coffre.';

  @override
  String get brsPort => 'Port';

  @override
  String get brsThisHostNameIsShown =>
      'Ce nom d\'hôte est affiché en punycode car il contient des caractères qui peuvent imiter d\'autres lettres. Vérifiez-le attentivement.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'Le pont navigateur nécessite un serveur local, que la version web ne peut pas exécuter. Utilisez l\'app ordinateur ou mobile.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Rien pour l\'instant. Les demandes s\'affichent ici pendant que l\'app tourne.';

  @override
  String get brsBrowserBridge => 'Pont navigateur';

  @override
  String get brsLocal => 'Local';

  @override
  String get brsNoBrowsersPairedYet =>
      'Aucun navigateur associé pour l\'instant';

  @override
  String get brsDecline => 'Refuser';

  @override
  String get brsRelay => 'Relais';

  @override
  String get brsPairingDidNotFinishTry =>
      'L\'association n\'a pas abouti. Réessayez.';

  @override
  String get brsBrowserExtension => 'Extension de navigateur';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Les navigateurs sur vos réseaux de synchronisation de confiance peuvent joindre l\'app. Jamais en cellulaire ou VPN';

  @override
  String get brsPairABrowser => 'Associer un navigateur';

  @override
  String get brsTrustedNetworks => 'Réseaux de confiance';

  @override
  String get synTurnOnSyncAction => 'Activer la synchronisation';

  @override
  String get steamAccountInvalid => 'Le nom de compte n\'est pas valide';

  @override
  String get steamPasswordInvalid => 'Le mot de passe n\'est pas valide';

  @override
  String get steamGuardCodeInvalid => 'Le code Steam Guard n\'est pas valide';

  @override
  String get steamDeviceIdInvalid => 'L\'ID d\'appareil n\'est pas valide';

  @override
  String get steamSmsCodeInvalid => 'Le code SMS n\'est pas valide';

  @override
  String get steamSmsRejected => 'Ce code SMS n\'a pas été accepté';

  @override
  String get steamActivateFailed => 'Steam n\'a pas activé l\'authentificateur';

  @override
  String get steamTimeMissing => 'Steam n\'a pas renvoyé l\'heure';

  @override
  String get steamQrNotSignin => 'Ce code QR n\'est pas une connexion Steam.';

  @override
  String get steamSigninRejected => 'Steam n\'a pas accepté cette connexion.';

  @override
  String get steamConfirmationInvalid => 'La confirmation n\'est pas valide';

  @override
  String get steamSigninNotStarted => 'La connexion n\'a pas commencé';

  @override
  String get steamSharedSecretMissing => 'Le secret partagé est manquant';

  @override
  String get steamIdInvalid => 'Le Steam ID n\'est pas valide';

  @override
  String get steamIdentitySecretMissing => 'Le secret d\'identité est manquant';

  @override
  String get steamTimeInvalid => 'L\'heure n\'est pas valide';

  @override
  String get steamSessionMissing => 'La session Steam est manquante';

  @override
  String get steamKeyRejected => 'Steam a rejeté la clé de connexion';

  @override
  String get steamPasswordTooLong => 'Le mot de passe est trop long';

  @override
  String get steamEncryptionFailed => 'Le chiffrement du mot de passe a échoué';

  @override
  String get steamRefreshFailed => 'Steam n\'a pas renouvelé la session';

  @override
  String get steamQrRejected => 'Steam a rejeté ce QR de connexion.';

  @override
  String get steamResponseRejected => 'La réponse de Steam a été rejetée';

  @override
  String get steamAuthResponseRejected =>
      'La réponse de l\'authentificateur Steam a été rejetée';

  @override
  String get steamSigninAgain =>
      'Reconnectez-vous pour charger les confirmations.';

  @override
  String get steamSigninUnfinished => 'Steam n\'a pas terminé la connexion';

  @override
  String get steamUnreachable => 'Steam est injoignable';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam a rejeté la demande ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'Steam a déjà un authentificateur sur ce compte. Retirez-le ou terminez son code SMS, puis réessayez.';

  @override
  String get steamAskedAgain =>
      'Steam a demandé un autre code d\'authentificateur. Réessayez le code SMS.';

  @override
  String get steamDidNotAdd =>
      'Steam n\'a pas ajouté l\'authentificateur. Retirez l\'ancien ou terminez son code SMS, puis réessayez.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam n\'a pas terminé la connexion. Approuvez-la dans l\'app Steam ou réessayez.';

  @override
  String get steamNoConfirmations =>
      'Steam n\'a pas renvoyé de confirmations. Reconnectez-vous.';

  @override
  String get steamRateLimitSetup =>
      'Steam limite la configuration de l\'authentificateur. Patientez et réessayez.';

  @override
  String get steamRateLimitApproval =>
      'Steam limite l\'approbation des connexions. Patientez et réessayez.';

  @override
  String get steamQrExpired =>
      'Ce QR de connexion a expiré. Actualisez-le sur l\'autre appareil et scannez-le à nouveau.';

  @override
  String get steamSessionExpiredSms =>
      'La session Steam a expiré. Reconnectez-vous, puis terminez le code SMS.';

  @override
  String get steamSessionExpiredQr =>
      'La session Steam a expiré. Reconnectez-vous, puis scannez le code QR.';

  @override
  String get steamRequestUnfinished =>
      'Steam n\'a pas pu terminer cette demande';

  @override
  String get steamAuthRejected =>
      'Steam a rejeté la demande d\'authentificateur';

  @override
  String get steamCodeMismatch =>
      'Le code d\'authentificateur ne correspond pas. Réessayez.';

  @override
  String get steamAllowFailed => 'Steam n\'a pas autorisé la confirmation';

  @override
  String get steamDenyFailed => 'Steam n\'a pas refusé la confirmation';

  @override
  String get steamSigninRejectedGeneric => 'Steam a rejeté la connexion';

  @override
  String get steamAddressRejected => 'L\'adresse Steam a été rejetée';

  @override
  String get steamRedirectRejected => 'Steam a redirigé hors de la demande';

  @override
  String get steamNativeOnly =>
      'L\'enregistrement Steam, les confirmations et la connexion par QR fonctionnent dans les apps téléphone et ordinateur';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge =>
      'La réponse de Steam était trop volumineuse';

  @override
  String get steamUnreachableGeneric => 'Steam est injoignable';

  @override
  String get steamAccountGone => 'Ce compte Steam n\'est plus dans le coffre';

  @override
  String get syncErrNotEnabled => 'La synchronisation est désactivée';

  @override
  String get syncErrLocked => 'Déverrouillez le coffre pour synchroniser';

  @override
  String get syncErrNoNetwork => 'Aucun réseau disponible';

  @override
  String get syncErrNetworkNotAllowed =>
      'Ce réseau n\'est pas de confiance pour la synchronisation';

  @override
  String get syncErrPeerNotFound => 'L\'autre appareil n\'a pas été trouvé';

  @override
  String get syncErrPeerUnreachable => 'L\'autre appareil est injoignable';

  @override
  String get syncErrAuthFailed => 'L\'autre appareil n\'a pas pu être vérifié';

  @override
  String get syncErrVersionMismatch =>
      'L\'autre appareil utilise une version incompatible';

  @override
  String get syncErrTimeout => 'La synchronisation a expiré';

  @override
  String get syncErrTooLarge =>
      'Les données de synchronisation étaient trop volumineuses';

  @override
  String get syncErrMergeNeedsConfirm =>
      'La synchronisation veut supprimer de nombreux comptes';

  @override
  String get syncErrPairingExpired => 'Le code d\'association a expiré';

  @override
  String get syncErrPairingFailed => 'Le code d\'association ne correspond pas';

  @override
  String get syncErrCancelled => 'La synchronisation a été annulée';

  @override
  String get syncErrInternal => 'La synchronisation a échoué';

  @override
  String get syncHintNetworkNotAllowed =>
      'Faites confiance à ce réseau ci-dessous, ou connectez-vous à un réseau de confiance';

  @override
  String get syncHintNoNetwork => 'Rejoignez un réseau wifi ou ethernet';

  @override
  String get syncPaused => 'En pause';

  @override
  String get syncFailed => 'Synchronisation échouée';

  @override
  String syncLastSync(String time) {
    return 'Dernière synchronisation : $time';
  }

  @override
  String get syncNoSyncYet => 'Pas encore synchronisé';

  @override
  String get comfortAsk => 'Demander à chaque fois';

  @override
  String get comfortActive => 'Seulement quand Sigilbox est ouvert et actif';

  @override
  String get comfortUnlocked => 'Chaque fois que le coffre est déverrouillé';

  @override
  String get comfortAskSub =>
      'Chaque demande de code affiche une invite d\'approbation ici';

  @override
  String get comfortActiveSub =>
      'Les sites liés sont servis automatiquement tant que l\'app est au premier plan';

  @override
  String get comfortUnlockedSub =>
      'Les sites liés sont servis même en arrière-plan. N\'utilisez cela que pour un navigateur en qui vous avez pleinement confiance';

  @override
  String get brAuditCodeServed => 'code servi';

  @override
  String get brAuditLinkDenied => 'liaison refusée';

  @override
  String get brAuditLinked => 'lié';

  @override
  String get brAuditDeniedLocked => 'refusé, coffre verrouillé';

  @override
  String get brAuditDeniedDeclined => 'refusé, rejeté';

  @override
  String get brAuditDeniedInactive => 'refusé, inactif';

  @override
  String get brAuditDeniedUnlinked => 'refusé, site non lié';

  @override
  String get brAuditDeniedRate => 'refusé, limite de débit';

  @override
  String get brAuditDeniedUnsupported => 'refusé, non pris en charge';

  @override
  String wordNumber(int n) {
    return 'mot $n';
  }

  @override
  String pairingWith(String name) {
    return 'avec $name';
  }

  @override
  String promptAccount(String label) {
    return 'Compte : $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser veut lier ce compte à :';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser demande le code actuel pour :';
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
    return 'Le port $port n\'est pas disponible sur cet appareil';
  }

  @override
  String get brLanBindFailed =>
      'L\'écouteur LAN n\'a pas pu se lier sur ce réseau';

  @override
  String get disguiseSearchEvents => 'Rechercher des événements';

  @override
  String get stfAccountNameLabel => 'Nom du compte';

  @override
  String get synDeviceName => 'Nom de l\'appareil';

  @override
  String get synTrustNetworkAutoSync =>
      'Faire confiance à ce réseau pour la synchronisation automatique ?';

  @override
  String get brTurnOnBridge => 'Activer le pont navigateur ?';

  @override
  String get brRelayAddress => 'Adresse du relais';

  @override
  String get brPairedBrowsers => 'Navigateurs associés';

  @override
  String get brRecentRequests => 'Demandes récentes';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Dernière synchronisation : $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ajoutés',
      one: '# ajouté',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# mis à jour',
      one: '# mis à jour',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# supprimés',
      one: '# supprimé',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Aucun changement';

  @override
  String get synJustNow => 'À l\'instant';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a # min',
      one: 'il y a # min',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a # h',
      one: 'il y a # h',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a # j',
      one: 'il y a # j',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L\'autre appareil a supprimé # comptes. Appliquez les mêmes suppressions ici ou ignorez-les.',
      one: 'L\'autre appareil a supprimé # compte. Appliquez les mêmes suppressions ici ou ignorez-les.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Appareils associés';

  @override
  String get synAllowedNetworks => 'Réseaux autorisés';

  @override
  String get synNetworkAlreadyTrusted => 'Ce réseau est déjà approuvé';

  @override
  String get synAutoSyncOnlyTrusted =>
      'La synchronisation automatique ne fonctionne que sur les réseaux approuvés';

  @override
  String get synOnlyWifiEthernet =>
      'Disponible uniquement en wifi ou ethernet, jamais en cellulaire ou VPN';

  @override
  String get synNetworkFallback => 'Réseau';

  @override
  String get synCurrentNetwork => 'Réseau actuel';

  @override
  String get synTrusted => 'Approuvé';

  @override
  String get synTurnOffHeader => 'Désactiver';

  @override
  String get synReady => 'Prêt';

  @override
  String get synLookingForOther => 'Recherche de l\'autre appareil';

  @override
  String get synSyncingState => 'Synchronisation';

  @override
  String get synOnTrustedNetwork => 'Sur un réseau approuvé';

  @override
  String get synPairingWorksNoTrust =>
      'L\'association fonctionne sur ce réseau. La synchronisation automatique exige l\'approbation.';

  @override
  String get synBothDevicesOpen =>
      'Les deux appareils doivent être ouverts, déverrouillés et sur le même réseau';

  @override
  String get synRemoveTrustedNetworkQ => 'Retirer le réseau approuvé ?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'La synchronisation automatique ne fonctionnera plus sur ce réseau.';

  @override
  String get synForgetAllDevicesQ => 'Oublier tous les appareils ?';

  @override
  String get synTurnOffSyncQ => 'Désactiver la synchronisation ?';

  @override
  String get synEveryPairingRemoved =>
      'Toutes les associations sont supprimées. Les appareils devront être associés de nouveau.';

  @override
  String get synSyncStopsPairingsKept =>
      'La synchronisation s\'arrête. Les associations sont conservées pour la prochaine fois.';

  @override
  String get synForgetAll => 'Tout oublier';

  @override
  String get synTurnOffAction => 'Désactiver';

  @override
  String get synWordsDoNotMatch =>
      'Ces mots ne correspondent à aucun code d\'association';

  @override
  String get synEnterAllSixWords =>
      'Saisissez les six mots séparés par des espaces';

  @override
  String get synShowPairingCode => 'Afficher le code d\'association';

  @override
  String get synEnterPairingCode => 'Saisir le code d\'association';

  @override
  String get synOrTypeSixWords =>
      'Ou saisissez les six mots séparés par des espaces';

  @override
  String get synHostPortExample => 'hôte:port, par exemple 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Expire dans $seconds s. Le code ne fonctionne qu\'une fois.';
  }

  @override
  String get brTurnOnBody =>
      'Une extension de navigateur associée peut alors demander à cette app les codes des comptes que vous liez à un site web. Seul un code pour un site lié quitte l\'app, vers un navigateur que vous avez associé, dans un canal chiffré. Rien d\'autre n\'est partagé.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'Quand $name peut-il obtenir des codes ?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return 'Oublier $name ?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'Le navigateur est dissocié immédiatement et devra être associé de nouveau pour demander des codes.';

  @override
  String get brBridgeIntroBody =>
      'L\'extension de navigateur Sigilbox peut demander à cette app le code actuel d\'un compte que vous avez lié à un site web. Seul un code pour un site lié quitte l\'app, uniquement vers un navigateur que vous avez associé, dans un canal chiffré. Les secrets, les comptes et les sites web ne sont jamais envoyés.';

  @override
  String get brRelaySetAddressFirst =>
      'Via un serveur relais que vous hébergez. Configurez d\'abord l\'adresse';

  @override
  String brThroughRelayUrl(String url) {
    return 'Via $url';
  }

  @override
  String get brNotSet => 'Non défini';

  @override
  String brEnterInExtension(int seconds) {
    return 'Saisissez-les dans l\'extension. Expire dans $seconds s. Le code ne fonctionne qu\'une fois.';
  }

  @override
  String get brLinkWebsiteQ => 'Lier un site web ?';

  @override
  String get brSendCodeQ => 'Envoyer un code ?';

  @override
  String get brLinkAction => 'Lier';

  @override
  String get brSendOnce => 'Envoyer une fois';

  @override
  String get brPortHint => '1024 à 65535, 47892 par défaut';

  @override
  String get setNewPin => 'Nouveau PIN';

  @override
  String get setRemovePassphraseBody =>
      'Le coffre n\'aura plus besoin d\'une phrase secrète sur cet appareil. Quiconque peut ouvrir le stockage de l\'app pourrait ouvrir le coffre.';

  @override
  String get setRemoveHardwareBody =>
      'La clé matérielle ne protégera plus ce coffre. Seule la phrase secrète sera nécessaire.';

  @override
  String get setRemoveDuressBody =>
      'Le PIN de contrainte cessera de fonctionner. Cela ne supprime pas le coffre.';

  @override
  String get setupPinWeakBody =>
      'Quiconque copie le fichier du coffre peut deviner un PIN rapidement. Un mot de passe ou une clé matérielle est bien plus solide.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# comptes prêts à importer',
      one: '# compte prêt à importer',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Se connecter à Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Code Steam Guard';

  @override
  String get stfWaitingForSteam => 'En attente de Steam';

  @override
  String get stfConfirmBySms => 'Confirmer par SMS';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard est activé';

  @override
  String get stfWebCannotCall =>
      'Le navigateur ne peut pas joindre Steam. Utilisez l\'app mobile ou de bureau pour activer Steam Guard et autoriser les confirmations. Les codes déjà dans le coffre fonctionnent toujours ici.';

  @override
  String get stfMoveSteamGuardBody =>
      'Cela déplace Steam Guard sur cet appareil. Steam peut demander un code reçu par e-mail, un code de l\'authentificateur actuel ou une approbation dans l\'app Steam. Le mot de passe est envoyé à Steam et n\'est pas conservé.';

  @override
  String get stfSignInLoadBody =>
      'Connectez-vous pour charger les confirmations de ce compte. Le mot de passe est envoyé à Steam et n\'est pas conservé.';

  @override
  String get stfHidePassword => 'Masquer le mot de passe';

  @override
  String get stfShowPassword => 'Afficher le mot de passe';

  @override
  String get stfEnterEmailCode =>
      'Saisissez le code que Steam vous a envoyé par e-mail.';

  @override
  String get stfEnterAuthCode =>
      'Saisissez le code de l\'authentificateur actuellement actif.';

  @override
  String get stfWriteRevocation =>
      'Notez le code de révocation avant de saisir le code SMS. Steam l\'utilise si vous perdez cet appareil. L\'authentificateur est déjà enregistré dans le coffre.';

  @override
  String get stfSmsCode => 'Code SMS';

  @override
  String get stfSteamNoCode => 'Steam n\'a pas renvoyé de code';

  @override
  String get stfSetupGone =>
      'La configuration Steam n\'est plus dans le coffre';

  @override
  String get stcCannotConfirmYet =>
      'Ce compte peut générer des codes, mais ne peut pas encore confirmer les échanges. Activez Steam Guard ou importez un maFile qui inclut l\'identity secret et le device id.';

  @override
  String get stcConfirmationsForGuard =>
      'Les confirmations concernent les comptes Steam Guard.';

  @override
  String get stcSignInOnceConfirmations =>
      'Connectez-vous une fois pour que Sigilbox puisse demander à Steam ce qui est en attente. La session reste dans le coffre.';

  @override
  String get stqSignInOnceApprove =>
      'Connectez-vous une fois pour que Sigilbox puisse approuver cette connexion.';

  @override
  String get stqSharedSecretMissing => 'Le shared secret est manquant';

  @override
  String get stqSignInLink => 'Lien de connexion';

  @override
  String get stqCanFinish =>
      'Steam peut terminer la connexion sur cet appareil.';

  @override
  String get stqDenied => 'Cette connexion a été refusée.';

  @override
  String get stqLocationMismatch =>
      'Le lieu de connexion ne correspond pas à cet appareil.';

  @override
  String get stqManyAttempts =>
      'Steam a vu beaucoup de tentatives de connexion sur cette demande.';

  @override
  String get stqNetworkNew => 'Ce réseau ne s\'est jamais connecté auparavant.';

  @override
  String get stqSteamSignIn => 'Connexion Steam';

  @override
  String get stqSteamClient => 'Client Steam';

  @override
  String get stqMobileApp => 'App mobile';

  @override
  String get stqUnknownDevice => 'Appareil inconnu';

  @override
  String get bioUnlockSigilbox => 'Déverrouiller Sigilbox';
}
