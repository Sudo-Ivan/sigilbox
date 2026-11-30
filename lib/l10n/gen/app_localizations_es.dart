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
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get back => 'Atrás';

  @override
  String get next => 'Siguiente';

  @override
  String get password => 'Contraseña';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get close => 'Cerrar';

  @override
  String get done => 'Listo';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Escribe tu frase de contraseña';

  @override
  String get useBiometrics => 'Usar biometría';

  @override
  String get useBiometricsUnlock => 'Usa biometría para desbloquear';

  @override
  String get biometricsLockedOut =>
      'La biometría está bloqueada. Usa tu frase de contraseña o inténtalo más tarde';

  @override
  String get biometricsFailed => 'La biometría no desbloqueó la bóveda';

  @override
  String get hardwareKeyRequired => 'Se requiere la llave física';

  @override
  String get hardwareKeyNotRead => 'No se pudo leer la llave física';

  @override
  String get hardwareKeyTouch => 'Toca la llave física';

  @override
  String get enterPasswordThenKey =>
      'Escribe la contraseña y luego toca la llave física';

  @override
  String get enterPinThenKey => 'Escribe el PIN y luego toca la llave física';

  @override
  String get deviceCannotReadKey =>
      'Este dispositivo no puede leer la llave física';

  @override
  String get hardwareKeyTransportHint =>
      'USB en Linux y Android. NFC en Android y iOS.';

  @override
  String get passphraseMismatch => 'La frase de contraseña no coincide';

  @override
  String get pinPadHint => 'Escribe tu PIN';

  @override
  String get setupWelcomeTitle => 'La bóveda está sellada';

  @override
  String get setupChooseLock => 'Elige un bloqueo';

  @override
  String get setupSetLock => 'Establece un bloqueo';

  @override
  String get setupChoosePin => 'Elige un PIN';

  @override
  String get setupEnterPinAgain => 'Escribe el PIN otra vez';

  @override
  String get setupConfirmPassword => 'Confirmar contraseña';

  @override
  String get setupCreateVault => 'Crear bóveda';

  @override
  String get setupPinsMismatch => 'Los PIN no coinciden';

  @override
  String get setupPasswordsMismatch => 'Las contraseñas no coinciden';

  @override
  String get setupPinLength => 'El PIN debe tener de 6 a 12 dígitos';

  @override
  String get setupAddAccount => 'Añade una cuenta a tu manera';

  @override
  String get setupCodesStayHere => 'Los códigos se quedan aquí';

  @override
  String get setupImportBackup => 'Importar una copia de seguridad o un export';

  @override
  String get setupSkipForNow => 'Omitir por ahora';

  @override
  String get setupStartAgain => 'Volver a empezar';

  @override
  String get importAccountsTitle => 'Importar cuentas';

  @override
  String get importAccountsBody =>
      'Añádelas a la bóveda o reemplaza todas las cuentas guardadas.';

  @override
  String get importFinished => 'Importación terminada.';

  @override
  String get importFileUnreadable => 'No se pudo leer ese archivo';

  @override
  String get backupPassword => 'Contraseña de la copia de seguridad';

  @override
  String get chooseFile => 'Elegir archivo';

  @override
  String get continueButton => 'Continuar';

  @override
  String get replace => 'Reemplazar';

  @override
  String get supportedFormats => 'Formatos compatibles';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# cuentas importadas.',
      one: '# cuenta importada.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# entradas se omitieron.',
      one: '# entrada se omitió.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'Escanear QR';

  @override
  String get cameraUnavailable =>
      'La cámara no está disponible. Pega el enlace en su lugar.';

  @override
  String get shareQrTitle => 'Compartir como QR';

  @override
  String get shareQrWarning =>
      'Cualquiera que lo escanee puede generar tus códigos. Muéstralo solo a un dispositivo tuyo.';

  @override
  String get accountGone => 'Esa cuenta ya no existe';

  @override
  String get vaultOpenError => 'No se pudo abrir la bóveda';

  @override
  String get startFreshTitle => '¿Empezar de cero?';

  @override
  String get startFresh => 'Empezar de cero';

  @override
  String get startFreshDelete => 'Borrar y empezar de cero';

  @override
  String get startFreshFromBackup => 'Restaurar desde una copia de seguridad';

  @override
  String get addAccountTitle => 'Añadir cuenta';

  @override
  String get addScanQr => 'Escanear QR';

  @override
  String get addScanQrHint => 'Apunta la cámara a un código de configuración';

  @override
  String get addManual => 'Escribir manualmente';

  @override
  String get addManualHint => 'Escribe el secreto y los datos tú mismo';

  @override
  String get addImportFile => 'Importar un archivo';

  @override
  String get addImportFileHint => 'Trae cuentas desde otra app';

  @override
  String get addImportImage => 'Importar una imagen QR';

  @override
  String get addImportImageHint =>
      'Lee códigos de configuración desde una captura o foto';

  @override
  String get addPasteLink => 'Pegar un enlace';

  @override
  String get addPasteLinkHint => 'Usa un enlace otpauth del portapapeles';

  @override
  String get addSteam => 'Configurar Steam Guard';

  @override
  String get addSteamHint => 'Traslada un autenticador de Steam aquí';

  @override
  String get vaultBrokenBody =>
      'El archivo de bóveda dañado se borra para siempre. Lo que solo estuviera en él no se puede recuperar.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Se cierra en # segundos',
      one: 'Se cierra en # segundo',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'enlace otpauth';

  @override
  String get biometricInvalidated =>
      'La biometría cambió en este dispositivo. Desbloquea con tu frase de contraseña y vuelve a activar el desbloqueo biométrico';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Inténtalo en # segundos',
      one: 'Inténtalo en # segundo',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Conecta la llave a un dispositivo Linux o Android, o acércala a un teléfono Android o iOS.';

  @override
  String get importPickFileBody =>
      'Elige un archivo exportado de otra app. Los archivos cifrados piden su contraseña de copia de seguridad. Las copias de bóveda de Sigilbox se abren con la frase de contraseña vigente cuando se escribieron.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Escribe la contraseña de la copia de seguridad de $app';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# cuentas',
      one: '# cuenta',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Añadir';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importación terminada. # entradas se omitieron.',
      one: 'Importación terminada. # entrada se omitió.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Idioma del sistema';

  @override
  String get setupPinExplain =>
      'Un PIN tiene de 6 a 12 dígitos. Una contraseña tiene al menos 8 caracteres. Puedes omitirlo en un teléfono o escritorio. Una bóveda de navegador siempre necesita frase de contraseña.';

  @override
  String get setupRestoreExplain =>
      'Importa una copia de seguridad o un archivo semilla y elige un bloqueo nuevo. Este dispositivo ya no tiene una bóveda legible.';

  @override
  String get setupAddExplain =>
      'Escanea un código QR, pega un enlace otpauth, escribe un secreto, importa una copia de seguridad o registra Steam Guard en la app de teléfono o escritorio.';

  @override
  String get setupVaultExplain =>
      'Los secretos están en una bóveda AES-256-GCM. Un PIN o contraseña envuelve la llave con Argon2id, y también se puede exigir una YubiKey. Android bloquea capturas de pantalla y los códigos copiados pueden borrarse solos.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox genera códigos TOTP, HOTP y Steam Guard en este dispositivo. Los códigos se quedan aquí. El registro de Steam, las confirmaciones y el inicio de sesión con QR contactan a Steam solo cuando tú lo inicias.';

  @override
  String get vaultEmptyTitle => 'Aún no hay cuentas';

  @override
  String get vaultEmptyBody => 'Añade una cuenta TOTP, HOTP o Steam Guard.';

  @override
  String get vaultNoMatch => 'Nada coincide';

  @override
  String get vaultNoMatchHint => 'Prueba otra búsqueda o grupo.';

  @override
  String get vaultAllAccounts => 'Todas las cuentas';

  @override
  String get vaultFavorites => 'Favoritas';

  @override
  String get vaultGroups => 'Grupos';

  @override
  String get search => 'Buscar';

  @override
  String get searchShortcut => 'Buscar (Ctrl+F)';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get settings => 'Ajustes';

  @override
  String get sync => 'Sincronizar';

  @override
  String get import => 'Importar';

  @override
  String get lock => 'Bloquear';

  @override
  String get lockShortcut => 'Bloquear (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Añadir cuenta (Ctrl+N)';

  @override
  String get lockNeedsPin =>
      'El bloqueo está disponible después de establecer un PIN';

  @override
  String get moreActions => 'Más acciones';

  @override
  String get edit => 'Editar';

  @override
  String get shareAccount => 'Compartir esta cuenta';

  @override
  String get showQrCode => 'Mostrar código QR';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountBody => 'Esto quita el secreto de la bóveda.';

  @override
  String get shareQrBody =>
      'El código QR lleva el secreto de la cuenta. Cualquiera que lo escanee puede generar tus códigos.';

  @override
  String get pinToTop => 'Fijar arriba';

  @override
  String get unpin => 'Desfijar';

  @override
  String get nextCode => 'Siguiente código';

  @override
  String get confirmations => 'Confirmaciones';

  @override
  String get approveSignIn => 'Aprobar un inicio de sesión';

  @override
  String get finishSteamSetup => 'Terminar configuración de Steam';

  @override
  String get signInWithQr => 'Iniciar sesión con QR';

  @override
  String get linkedWebsites => 'Sitios web vinculados';

  @override
  String get confirmPassphrase => 'Confirmar frase de contraseña';

  @override
  String get passphrase => 'Frase de contraseña';

  @override
  String get retry => 'Reintentar';

  @override
  String backupFailing(String error) {
    return 'Las copias de seguridad automáticas fallan. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Un navegador vinculado puede pedir el código de esta cuenta en:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'el código expira en # segundos',
      one: 'el código expira en # segundo',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Activado';

  @override
  String get off => 'Desactivado';

  @override
  String get chooseIcon => 'Elegir un icono';

  @override
  String get searchIcons => 'Buscar iconos';

  @override
  String get iconAuto => 'Auto';

  @override
  String get iconLetter => 'Letra';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# segundos',
      one: '# segundo',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# minutos',
      one: '# minuto',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'Inmediatamente';

  @override
  String get autoLockNever => 'Nunca';

  @override
  String get sortIssuer => 'Emisor';

  @override
  String get sortAccountName => 'Nombre de cuenta';

  @override
  String get sortManual => 'Manual';

  @override
  String get launcherCalculator => 'Calculadora';

  @override
  String get launcherCalendar => 'Calendario';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get secDisplay => 'Pantalla';

  @override
  String get secSecurity => 'Seguridad';

  @override
  String get secBackup => 'Copias de seguridad e importación';

  @override
  String get secSync => 'Sincronización';

  @override
  String get secBrowser => 'Extensión de navegador';

  @override
  String get secAbout => 'Acerca de';

  @override
  String get appearanceTile => 'Apariencia';

  @override
  String get appearanceSubtitle => 'Tema, acento, fuentes y tamaños';

  @override
  String get sortTile => 'Orden';

  @override
  String get hideCodesTile => 'Ocultar códigos hasta tocar';

  @override
  String get keepAwakeTile => 'Mantener la pantalla encendida';

  @override
  String get vaultPassphrase => 'Frase de contraseña de la bóveda';

  @override
  String get passphraseType => 'Tipo de frase de contraseña';

  @override
  String get changePassphrase => 'Cambiar frase de contraseña';

  @override
  String get removePassphrase => 'Quitar frase de contraseña';

  @override
  String get passphraseUpdated => 'Frase de contraseña actualizada';

  @override
  String get passphraseRemoved => 'Frase de contraseña eliminada';

  @override
  String get currentPassphrase => 'Frase de contraseña actual';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get atLeast8 => 'Al menos 8 caracteres';

  @override
  String get pinDigits => 'De 4 a 12 dígitos';

  @override
  String get pinWeakWarning =>
      'Un PIN puede ser adivinado rápido por cualquiera que copie el archivo de la bóveda. Una contraseña o una llave física es mucho más fuerte.';

  @override
  String get passwordsMismatch => 'Las contraseñas no coinciden';

  @override
  String get entriesMismatch => 'Las entradas no coinciden';

  @override
  String get confirmMismatch => 'La confirmación no coincide';

  @override
  String get repeat => 'Repetir';

  @override
  String get current => 'Actual';

  @override
  String get autoLockTile => 'Bloqueo automático';

  @override
  String get biometricUnlock => 'Desbloqueo biométrico';

  @override
  String get biometricSubtitle =>
      'Desbloquea con tu huella o cara. La llave queda en el Android Keystore';

  @override
  String get biometricStoreKey =>
      'Guarda una llave de la bóveda en almacenamiento seguro';

  @override
  String get biometricHardwareConflict =>
      'Desactiva la llave física antes de usar biometría';

  @override
  String get noBiometrics => 'No hay biometría en este dispositivo';

  @override
  String get hardwareKeyEnroll => 'Registrar una llave física';

  @override
  String get hardwareKeyEnrolled => 'Llave física registrada';

  @override
  String get hardwareKeyRemoved => 'Llave física eliminada';

  @override
  String get hardwareKeyRemove => 'Quitar llave física';

  @override
  String get hardwareKeyReplace => 'Reemplazar llave física';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 en el slot 2, por USB o NFC, además del PIN o la contraseña';

  @override
  String get hardwareKeyTransport =>
      'USB en Linux y Android. NFC en Android y iOS';

  @override
  String get blockScreenshots => 'Bloquear capturas de pantalla';

  @override
  String get blockScreenshotsAndroid =>
      'Android bloquea capturas y grabación de pantalla';

  @override
  String get blockScreenshotsOther =>
      'Solo Android. Otras plataformas tapan los códigos en el selector de apps';

  @override
  String get clipboardTile => 'Vaciar portapapeles';

  @override
  String get clipboardSection => 'Portapapeles';

  @override
  String get duressPin => 'PIN de coacción';

  @override
  String get duressPinSet => 'Establecer PIN de coacción';

  @override
  String get duressPinChange => 'Cambiar PIN de coacción';

  @override
  String get duressPinRemove => 'Quitar PIN de coacción';

  @override
  String get duressPinSaved => 'PIN de coacción guardado';

  @override
  String get duressPinWipes => 'El PIN de coacción borra la bóveda';

  @override
  String get duressScreen => 'Pantalla de coacción';

  @override
  String get duressKeepDisguise =>
      'El disfraz se mantiene. Restaura solo desde una copia de seguridad';

  @override
  String get disguiseTile => 'Disfraz';

  @override
  String get disguiseSubtitle => 'Abre el disfraz y no muestra códigos';

  @override
  String get launcherIcon => 'Icono de inicio';

  @override
  String launcherAppliedNote(String label) {
    return '$label. La pantalla de inicio puede tardar un momento en actualizarse';
  }

  @override
  String get needsPinFirst => 'Establece primero un PIN o una contraseña';

  @override
  String get lockTile => 'Bloqueo';

  @override
  String get processSandbox => 'Sandbox de procesos';

  @override
  String get autoBackups => 'Copias de seguridad automáticas';

  @override
  String get backupCopyNote =>
      'Copias de la bóveda cifrada, protegidas por tu frase de contraseña';

  @override
  String get backupNoPassphraseNote =>
      'Las copias replican la bóveda cifrada, así que solo se leen con una frase de contraseña. Esta bóveda no tiene ninguna.';

  @override
  String get backupNeedFolder =>
      'Las copias automáticas necesitan una carpeta en la que la app pueda escribir. Usa Exportar en esta plataforma.';

  @override
  String get backupNow => 'Copiar ahora';

  @override
  String get backupSaved => 'Copia guardada';

  @override
  String get backupVerified => 'Copia escrita y verificada';

  @override
  String get backupFolderHint =>
      'Elige una carpeta dentro de Documentos, Descargas o Escritorio por el sandbox';

  @override
  String get folderBad => 'No se pudo usar esa carpeta';

  @override
  String get folderTile => 'Carpeta';

  @override
  String get frequencyTile => 'Frecuencia';

  @override
  String get freqAfterChange => 'Tras cada cambio';

  @override
  String get freqDaily => 'A diario';

  @override
  String get freqWeekly => 'Semanalmente';

  @override
  String get backupsToKeep => 'Copias que conservar';

  @override
  String get lastBackup => 'Última copia';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Aún no hay copias';

  @override
  String get notChosen => 'Sin elegir';

  @override
  String get exportEncrypted => 'Exportar copia cifrada';

  @override
  String get exportSeed => 'Exportar archivo semilla';

  @override
  String get seedSavedNote => 'Archivo semilla guardado. No está cifrado';

  @override
  String get exportCancelled => 'Exportación cancelada';

  @override
  String get confirmExportTitle => 'Confirmar exportación';

  @override
  String get confirmEraseTitle => 'Confirmar borrado';

  @override
  String get confirmWipeTitle => 'Confirmar eliminación total';

  @override
  String get typeExport => 'Escribe EXPORT';

  @override
  String get typeErase => 'Escribe ERASE';

  @override
  String get typeWipe => 'Escribe WIPE';

  @override
  String get wipeNotEnabled => 'La eliminación total no estaba activada';

  @override
  String get notEncryptedConfirm => 'Sin cifrar. Confirma antes de guardar';

  @override
  String get eraseVault => 'Borrar bóveda';

  @override
  String get eraseVaultSubtitle =>
      'Elimina todas las cuentas y muestra la configuración de nuevo';

  @override
  String get eraseConfirmBody =>
      'Esto elimina todas las cuentas de este dispositivo. Las copias de seguridad que ya guardaste no se borran. No hay vuelta atrás.';

  @override
  String get erase => 'Borrar';

  @override
  String get importTile => 'Importar';

  @override
  String get syncOff => 'Desactivado. Vincula dispositivos en tu red local';

  @override
  String get syncOn => 'Activado. Los dispositivos se vinculan en tu red local';

  @override
  String get bridgeTile => 'Puente de navegador';

  @override
  String get bridgeOff =>
      'Desactivado. Permite que un navegador vinculado pida códigos';

  @override
  String get bridgeOn =>
      'Activado. Los navegadores vinculados pueden pedir códigos de sitios vinculados';

  @override
  String get steamAlerts => 'Alertas de confirmaciones de Steam';

  @override
  String get steamAlertsSubtitle =>
      'Avisa mientras la bóveda está desbloqueada. Las comprobaciones paran al bloquearse.';

  @override
  String get needsAttention => 'Necesita tu atención';

  @override
  String get checking => 'Comprobando';

  @override
  String get livePreviewNote =>
      'Vista previa en vivo, se aplica en todas partes';

  @override
  String aboutVersion(String version) {
    return 'Versión $version. Apache License 2.0. Los códigos se generan en el dispositivo.';
  }

  @override
  String get noneSet => 'Nada establecido';

  @override
  String get notAvailableBrowser => 'No disponible en el navegador';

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
  String get enrollHardwareKeyTitle => 'Registrar llave física';

  @override
  String get whileAppOpen => 'Mientras Sigilbox está abierto';

  @override
  String get themeSigilDark => 'Sigil oscuro';

  @override
  String get themeAmoled => 'Negro amoled';

  @override
  String get themePaperLight => 'Papel claro';

  @override
  String get themeDusk => 'Atardecer';

  @override
  String get themeContrast => 'Alto contraste';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get accentCopper => 'Cobre';

  @override
  String get accentAmber => 'Ámbar';

  @override
  String get accentRose => 'Rosa';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentIndigo => 'Índigo';

  @override
  String get accentAzure => 'Azur';

  @override
  String get accentTeal => 'Verde azulado';

  @override
  String get accentGreen => 'Verde';

  @override
  String get accentLime => 'Lima';

  @override
  String get accentGraphite => 'Grafito';

  @override
  String get accentCustom => 'Personalizado';

  @override
  String get fontSameAsInterface => 'Igual que la interfaz';

  @override
  String get densityCompact => 'Compacta';

  @override
  String get densityComfortable => 'Cómoda';

  @override
  String get densitySpacious => 'Espaciosa';

  @override
  String get sizeSmall => 'Pequeño';

  @override
  String get sizeMedium => 'Mediano';

  @override
  String get sizeLarge => 'Grande';

  @override
  String get sizeXlarge => 'Extra grande';

  @override
  String get cornerSharp => 'Aguda';

  @override
  String get cornerRounded => 'Redondeada';

  @override
  String get cornerRound => 'Redonda';

  @override
  String get motionSystem => 'Sistema';

  @override
  String get motionReduce => 'Reducir';

  @override
  String get motionFull => 'Completo';

  @override
  String get appearancePreview => 'Vista previa';

  @override
  String get appearancePreviewNote =>
      'Tus códigos y ajustes usan estos colores y fuentes en todas partes, incluida la pantalla de bloqueo.';

  @override
  String get accentAdjusted => 'Ajustado para legibilidad';

  @override
  String get themeSection => 'Tema';

  @override
  String get accentSection => 'Acento';

  @override
  String get interfaceFont => 'Fuente de interfaz';

  @override
  String get codeFontTile => 'Fuente de códigos';

  @override
  String textSize(int percent) {
    return 'Tamaño de texto $percent%';
  }

  @override
  String get reset => 'Restablecer';

  @override
  String get densityTile => 'Densidad';

  @override
  String get codeSizeTile => 'Tamaño de código';

  @override
  String get cornersTile => 'Esquinas';

  @override
  String get motionTile => 'Animación';

  @override
  String get countdownRings => 'Anillos de cuenta atrás';

  @override
  String get resetAppearance => 'Restablecer apariencia';

  @override
  String get resetAppearanceBody =>
      'Tema, acento, fuentes, tamaños y densidad vuelven a los valores por defecto.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Tema $name';
  }

  @override
  String get formAccount => 'Cuenta';

  @override
  String get formAddWebsite => 'Añadir sitio web';

  @override
  String get formAlgorithm => 'Algoritmo';

  @override
  String get formAlreadyListed => 'Ya está en la lista';

  @override
  String get formMaxWebsites => 'Máximo 5 sitios web por cuenta';

  @override
  String get formCounter => 'Contador';

  @override
  String get formDeviceId => 'ID de dispositivo';

  @override
  String get formDigits => 'Dígitos';

  @override
  String get formEditTitle => 'Editar cuenta';

  @override
  String get formGroup => 'Grupo';

  @override
  String get formWebsitesHint =>
      'Hosts que un navegador vinculado puede usar, como example.com';

  @override
  String get formIdentitySecret => 'Secreto de identidad';

  @override
  String get formIssuer => 'Emisor';

  @override
  String get formDeviceIdHint => 'Parece android: seguido de un UUID';

  @override
  String get formIconHint => 'Se elige por el nombre, o elige una letra';

  @override
  String get formNeededForConfirmations => 'Necesario para confirmaciones';

  @override
  String get formNote => 'Nota';

  @override
  String get formPeriod => 'Periodo';

  @override
  String get formRevocationCode => 'Código de revocación';

  @override
  String get formSecret => 'Secreto';

  @override
  String get formSharedSecret => 'Secreto compartido';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Ese no es un nombre de host válido';

  @override
  String get formType => 'Tipo';

  @override
  String get formWebsites => 'Sitios web';

  @override
  String formAutoService(String service) {
    return 'Auto, $service';
  }

  @override
  String get formAutoLetter => 'Auto, letra';

  @override
  String get iconLetterShort => 'Letra';

  @override
  String get hexColor => 'Color hexadecimal';

  @override
  String get hexColorHint => 'Usa seis dígitos hex, como d7a15e';

  @override
  String get useThisColor => 'Usar este color';

  @override
  String get lightness => 'Luminosidad';

  @override
  String accentSemantics(String label) {
    return 'Acento $label';
  }

  @override
  String get vaultFileUnreadable => 'No se pudo leer el archivo de la bóveda';

  @override
  String get passphraseRequiredBrowser =>
      'Se necesita una frase de contraseña en el navegador';

  @override
  String get vaultCreateFailed => 'No se pudo crear la bóveda';

  @override
  String get fileOpenFailed => 'No se pudo abrir ese archivo';

  @override
  String get fileSaveFailed => 'No se pudo guardar el archivo';

  @override
  String get unlockFirst => 'Desbloquea primero la bóveda';

  @override
  String get setPinOrPasswordFirst =>
      'Establece primero un PIN o una contraseña';

  @override
  String get deviceNoHardwareKey =>
      'Este dispositivo no puede comunicarse con una llave física';

  @override
  String get touchCurrentHardwareKey => 'Toca la llave física actual';

  @override
  String get noHardwareEnrolled => 'No hay ninguna llave física registrada';

  @override
  String get typeEraseConfirm => 'Escribe ERASE para confirmar';

  @override
  String get vaultMissing => 'Falta la bóveda';

  @override
  String get currentPassphraseMismatch =>
      'La frase de contraseña actual no coincide';

  @override
  String get browserVaultNeedsPassphrase =>
      'La bóveda del navegador necesita una frase de contraseña';

  @override
  String get noPassphraseSet => 'No hay frase de contraseña establecida';

  @override
  String get removeHardwareFirst => 'Quita primero la llave física';

  @override
  String get setVaultPinFirst => 'Establece primero un PIN de bóveda';

  @override
  String get duressPinLength =>
      'El PIN de coacción debe tener de 4 a 12 dígitos';

  @override
  String get duressPinDifferent => 'Elige un PIN distinto del PIN de la bóveda';

  @override
  String get duressPinAlreadySet => 'Ese PIN de coacción ya está establecido';

  @override
  String get setPinBeforeDisguise =>
      'Establece un PIN antes de disfrazar la app';

  @override
  String get calculatorNeedsNumericPin =>
      'El disfraz de calculadora necesita un PIN numérico';

  @override
  String get passwordLengthError =>
      'La contraseña debe tener de 8 a 128 caracteres';

  @override
  String get saveFailedKeepsMemory =>
      'No se pudieron guardar tus cambios. Se conservan en memoria hasta que la bóveda pueda escribirse. Inténtalo de nuevo o exporta una copia de seguridad.';

  @override
  String get steamConfirmationTitle => 'Confirmación de Steam';

  @override
  String get browserApprovalAlert => 'Un navegador vinculado pide aprobación';

  @override
  String steamConfirmationWaiting(String who) {
    return 'Hay una confirmación esperando para $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# confirmaciones de Steam esperando.',
      one: '# confirmación de Steam esperando.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'Falta la llave de la bóveda. Importa una copia de seguridad para restaurarla';

  @override
  String get vaultUnreadableRestore =>
      'No se pudo leer el archivo de la bóveda. Importa una copia de seguridad para restaurarlo.';

  @override
  String get backupErrorFolderMissing =>
      'Falta la carpeta de copias de seguridad';

  @override
  String get backupErrorPermission =>
      'La app perdió permiso para escribir en la carpeta de copias';

  @override
  String get backupErrorVerify =>
      'La copia no se pudo verificar tras escribirse';

  @override
  String get backupErrorWrite => 'No se pudo escribir la copia de seguridad';

  @override
  String get importTooMany => 'Ese archivo tiene demasiadas cuentas';

  @override
  String get importUnreadable => 'No se pudo leer ese archivo';

  @override
  String get importFileTooLarge => 'Ese archivo es demasiado grande';

  @override
  String get importNeedsHardwareKey =>
      'Esa copia necesita la llave física con la que se escribió';

  @override
  String get importWrongPassword =>
      'Esa contraseña no abrió la copia de seguridad';

  @override
  String get importFileEmpty => 'Ese archivo está vacío';

  @override
  String get importImageTooLarge => 'Esa imagen es demasiado grande';

  @override
  String get importNoQr => 'No se encontró ningún código QR en esa imagen';

  @override
  String get importQrNotAccount => 'Ese código QR no es un enlace de cuenta';

  @override
  String get importBackupNoAccounts => 'La copia no tiene cuentas';

  @override
  String get importFormatUnsupported =>
      'Ese formato de archivo no es compatible';

  @override
  String get importNoLinks => 'No se encontraron enlaces de cuentas';

  @override
  String get importNoAccounts => 'No se encontraron cuentas';

  @override
  String get importMigrationNoData => 'El enlace de migración no tenía datos';

  @override
  String get importNotOtpauth => 'El enlace no es un enlace otpauth';

  @override
  String get importNoSecret => 'El enlace no tiene secreto';

  @override
  String get importMigrationNoAccounts =>
      'El enlace de migración no tenía cuentas';

  @override
  String get importMigrationNoSecret =>
      'La entrada de migración no tenía secreto';

  @override
  String get importAegisIncomplete => 'Ese archivo de Aegis está incompleto';

  @override
  String get importAegisNoSlot =>
      'Ese archivo de Aegis no tiene slot de contraseña';

  @override
  String get importAegisUnsupported =>
      'Ese archivo de Aegis usa parámetros no compatibles';

  @override
  String get importAegisNoAccounts => 'Ese archivo de Aegis no tiene cuentas';

  @override
  String get importTwofasIncomplete => 'Ese archivo de 2FAS está incompleto';

  @override
  String get importTwofasNoAccounts => 'Ese archivo de 2FAS no tiene cuentas';

  @override
  String get importBitwardenLocked =>
      'Este export de Bitwarden está ligado a su cuenta. Exporta un archivo protegido con contraseña en su lugar';

  @override
  String get importBitwardenUnsupported =>
      'Ese archivo de Bitwarden usa parámetros no compatibles';

  @override
  String get importBitwardenUnknownKdf =>
      'Ese archivo de Bitwarden usa una derivación de llave desconocida';

  @override
  String get importBitwardenIncomplete =>
      'Ese archivo de Bitwarden está incompleto';

  @override
  String get importBitwardenNoCodes =>
      'Ese archivo de Bitwarden no tiene cuentas con códigos';

  @override
  String get importBitwardenEncType =>
      'Ese archivo de Bitwarden usa un tipo de cifrado no compatible';

  @override
  String get importTruncated => 'Ese archivo está truncado';

  @override
  String get importProtonNoAccounts => 'Esa copia de Proton no tiene cuentas';

  @override
  String get importProtonIncomplete => 'Esa copia de Proton está incompleta';

  @override
  String get importProtonVersion =>
      'Esa versión de copia de Proton no es compatible';

  @override
  String get importLinkSkipped => 'Se omitió un enlace que no se pudo leer';

  @override
  String get importFmtSigilbox =>
      'Copias de seguridad y archivos semilla de Sigilbox';

  @override
  String get importFmtAegis => 'Aegis, simple y cifrado';

  @override
  String get importFmtAndotp => 'andOTP, simple y cifrado';

  @override
  String get importFmtTwofas => '2FAS, simple y cifrado';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), simple y cifrado';

  @override
  String get importFmtProton => 'Proton Authenticator, simple y cifrado';

  @override
  String get importFmtBitwarden =>
      'Bitwarden JSON, simple y protegido con contraseña';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Enlaces de migración de Google Authenticator';

  @override
  String get importFmtSteam => 'maFiles de Steam';

  @override
  String get importFmtOtpauth =>
      'Enlaces otpauth y listas de texto simple (ente Auth, WinAuth y otros)';

  @override
  String get importFmtQr =>
      'Imágenes de códigos QR (capturas y fotos de códigos de configuración)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Si Steam te pidió aprobar este inicio de sesión, acéptalo en la app de Steam. Sigilbox espera aquí hasta que Steam responda.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard ahora vive en Sigilbox. El autenticador anterior dejará de generar códigos. Guarda el código de revocación en otro lugar.';

  @override
  String get stfRevocationCode => 'Código de revocación';

  @override
  String get stfRevocationCodeCopied => 'Código de revocación copiado';

  @override
  String get stcConfirmations => 'Confirmaciones';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam aún necesita el código SMS antes de terminar este autenticador. El código de revocación está en la pantalla de configuración.';

  @override
  String get stcFinishSetup => 'Terminar configuración';

  @override
  String get stcSetUpSteamGuard => 'Configurar Steam Guard';

  @override
  String get stcSignIn => 'Iniciar sesión';

  @override
  String get stcSignInAgain => 'Iniciar sesión otra vez';

  @override
  String get stcAllow => 'Permitir';

  @override
  String get stcDeny => 'Denegar';

  @override
  String get stcThatAccountIsNoLonger => 'Esa cuenta ya no está en la bóveda';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'El navegador no puede contactar a Steam. Abre Sigilbox en un teléfono o escritorio para permitir o denegar confirmaciones. Los códigos siguen funcionando aquí.';

  @override
  String get stcNothingIsWaiting => 'Nada está esperando.';

  @override
  String get stcRefresh => 'Actualizar';

  @override
  String get stqApproveASignIn => 'Aprobar un inicio de sesión';

  @override
  String get stqScanQr => 'Escanear QR';

  @override
  String get stqLookUpSignIn => 'Buscar inicio de sesión';

  @override
  String get stqApproveAnother => 'Aprobar otro';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'El navegador no puede contactar a Steam. Abre Sigilbox en un teléfono o escritorio para aprobar un inicio de sesión con QR. Los códigos siguen funcionando aquí.';

  @override
  String get stqThisNetworkHasSignedIn => 'Esta red ha iniciado sesión antes.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Permite o deniega lo que Steam espera para $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Escanea el código QR que Steam muestra en el otro dispositivo. Esto inicia sesión de $account allí. Revisa el lugar antes de permitirlo.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Inicia sesión una vez para que Sigilbox pueda aprobar un inicio con QR de $account. La contraseña se envía a Steam y no se guarda.';
  }

  @override
  String get synScanTheQrCode => 'Escanea el código QR';

  @override
  String get synPair => 'Vincular';

  @override
  String get synSyncNow => 'Sincronizar ahora';

  @override
  String get synNameForExampleHome => 'Nombre, por ejemplo Casa';

  @override
  String get synPairedTheFirstSyncIs =>
      'Vinculado. La primera sincronización está en marcha.';

  @override
  String get synApply => 'Aplicar';

  @override
  String get synNoPairedDevicesYet => 'Aún no hay dispositivos vinculados';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Desactiva la sincronización y elimina todos los vínculos';

  @override
  String get synNumbersMatch => 'Los números coinciden';

  @override
  String get synShownToDevicesYouPair =>
      'Se muestra a los dispositivos que vinculas';

  @override
  String get synItWillNeedToPair =>
      'Tendrá que vincularse de nuevo antes de poder sincronizar.';

  @override
  String get synForgetDevice => '¿Olvidar dispositivo?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'La sincronización copia toda tu bóveda, incluidos los tokens de inicio de Steam, a los dispositivos que vincules. Va cifrada de extremo a extremo en tu red local. No hay servidores ni nube. Solo funciona mientras la app está abierta y la bóveda desbloqueada.';

  @override
  String get synAutoSync => 'Sincronización automática';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Toda tu bóveda, incluidos los tokens de inicio de Steam, irá a los dispositivos que vincules. Cifrada de extremo a extremo en tu red local. Sin servidores, sin nube.';

  @override
  String get synSyncIsNotAvailableIn =>
      'La sincronización no está disponible en el navegador. Usa la app de Android, Linux o escritorio.';

  @override
  String get synDoesThisNumberMatchOn =>
      '¿Coincide este número en ambos dispositivos?';

  @override
  String get synSync => 'Sincronización';

  @override
  String get synWhileAPairedDeviceIs =>
      'Mientras un dispositivo vinculado esté accesible';

  @override
  String get synRemove => 'Quitar';

  @override
  String get synShowCodeOnThisDevice => 'Mostrar código en este dispositivo';

  @override
  String get synTurnOnSync => '¿Activar sincronización?';

  @override
  String get synIgnore => 'Ignorar';

  @override
  String get synConnectByAddress => 'Conectar por dirección';

  @override
  String get synTurnOffSync => 'Desactivar sincronización';

  @override
  String get synShowACodeOrEnter => 'Muestra un código o escribe uno';

  @override
  String get synTrustThisNetwork => 'Confiar en esta red';

  @override
  String get synForgetAllDevices => 'Olvidar todos los dispositivos';

  @override
  String get synApplyDeletions => '¿Aplicar eliminaciones?';

  @override
  String get synNameOrLeaveEmptyTo => 'Nombre, o déjalo vacío para omitir';

  @override
  String get synEnterACode => 'Escribe un código';

  @override
  String get synForget => 'Olvidar';

  @override
  String get synTurnOn => 'Activar';

  @override
  String get synPairADevice => 'Vincular un dispositivo';

  @override
  String get synPairedDevicesAreKept =>
      'Los dispositivos vinculados se conservan';

  @override
  String get brsForget => 'Olvidar';

  @override
  String get brsDoesThisNumberMatchIn =>
      '¿Coincide este número en la extensión?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Vinculado. El navegador ya puede pedir códigos.';

  @override
  String get brsSixWordsOrAQr =>
      'Seis palabras o un código QR, funciona una vez';

  @override
  String get brsRelayAddress => 'Dirección del relay';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Los navegadores de este dispositivo alcanzan la app en 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Solo se envía el código actual, dentro del canal cifrado. El secreto nunca sale de la bóveda.';

  @override
  String get brsPort => 'Puerto';

  @override
  String get brsThisHostNameIsShown =>
      'Este nombre de host se muestra como punycode porque contiene caracteres que pueden imitar otras letras. Revísalo con cuidado.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'El puente de navegador necesita un servidor local, que la versión web no puede ejecutar. Usa la app de escritorio o móvil.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Nada aún. Las peticiones aparecen aquí mientras la app se ejecuta.';

  @override
  String get brsBrowserBridge => 'Puente de navegador';

  @override
  String get brsLocal => 'Local';

  @override
  String get brsNoBrowsersPairedYet => 'Aún no hay navegadores vinculados';

  @override
  String get brsDecline => 'Rechazar';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry =>
      'La vinculación no terminó. Inténtalo de nuevo.';

  @override
  String get brsBrowserExtension => 'Extensión de navegador';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Los navegadores en tus redes de sincronización de confianza pueden alcanzar la app. Nunca en datos móviles o VPN';

  @override
  String get brsPairABrowser => 'Vincular un navegador';

  @override
  String get brsTrustedNetworks => 'Redes de confianza';

  @override
  String get synTurnOnSyncAction => 'Activar sincronización';

  @override
  String get steamAccountInvalid => 'El nombre de cuenta no es válido';

  @override
  String get steamPasswordInvalid => 'La contraseña no es válida';

  @override
  String get steamGuardCodeInvalid => 'El código de Steam Guard no es válido';

  @override
  String get steamDeviceIdInvalid => 'El ID de dispositivo no es válido';

  @override
  String get steamSmsCodeInvalid => 'El código SMS no es válido';

  @override
  String get steamSmsRejected => 'Ese código SMS no fue aceptado';

  @override
  String get steamActivateFailed => 'Steam no activó el autenticador';

  @override
  String get steamTimeMissing => 'Steam no devolvió la hora';

  @override
  String get steamQrNotSignin =>
      'Ese código QR no es un inicio de sesión de Steam.';

  @override
  String get steamSigninRejected => 'Steam no aceptó ese inicio de sesión.';

  @override
  String get steamConfirmationInvalid => 'La confirmación no es válida';

  @override
  String get steamSigninNotStarted => 'El inicio de sesión no ha comenzado';

  @override
  String get steamSharedSecretMissing => 'Falta el secreto compartido';

  @override
  String get steamIdInvalid => 'El Steam ID no es válido';

  @override
  String get steamIdentitySecretMissing => 'Falta el secreto de identidad';

  @override
  String get steamTimeInvalid => 'La hora no es válida';

  @override
  String get steamSessionMissing => 'Falta la sesión de Steam';

  @override
  String get steamKeyRejected => 'Steam rechazó la llave de inicio de sesión';

  @override
  String get steamPasswordTooLong => 'La contraseña es demasiado larga';

  @override
  String get steamEncryptionFailed => 'El cifrado de la contraseña falló';

  @override
  String get steamRefreshFailed => 'Steam no renovó la sesión';

  @override
  String get steamQrRejected => 'Steam rechazó ese QR de inicio de sesión.';

  @override
  String get steamResponseRejected => 'La respuesta de Steam fue rechazada';

  @override
  String get steamAuthResponseRejected =>
      'La respuesta del autenticador de Steam fue rechazada';

  @override
  String get steamSigninAgain =>
      'Inicia sesión otra vez para cargar confirmaciones.';

  @override
  String get steamSigninUnfinished => 'Steam no terminó el inicio de sesión';

  @override
  String get steamUnreachable => 'No se pudo contactar a Steam';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam rechazó la petición ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'Steam ya tiene un autenticador en esta cuenta. Quítalo o termina su código SMS y vuelve a intentarlo.';

  @override
  String get steamAskedAgain =>
      'Steam pidió otro código de autenticador. Prueba el código SMS otra vez.';

  @override
  String get steamDidNotAdd =>
      'Steam no añadió el autenticador. Quita el anterior o termina su código SMS y vuelve a intentarlo.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam no terminó el inicio de sesión. Apruébalo en la app de Steam o inténtalo de nuevo.';

  @override
  String get steamNoConfirmations =>
      'Steam no devolvió confirmaciones. Inicia sesión otra vez.';

  @override
  String get steamRateLimitSetup =>
      'Steam está limitando la configuración del autenticador. Espera e inténtalo de nuevo.';

  @override
  String get steamRateLimitApproval =>
      'Steam está limitando la aprobación de inicios de sesión. Espera e inténtalo de nuevo.';

  @override
  String get steamQrExpired =>
      'Ese QR de inicio de sesión expiró. Actualízalo en el otro dispositivo y escanéalo de nuevo.';

  @override
  String get steamSessionExpiredSms =>
      'La sesión de Steam expiró. Inicia sesión otra vez y luego termina el código SMS.';

  @override
  String get steamSessionExpiredQr =>
      'La sesión de Steam expiró. Inicia sesión otra vez y luego escanea el código QR.';

  @override
  String get steamRequestUnfinished => 'Steam no pudo terminar esa petición';

  @override
  String get steamAuthRejected => 'Steam rechazó la petición del autenticador';

  @override
  String get steamCodeMismatch =>
      'El código del autenticador no coincide. Inténtalo de nuevo.';

  @override
  String get steamAllowFailed => 'Steam no permitió la confirmación';

  @override
  String get steamDenyFailed => 'Steam no denegó la confirmación';

  @override
  String get steamSigninRejectedGeneric => 'Steam rechazó el inicio de sesión';

  @override
  String get steamAddressRejected => 'La dirección de Steam fue rechazada';

  @override
  String get steamRedirectRejected => 'Steam redirigió fuera de la petición';

  @override
  String get steamNativeOnly =>
      'El registro de Steam, las confirmaciones y el inicio con QR funcionan en las apps de teléfono y escritorio';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge =>
      'La respuesta de Steam era demasiado grande';

  @override
  String get steamUnreachableGeneric => 'No se pudo contactar a Steam';

  @override
  String get steamAccountGone => 'Esa cuenta de Steam ya no está en la bóveda';

  @override
  String get syncErrNotEnabled => 'La sincronización está desactivada';

  @override
  String get syncErrLocked => 'Desbloquea la bóveda para sincronizar';

  @override
  String get syncErrNoNetwork => 'No hay red disponible';

  @override
  String get syncErrNetworkNotAllowed =>
      'Esta red no es de confianza para sincronizar';

  @override
  String get syncErrPeerNotFound => 'No se encontró el otro dispositivo';

  @override
  String get syncErrPeerUnreachable =>
      'No se pudo alcanzar el otro dispositivo';

  @override
  String get syncErrAuthFailed => 'No se pudo verificar el otro dispositivo';

  @override
  String get syncErrVersionMismatch =>
      'El otro dispositivo tiene una versión incompatible';

  @override
  String get syncErrTimeout => 'La sincronización agotó el tiempo';

  @override
  String get syncErrTooLarge =>
      'Los datos de sincronización eran demasiado grandes';

  @override
  String get syncErrMergeNeedsConfirm =>
      'La sincronización quiere eliminar muchas cuentas';

  @override
  String get syncErrPairingExpired => 'El código de vinculación expiró';

  @override
  String get syncErrPairingFailed => 'El código de vinculación no coincide';

  @override
  String get syncErrCancelled => 'La sincronización fue cancelada';

  @override
  String get syncErrInternal => 'La sincronización falló';

  @override
  String get syncHintNetworkNotAllowed =>
      'Confía en esta red abajo, o conéctate a una de confianza';

  @override
  String get syncHintNoNetwork => 'Únete a una red wifi o ethernet';

  @override
  String get syncPaused => 'En pausa';

  @override
  String get syncFailed => 'Sincronización fallida';

  @override
  String syncLastSync(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get syncNoSyncYet => 'Aún sin sincronizar';

  @override
  String get comfortAsk => 'Preguntar siempre';

  @override
  String get comfortActive => 'Solo mientras Sigilbox está abierto y activo';

  @override
  String get comfortUnlocked => 'Siempre que la bóveda esté desbloqueada';

  @override
  String get comfortAskSub =>
      'Cada petición de código muestra un aviso de aprobación aquí';

  @override
  String get comfortActiveSub =>
      'Los sitios vinculados se responden automáticamente mientras la app está al frente';

  @override
  String get comfortUnlockedSub =>
      'Los sitios vinculados se responden incluso en segundo plano. Usa esto solo para un navegador en el que confíes plenamente';

  @override
  String get brAuditCodeServed => 'código servido';

  @override
  String get brAuditLinkDenied => 'vínculo denegado';

  @override
  String get brAuditLinked => 'vinculado';

  @override
  String get brAuditDeniedLocked => 'denegado, bóveda bloqueada';

  @override
  String get brAuditDeniedDeclined => 'denegado, rechazado';

  @override
  String get brAuditDeniedInactive => 'denegado, inactivo';

  @override
  String get brAuditDeniedUnlinked => 'denegado, sitio no vinculado';

  @override
  String get brAuditDeniedRate => 'denegado, límite de ritmo';

  @override
  String get brAuditDeniedUnsupported => 'denegado, no compatible';

  @override
  String wordNumber(int n) {
    return 'palabra $n';
  }

  @override
  String pairingWith(String name) {
    return 'con $name';
  }

  @override
  String promptAccount(String label) {
    return 'Cuenta: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser quiere vincular esta cuenta a:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser pide el código actual para usar en:';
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
    return 'El puerto $port no está disponible en este dispositivo';
  }

  @override
  String get brLanBindFailed =>
      'El receptor LAN no pudo vincularse en esta red';

  @override
  String get disguiseSearchEvents => 'Buscar eventos';

  @override
  String get stfAccountNameLabel => 'Nombre de cuenta';

  @override
  String get synDeviceName => 'Nombre del dispositivo';

  @override
  String get synTrustNetworkAutoSync =>
      '¿Confiar en esta red para sincronización automática?';

  @override
  String get brTurnOnBridge => '¿Activar el puente de navegador?';

  @override
  String get brRelayAddress => 'Dirección del relay';

  @override
  String get brPairedBrowsers => 'Navegadores vinculados';

  @override
  String get brRecentRequests => 'Peticiones recientes';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Última sincronización: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# añadidos',
      one: '# añadido',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# actualizados',
      one: '# actualizado',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# eliminados',
      one: '# eliminado',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Sin cambios';

  @override
  String get synJustNow => 'Ahora mismo';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace # min',
      one: 'hace # min',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace # h',
      one: 'hace # h',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace # d',
      one: 'hace # d',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El otro dispositivo eliminó # cuentas. Aplica las mismas eliminaciones aquí o ignóralas.',
      one: 'El otro dispositivo eliminó # cuenta. Aplica las mismas eliminaciones aquí o ignóralas.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Dispositivos emparejados';

  @override
  String get synAllowedNetworks => 'Redes permitidas';

  @override
  String get synNetworkAlreadyTrusted => 'Esta red ya es de confianza';

  @override
  String get synAutoSyncOnlyTrusted =>
      'La sincronización automática solo funciona en redes de confianza';

  @override
  String get synOnlyWifiEthernet =>
      'Solo disponible en wifi o ethernet, nunca en datos móviles o VPN';

  @override
  String get synNetworkFallback => 'Red';

  @override
  String get synCurrentNetwork => 'Red actual';

  @override
  String get synTrusted => 'De confianza';

  @override
  String get synTurnOffHeader => 'Desactivar';

  @override
  String get synReady => 'Listo';

  @override
  String get synLookingForOther => 'Buscando el otro dispositivo';

  @override
  String get synSyncingState => 'Sincronizando';

  @override
  String get synOnTrustedNetwork => 'En una red de confianza';

  @override
  String get synPairingWorksNoTrust =>
      'El emparejamiento funciona en esta red. La sincronización automática necesita confianza.';

  @override
  String get synBothDevicesOpen =>
      'Ambos dispositivos deben estar abiertos, desbloqueados y en la misma red';

  @override
  String get synRemoveTrustedNetworkQ => '¿Quitar la red de confianza?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'La sincronización automática ya no se ejecutará en esta red.';

  @override
  String get synForgetAllDevicesQ => '¿Olvidar todos los dispositivos?';

  @override
  String get synTurnOffSyncQ => '¿Desactivar la sincronización?';

  @override
  String get synEveryPairingRemoved =>
      'Se eliminan todos los emparejamientos. Los dispositivos tendrán que emparejarse de nuevo.';

  @override
  String get synSyncStopsPairingsKept =>
      'La sincronización se detiene. Los emparejamientos se conservan para la próxima vez.';

  @override
  String get synForgetAll => 'Olvidar todos';

  @override
  String get synTurnOffAction => 'Desactivar';

  @override
  String get synWordsDoNotMatch =>
      'Esas palabras no coinciden con ningún código de emparejamiento';

  @override
  String get synEnterAllSixWords =>
      'Escribe las seis palabras separadas por espacios';

  @override
  String get synShowPairingCode => 'Mostrar código de emparejamiento';

  @override
  String get synEnterPairingCode => 'Introducir código de emparejamiento';

  @override
  String get synOrTypeSixWords =>
      'O escribe las seis palabras separadas por espacios';

  @override
  String get synHostPortExample =>
      'host:puerto, por ejemplo 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Caduca en $seconds s. El código funciona una sola vez.';
  }

  @override
  String get brTurnOnBody =>
      'Una extensión de navegador emparejada puede pedir a esta app los códigos de las cuentas que vincules a un sitio web. Solo sale de la app un código de un sitio vinculado, hacia un navegador que emparejaste, dentro de un canal cifrado. No se comparte nada más.';

  @override
  String brWhenMayGetCodes(String name) {
    return '¿Cuándo puede $name obtener códigos?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return '¿Olvidar $name?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'El navegador se desempareja de inmediato y tendrá que emparejarse de nuevo para pedir códigos.';

  @override
  String get brBridgeIntroBody =>
      'La extensión de navegador de Sigilbox puede pedir a esta app el código actual de una cuenta que vinculaste a un sitio web. Solo sale de la app un código de un sitio vinculado, solo hacia un navegador que emparejaste, dentro de un canal cifrado. Los secretos, las cuentas y los sitios web nunca se envían.';

  @override
  String get brRelaySetAddressFirst =>
      'A través de un servidor relay que alojas tú. Configura primero la dirección';

  @override
  String brThroughRelayUrl(String url) {
    return 'A través de $url';
  }

  @override
  String get brNotSet => 'Sin configurar';

  @override
  String brEnterInExtension(int seconds) {
    return 'Introdúcelos en la extensión. Caduca en $seconds s. El código funciona una sola vez.';
  }

  @override
  String get brLinkWebsiteQ => '¿Vincular un sitio web?';

  @override
  String get brSendCodeQ => '¿Enviar un código?';

  @override
  String get brLinkAction => 'Vincular';

  @override
  String get brSendOnce => 'Enviar una vez';

  @override
  String get brPortHint => '1024 a 65535, 47892 por defecto';

  @override
  String get setNewPin => 'Nuevo PIN';

  @override
  String get setRemovePassphraseBody =>
      'La bóveda ya no necesitará una frase de contraseña en este dispositivo. Cualquiera que pueda abrir el almacenamiento de la app podría abrir la bóveda.';

  @override
  String get setRemoveHardwareBody =>
      'La llave de hardware ya no protegerá esta bóveda. Solo se necesitará la frase de contraseña.';

  @override
  String get setRemoveDuressBody =>
      'El PIN de coacción dejará de funcionar. Esto no elimina la bóveda.';

  @override
  String get setupPinWeakBody =>
      'Cualquiera que copie el archivo de la bóveda puede adivinar un PIN rápidamente. Una contraseña o una llave de hardware es mucho más fuerte.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# cuentas listas para importar',
      one: '# cuenta lista para importar',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Iniciar sesión en Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Código de Steam Guard';

  @override
  String get stfWaitingForSteam => 'Esperando a Steam';

  @override
  String get stfConfirmBySms => 'Confirmar por SMS';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard está activado';

  @override
  String get stfWebCannotCall =>
      'El navegador no puede comunicarse con Steam. Usa la app de teléfono o de escritorio para activar Steam Guard y permitir confirmaciones. Los códigos que ya están en la bóveda siguen funcionando aquí.';

  @override
  String get stfMoveSteamGuardBody =>
      'Esto traslada Steam Guard a este dispositivo. Steam puede pedir un código de correo, un código del autenticador actual o una aprobación en la app de Steam. La contraseña se envía a Steam y no se guarda.';

  @override
  String get stfSignInLoadBody =>
      'Inicia sesión para cargar las confirmaciones de esta cuenta. La contraseña se envía a Steam y no se guarda.';

  @override
  String get stfHidePassword => 'Ocultar contraseña';

  @override
  String get stfShowPassword => 'Mostrar contraseña';

  @override
  String get stfEnterEmailCode =>
      'Escribe el código que Steam te envió por correo.';

  @override
  String get stfEnterAuthCode =>
      'Escribe el código del autenticador que está activo ahora.';

  @override
  String get stfWriteRevocation =>
      'Anota el código de revocación antes de introducir el código SMS. Steam lo usa si pierdes este dispositivo. El autenticador ya está guardado en la bóveda.';

  @override
  String get stfSmsCode => 'Código SMS';

  @override
  String get stfSteamNoCode => 'Steam no devolvió un código';

  @override
  String get stfSetupGone =>
      'La configuración de Steam ya no está en la bóveda';

  @override
  String get stcCannotConfirmYet =>
      'Esta cuenta puede generar códigos, pero aún no puede confirmar intercambios. Activa Steam Guard o importa un maFile que incluya el identity secret y el device id.';

  @override
  String get stcConfirmationsForGuard =>
      'Las confirmaciones son para cuentas de Steam Guard.';

  @override
  String get stcSignInOnceConfirmations =>
      'Inicia sesión una vez para que Sigilbox pueda preguntar a Steam qué está pendiente. La sesión permanece en la bóveda.';

  @override
  String get stqSignInOnceApprove =>
      'Inicia sesión una vez para que Sigilbox pueda aprobar este inicio de sesión.';

  @override
  String get stqSharedSecretMissing => 'Falta el shared secret';

  @override
  String get stqSignInLink => 'Enlace de inicio de sesión';

  @override
  String get stqCanFinish =>
      'Steam puede terminar de iniciar sesión en ese dispositivo.';

  @override
  String get stqDenied => 'Ese inicio de sesión fue denegado.';

  @override
  String get stqLocationMismatch =>
      'La ubicación del inicio de sesión no coincide con este dispositivo.';

  @override
  String get stqManyAttempts =>
      'Steam ha visto muchos intentos de inicio de sesión en esta solicitud.';

  @override
  String get stqNetworkNew => 'Esta red no ha iniciado sesión antes.';

  @override
  String get stqSteamSignIn => 'Inicio de sesión en Steam';

  @override
  String get stqSteamClient => 'Cliente de Steam';

  @override
  String get stqMobileApp => 'App móvil';

  @override
  String get stqUnknownDevice => 'Dispositivo desconocido';

  @override
  String get bioUnlockSigilbox => 'Desbloquear Sigilbox';
}
