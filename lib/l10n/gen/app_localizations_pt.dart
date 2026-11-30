// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get back => 'Voltar';

  @override
  String get next => 'Avançar';

  @override
  String get password => 'Senha';

  @override
  String get save => 'Salvar';

  @override
  String get delete => 'Excluir';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get close => 'Fechar';

  @override
  String get done => 'Concluído';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Digite sua frase-senha';

  @override
  String get useBiometrics => 'Usar biometria';

  @override
  String get useBiometricsUnlock => 'Use biometria para desbloquear';

  @override
  String get biometricsLockedOut =>
      'A biometria está bloqueada. Use sua frase-senha ou tente mais tarde';

  @override
  String get biometricsFailed => 'A biometria não desbloqueou o cofre';

  @override
  String get hardwareKeyRequired => 'Chave física necessária';

  @override
  String get hardwareKeyNotRead => 'A chave física não foi lida';

  @override
  String get hardwareKeyTouch => 'Toque na chave física';

  @override
  String get enterPasswordThenKey =>
      'Digite a senha e depois toque na chave física';

  @override
  String get enterPinThenKey => 'Digite o PIN e depois toque na chave física';

  @override
  String get deviceCannotReadKey =>
      'Este dispositivo não consegue ler a chave física';

  @override
  String get hardwareKeyTransportHint =>
      'USB no Linux e Android. NFC no Android e iOS.';

  @override
  String get passphraseMismatch => 'A frase-senha não confere';

  @override
  String get pinPadHint => 'Digite seu PIN';

  @override
  String get setupWelcomeTitle => 'O cofre está selado';

  @override
  String get setupChooseLock => 'Escolha um bloqueio';

  @override
  String get setupSetLock => 'Definir bloqueio';

  @override
  String get setupChoosePin => 'Escolha um PIN';

  @override
  String get setupEnterPinAgain => 'Digite o PIN novamente';

  @override
  String get setupConfirmPassword => 'Confirmar senha';

  @override
  String get setupCreateVault => 'Criar cofre';

  @override
  String get setupPinsMismatch => 'Os PINs não conferem';

  @override
  String get setupPasswordsMismatch => 'As senhas não conferem';

  @override
  String get setupPinLength => 'O PIN deve ter de 6 a 12 dígitos';

  @override
  String get setupAddAccount => 'Adicione uma conta do seu jeito';

  @override
  String get setupCodesStayHere => 'Os códigos ficam aqui';

  @override
  String get setupImportBackup => 'Importar um backup ou exportação';

  @override
  String get setupSkipForNow => 'Pular por enquanto';

  @override
  String get setupStartAgain => 'Recomeçar';

  @override
  String get importAccountsTitle => 'Importar contas';

  @override
  String get importAccountsBody =>
      'Adicione-as ao cofre ou substitua todas as contas já salvas.';

  @override
  String get importFinished => 'Importação concluída.';

  @override
  String get importFileUnreadable => 'Não foi possível ler esse arquivo';

  @override
  String get backupPassword => 'Senha do backup';

  @override
  String get chooseFile => 'Escolher arquivo';

  @override
  String get continueButton => 'Continuar';

  @override
  String get replace => 'Substituir';

  @override
  String get supportedFormats => 'Formatos suportados';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# contas importadas.',
      one: '# conta importada.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# entradas foram ignoradas.',
      one: '# entrada foi ignorada.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'Escanear QR';

  @override
  String get cameraUnavailable =>
      'A câmera não está disponível. Cole o link em vez disso.';

  @override
  String get shareQrTitle => 'Compartilhar como QR';

  @override
  String get shareQrWarning =>
      'Qualquer pessoa que escanear isto pode gerar seus códigos. Mostre apenas a um dispositivo seu.';

  @override
  String get accountGone => 'Essa conta não existe mais';

  @override
  String get vaultOpenError => 'Não foi possível abrir o cofre';

  @override
  String get startFreshTitle => 'Começar do zero?';

  @override
  String get startFresh => 'Começar do zero';

  @override
  String get startFreshDelete => 'Apagar e começar do zero';

  @override
  String get startFreshFromBackup => 'Recomeçar de um backup';

  @override
  String get addAccountTitle => 'Adicionar conta';

  @override
  String get addScanQr => 'Escanear QR';

  @override
  String get addScanQrHint => 'Aponte a câmera para um código de configuração';

  @override
  String get addManual => 'Digitar manualmente';

  @override
  String get addManualHint => 'Digite o segredo e os detalhes você mesmo';

  @override
  String get addImportFile => 'Importar um arquivo';

  @override
  String get addImportFileHint => 'Traga contas de outro app';

  @override
  String get addImportImage => 'Importar uma imagem QR';

  @override
  String get addImportImageHint =>
      'Leia códigos de configuração de uma captura ou foto';

  @override
  String get addPasteLink => 'Colar um link';

  @override
  String get addPasteLinkHint => 'Use um link otpauth da área de transferência';

  @override
  String get addSteam => 'Configurar Steam Guard';

  @override
  String get addSteamHint => 'Traga um autenticador Steam para cá';

  @override
  String get vaultBrokenBody =>
      'O arquivo de cofre corrompido é apagado para sempre. O que estava só nele não pode ser recuperado.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Fecha em # segundos',
      one: 'Fecha em # segundo',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'link otpauth';

  @override
  String get biometricInvalidated =>
      'A biometria mudou neste dispositivo. Desbloqueie com sua frase-senha e ative o desbloqueio biométrico novamente';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Tente novamente em # segundos',
      one: 'Tente novamente em # segundo',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Conecte a chave a um dispositivo Linux ou Android, ou aproxime-a de um telefone Android ou iOS.';

  @override
  String get importPickFileBody =>
      'Escolha um arquivo exportado de outro app. Arquivos criptografados pedem a senha de backup. Cópias e backups do cofre Sigilbox abrem com a frase-senha que estava em vigor quando foram gravados.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Digite a senha de backup do $app';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# contas',
      one: '# conta',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Adicionar';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importação concluída. # entradas foram ignoradas.',
      one: 'Importação concluída. # entrada foi ignorada.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Idioma';

  @override
  String get systemDefault => 'Idioma do sistema';

  @override
  String get setupPinExplain =>
      'Um PIN tem de 6 a 12 dígitos. Uma senha tem pelo menos 8 caracteres. Você pode pular isto em um telefone ou desktop. Um cofre de navegador sempre precisa de frase-senha.';

  @override
  String get setupRestoreExplain =>
      'Importe um backup ou arquivo semente e escolha um novo bloqueio. Este dispositivo não tem mais um cofre legível.';

  @override
  String get setupAddExplain =>
      'Escaneie um código QR, cole um link otpauth, digite um segredo, importe um backup ou registre o Steam Guard no app de telefone ou desktop.';

  @override
  String get setupVaultExplain =>
      'Os segredos ficam em um cofre AES-256-GCM. Um PIN ou senha envolve a chave com Argon2id, e uma YubiKey também pode ser exigida. O Android bloqueia capturas de tela e os códigos copiados podem se apagar sozinhos.';

  @override
  String get setupWelcomeBody =>
      'O Sigilbox gera códigos TOTP, HOTP e Steam Guard neste dispositivo. Os códigos ficam aqui. O registro no Steam, as confirmações e o login por QR contatam a Steam apenas quando você os inicia.';

  @override
  String get vaultEmptyTitle => 'Nenhuma conta ainda';

  @override
  String get vaultEmptyBody => 'Adicione uma conta TOTP, HOTP ou Steam Guard.';

  @override
  String get vaultNoMatch => 'Nada encontrado';

  @override
  String get vaultNoMatchHint => 'Tente outra busca ou grupo.';

  @override
  String get vaultAllAccounts => 'Todas as contas';

  @override
  String get vaultFavorites => 'Favoritas';

  @override
  String get vaultGroups => 'Grupos';

  @override
  String get search => 'Buscar';

  @override
  String get searchShortcut => 'Buscar (Ctrl+F)';

  @override
  String get clearSearch => 'Limpar busca';

  @override
  String get settings => 'Configurações';

  @override
  String get sync => 'Sincronizar';

  @override
  String get import => 'Importar';

  @override
  String get lock => 'Bloquear';

  @override
  String get lockShortcut => 'Bloquear (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Adicionar conta (Ctrl+N)';

  @override
  String get lockNeedsPin =>
      'O bloqueio fica disponível depois que um PIN é definido';

  @override
  String get moreActions => 'Mais ações';

  @override
  String get edit => 'Editar';

  @override
  String get shareAccount => 'Compartilhar esta conta';

  @override
  String get showQrCode => 'Mostrar código QR';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get deleteAccountBody => 'Isto remove o segredo do cofre.';

  @override
  String get shareQrBody =>
      'O código QR carrega o segredo da conta. Qualquer pessoa que o escanear pode gerar seus códigos.';

  @override
  String get pinToTop => 'Fixar no topo';

  @override
  String get unpin => 'Desafixar';

  @override
  String get nextCode => 'Próximo código';

  @override
  String get confirmations => 'Confirmações';

  @override
  String get approveSignIn => 'Aprovar um login';

  @override
  String get finishSteamSetup => 'Concluir configuração do Steam';

  @override
  String get signInWithQr => 'Entrar com QR';

  @override
  String get linkedWebsites => 'Sites vinculados';

  @override
  String get confirmPassphrase => 'Confirmar frase-senha';

  @override
  String get passphrase => 'Frase-senha';

  @override
  String get retry => 'Tentar novamente';

  @override
  String backupFailing(String error) {
    return 'Os backups automáticos estão falhando. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Um navegador vinculado pode pedir o código desta conta em:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'o código expira em # segundos',
      one: 'o código expira em # segundo',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Ativado';

  @override
  String get off => 'Desativado';

  @override
  String get chooseIcon => 'Escolher um ícone';

  @override
  String get searchIcons => 'Buscar ícones';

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
  String get autoLockImmediately => 'Imediatamente';

  @override
  String get autoLockNever => 'Nunca';

  @override
  String get sortIssuer => 'Emissor';

  @override
  String get sortAccountName => 'Nome da conta';

  @override
  String get sortManual => 'Manual';

  @override
  String get launcherCalculator => 'Calculadora';

  @override
  String get launcherCalendar => 'Calendário';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get secDisplay => 'Tela';

  @override
  String get secSecurity => 'Segurança';

  @override
  String get secBackup => 'Backup e importação';

  @override
  String get secSync => 'Sincronização';

  @override
  String get secBrowser => 'Extensão de navegador';

  @override
  String get secAbout => 'Sobre';

  @override
  String get appearanceTile => 'Aparência';

  @override
  String get appearanceSubtitle => 'Tema, destaque, fontes e tamanhos';

  @override
  String get sortTile => 'Ordenação';

  @override
  String get hideCodesTile => 'Ocultar códigos até tocar';

  @override
  String get keepAwakeTile => 'Manter a tela acesa';

  @override
  String get vaultPassphrase => 'Frase-senha do cofre';

  @override
  String get passphraseType => 'Tipo de frase-senha';

  @override
  String get changePassphrase => 'Alterar frase-senha';

  @override
  String get removePassphrase => 'Remover frase-senha';

  @override
  String get passphraseUpdated => 'Frase-senha atualizada';

  @override
  String get passphraseRemoved => 'Frase-senha removida';

  @override
  String get currentPassphrase => 'Frase-senha atual';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get atLeast8 => 'Pelo menos 8 caracteres';

  @override
  String get pinDigits => 'De 4 a 12 dígitos';

  @override
  String get pinWeakWarning =>
      'Um PIN pode ser adivinhado rápido por qualquer pessoa que copie o arquivo do cofre. Uma senha ou chave física é muito mais forte.';

  @override
  String get passwordsMismatch => 'As senhas não conferem';

  @override
  String get entriesMismatch => 'As entradas não conferem';

  @override
  String get confirmMismatch => 'A confirmação não confere';

  @override
  String get repeat => 'Repetir';

  @override
  String get current => 'Atual';

  @override
  String get autoLockTile => 'Bloqueio automático';

  @override
  String get biometricUnlock => 'Desbloqueio biométrico';

  @override
  String get biometricSubtitle =>
      'Desbloqueia com sua digital ou rosto. A chave fica no Android Keystore';

  @override
  String get biometricStoreKey =>
      'Guarda uma chave do cofre em armazenamento seguro';

  @override
  String get biometricHardwareConflict =>
      'Desligue a chave física antes de usar biometria';

  @override
  String get noBiometrics => 'Sem biometria neste dispositivo';

  @override
  String get hardwareKeyEnroll => 'Registrar uma chave física';

  @override
  String get hardwareKeyEnrolled => 'Chave física registrada';

  @override
  String get hardwareKeyRemoved => 'Chave física removida';

  @override
  String get hardwareKeyRemove => 'Remover chave física';

  @override
  String get hardwareKeyReplace => 'Substituir chave física';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 no slot 2, por USB ou NFC, além do PIN ou senha';

  @override
  String get hardwareKeyTransport =>
      'USB no Linux e Android. NFC no Android e iOS';

  @override
  String get blockScreenshots => 'Bloquear capturas de tela';

  @override
  String get blockScreenshotsAndroid =>
      'O Android bloqueia capturas e gravação de tela';

  @override
  String get blockScreenshotsOther =>
      'Somente Android. Outras plataformas cobrem os códigos no seletor de apps';

  @override
  String get clipboardTile => 'Limpar área de transferência';

  @override
  String get clipboardSection => 'Área de transferência';

  @override
  String get duressPin => 'PIN de coerção';

  @override
  String get duressPinSet => 'Definir PIN de coerção';

  @override
  String get duressPinChange => 'Alterar PIN de coerção';

  @override
  String get duressPinRemove => 'Remover PIN de coerção';

  @override
  String get duressPinSaved => 'PIN de coerção salvo';

  @override
  String get duressPinWipes => 'O PIN de coerção apaga o cofre';

  @override
  String get duressScreen => 'Tela de coerção';

  @override
  String get duressKeepDisguise =>
      'O disfarce permanece. Restaure apenas de um backup';

  @override
  String get disguiseTile => 'Disfarce';

  @override
  String get disguiseSubtitle => 'Abre o disfarce e não mostra códigos';

  @override
  String get launcherIcon => 'Ícone do app';

  @override
  String launcherAppliedNote(String label) {
    return '$label. A tela inicial pode demorar um pouco para atualizar';
  }

  @override
  String get needsPinFirst => 'Defina primeiro um PIN ou senha';

  @override
  String get lockTile => 'Bloqueio';

  @override
  String get processSandbox => 'Sandbox de processos';

  @override
  String get autoBackups => 'Backups automáticos';

  @override
  String get backupCopyNote =>
      'Cópias do cofre criptografado, protegidas pela sua frase-senha';

  @override
  String get backupNoPassphraseNote =>
      'Os backups copiam o cofre criptografado, então só podem ser lidos com uma frase-senha. Este cofre não tem nenhuma.';

  @override
  String get backupNeedFolder =>
      'Os backups automáticos precisam de uma pasta em que o app possa escrever. Use Exportar nesta plataforma.';

  @override
  String get backupNow => 'Fazer backup agora';

  @override
  String get backupSaved => 'Backup salvo';

  @override
  String get backupVerified => 'Backup gravado e verificado';

  @override
  String get backupFolderHint =>
      'Escolha uma pasta em Documentos, Downloads ou Área de Trabalho por causa do sandbox';

  @override
  String get folderBad => 'Não foi possível usar essa pasta';

  @override
  String get folderTile => 'Pasta';

  @override
  String get frequencyTile => 'Frequência';

  @override
  String get freqAfterChange => 'Após cada mudança';

  @override
  String get freqDaily => 'Diariamente';

  @override
  String get freqWeekly => 'Semanalmente';

  @override
  String get backupsToKeep => 'Backups a manter';

  @override
  String get lastBackup => 'Último backup';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Nenhum backup gravado ainda';

  @override
  String get notChosen => 'Não escolhida';

  @override
  String get exportEncrypted => 'Exportar backup criptografado';

  @override
  String get exportSeed => 'Exportar arquivo semente';

  @override
  String get seedSavedNote => 'Arquivo semente salvo. Não está criptografado';

  @override
  String get exportCancelled => 'Exportação cancelada';

  @override
  String get confirmExportTitle => 'Confirmar exportação';

  @override
  String get confirmEraseTitle => 'Confirmar exclusão';

  @override
  String get confirmWipeTitle => 'Confirmar apagamento total';

  @override
  String get typeExport => 'Digite EXPORT';

  @override
  String get typeErase => 'Digite ERASE';

  @override
  String get typeWipe => 'Digite WIPE';

  @override
  String get wipeNotEnabled => 'O apagamento total não estava ativado';

  @override
  String get notEncryptedConfirm =>
      'Não criptografado. Confirme antes de salvar';

  @override
  String get eraseVault => 'Apagar cofre';

  @override
  String get eraseVaultSubtitle =>
      'Exclui todas as contas e mostra a configuração de novo';

  @override
  String get eraseConfirmBody =>
      'Isto exclui todas as contas deste dispositivo. Os backups que você já salvou não são apagados. Não há como desfazer.';

  @override
  String get erase => 'Apagar';

  @override
  String get importTile => 'Importar';

  @override
  String get syncOff => 'Desativada. Vincule dispositivos na sua rede local';

  @override
  String get syncOn => 'Ativada. Os dispositivos se vinculam na sua rede local';

  @override
  String get bridgeTile => 'Ponte de navegador';

  @override
  String get bridgeOff =>
      'Desativada. Permita que um navegador vinculado peça códigos';

  @override
  String get bridgeOn =>
      'Ativada. Navegadores vinculados podem pedir códigos de sites vinculados';

  @override
  String get steamAlerts => 'Alertas de confirmação do Steam';

  @override
  String get steamAlertsSubtitle =>
      'Avisa enquanto o cofre está desbloqueado. As verificações param quando ele bloqueia.';

  @override
  String get needsAttention => 'Precisa da sua atenção';

  @override
  String get checking => 'Verificando';

  @override
  String get livePreviewNote => 'Prévia ao vivo, aplicada em tudo';

  @override
  String aboutVersion(String version) {
    return 'Versão $version. Apache License 2.0. Os códigos são gerados no dispositivo.';
  }

  @override
  String get noneSet => 'Nada definido';

  @override
  String get notAvailableBrowser => 'Não disponível no navegador';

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
  String get enrollHardwareKeyTitle => 'Registrar chave física';

  @override
  String get whileAppOpen => 'Enquanto o Sigilbox está aberto';

  @override
  String get themeSigilDark => 'Sigil escuro';

  @override
  String get themeAmoled => 'Preto amoled';

  @override
  String get themePaperLight => 'Papel claro';

  @override
  String get themeDusk => 'Crepúsculo';

  @override
  String get themeContrast => 'Alto contraste';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get accentCopper => 'Cobre';

  @override
  String get accentAmber => 'Âmbar';

  @override
  String get accentRose => 'Rosa';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentIndigo => 'Índigo';

  @override
  String get accentAzure => 'Azul-celeste';

  @override
  String get accentTeal => 'Verde-azulado';

  @override
  String get accentGreen => 'Verde';

  @override
  String get accentLime => 'Lima';

  @override
  String get accentGraphite => 'Grafite';

  @override
  String get accentCustom => 'Personalizado';

  @override
  String get fontSameAsInterface => 'Igual à interface';

  @override
  String get densityCompact => 'Compacta';

  @override
  String get densityComfortable => 'Confortável';

  @override
  String get densitySpacious => 'Espaçosa';

  @override
  String get sizeSmall => 'Pequeno';

  @override
  String get sizeMedium => 'Médio';

  @override
  String get sizeLarge => 'Grande';

  @override
  String get sizeXlarge => 'Extra grande';

  @override
  String get cornerSharp => 'Reto';

  @override
  String get cornerRounded => 'Arredondado';

  @override
  String get cornerRound => 'Circular';

  @override
  String get motionSystem => 'Sistema';

  @override
  String get motionReduce => 'Reduzir';

  @override
  String get motionFull => 'Completo';

  @override
  String get appearancePreview => 'Prévia';

  @override
  String get appearancePreviewNote =>
      'Seus códigos e configurações usam estas cores e fontes em tudo, inclusive na tela de bloqueio.';

  @override
  String get accentAdjusted => 'Ajustado para legibilidade';

  @override
  String get themeSection => 'Tema';

  @override
  String get accentSection => 'Destaque';

  @override
  String get interfaceFont => 'Fonte da interface';

  @override
  String get codeFontTile => 'Fonte dos códigos';

  @override
  String textSize(int percent) {
    return 'Tamanho do texto $percent%';
  }

  @override
  String get reset => 'Redefinir';

  @override
  String get densityTile => 'Densidade';

  @override
  String get codeSizeTile => 'Tamanho do código';

  @override
  String get cornersTile => 'Cantos';

  @override
  String get motionTile => 'Animações';

  @override
  String get countdownRings => 'Anéis de contagem regressiva';

  @override
  String get resetAppearance => 'Redefinir aparência';

  @override
  String get resetAppearanceBody =>
      'Tema, destaque, fontes, tamanhos e densidade voltam aos padrões.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Tema $name';
  }

  @override
  String get formAccount => 'Conta';

  @override
  String get formAddWebsite => 'Adicionar site';

  @override
  String get formAlgorithm => 'Algoritmo';

  @override
  String get formAlreadyListed => 'Já está na lista';

  @override
  String get formMaxWebsites => 'No máximo 5 sites por conta';

  @override
  String get formCounter => 'Contador';

  @override
  String get formDeviceId => 'ID do dispositivo';

  @override
  String get formDigits => 'Dígitos';

  @override
  String get formEditTitle => 'Editar conta';

  @override
  String get formGroup => 'Grupo';

  @override
  String get formWebsitesHint =>
      'Hosts que um navegador vinculado pode usar, como example.com';

  @override
  String get formIdentitySecret => 'Segredo de identidade';

  @override
  String get formIssuer => 'Emissor';

  @override
  String get formDeviceIdHint => 'Parece android: seguido de um UUID';

  @override
  String get formIconHint => 'Escolhido pelo nome, ou escolha uma letra';

  @override
  String get formNeededForConfirmations => 'Necessário para confirmações';

  @override
  String get formNote => 'Nota';

  @override
  String get formPeriod => 'Período';

  @override
  String get formRevocationCode => 'Código de revogação';

  @override
  String get formSecret => 'Segredo';

  @override
  String get formSharedSecret => 'Segredo compartilhado';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Esse não é um nome de host válido';

  @override
  String get formType => 'Tipo';

  @override
  String get formWebsites => 'Sites';

  @override
  String formAutoService(String service) {
    return 'Auto, $service';
  }

  @override
  String get formAutoLetter => 'Auto, letra';

  @override
  String get iconLetterShort => 'Letra';

  @override
  String get hexColor => 'Cor hexadecimal';

  @override
  String get hexColorHint => 'Use seis dígitos hex, como d7a15e';

  @override
  String get useThisColor => 'Usar esta cor';

  @override
  String get lightness => 'Luminosidade';

  @override
  String accentSemantics(String label) {
    return 'Destaque $label';
  }

  @override
  String get vaultFileUnreadable => 'Não foi possível ler o arquivo do cofre';

  @override
  String get passphraseRequiredBrowser =>
      'Uma frase-senha é necessária no navegador';

  @override
  String get vaultCreateFailed => 'Não foi possível criar o cofre';

  @override
  String get fileOpenFailed => 'Não foi possível abrir esse arquivo';

  @override
  String get fileSaveFailed => 'Não foi possível salvar o arquivo';

  @override
  String get unlockFirst => 'Desbloqueie o cofre primeiro';

  @override
  String get setPinOrPasswordFirst => 'Defina primeiro um PIN ou senha';

  @override
  String get deviceNoHardwareKey =>
      'Este dispositivo não consegue se comunicar com uma chave física';

  @override
  String get touchCurrentHardwareKey => 'Toque na chave física atual';

  @override
  String get noHardwareEnrolled => 'Nenhuma chave física registrada';

  @override
  String get typeEraseConfirm => 'Digite ERASE para confirmar';

  @override
  String get vaultMissing => 'O cofre está faltando';

  @override
  String get currentPassphraseMismatch => 'A frase-senha atual não confere';

  @override
  String get browserVaultNeedsPassphrase =>
      'O cofre do navegador precisa de uma frase-senha';

  @override
  String get noPassphraseSet => 'Nenhuma frase-senha definida';

  @override
  String get removeHardwareFirst => 'Remova primeiro a chave física';

  @override
  String get setVaultPinFirst => 'Defina primeiro um PIN do cofre';

  @override
  String get duressPinLength => 'O PIN de coerção deve ter de 4 a 12 dígitos';

  @override
  String get duressPinDifferent => 'Escolha um PIN diferente do PIN do cofre';

  @override
  String get duressPinAlreadySet => 'Esse PIN de coerção já está definido';

  @override
  String get setPinBeforeDisguise => 'Defina um PIN antes de disfarçar o app';

  @override
  String get calculatorNeedsNumericPin =>
      'O disfarce de calculadora precisa de um PIN numérico';

  @override
  String get passwordLengthError => 'A senha deve ter de 8 a 128 caracteres';

  @override
  String get saveFailedKeepsMemory =>
      'Não foi possível salvar suas alterações. Elas ficam na memória até que o cofre possa ser gravado. Tente novamente ou exporte um backup.';

  @override
  String get steamConfirmationTitle => 'Confirmação Steam';

  @override
  String get browserApprovalAlert =>
      'Um navegador vinculado está pedindo aprovação';

  @override
  String steamConfirmationWaiting(String who) {
    return 'Uma confirmação está esperando por $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# confirmações Steam esperando.',
      one: '# confirmação Steam esperando.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'A chave do cofre está faltando. Importe um backup para restaurá-la';

  @override
  String get vaultUnreadableRestore =>
      'Não foi possível ler o arquivo do cofre. Importe um backup para restaurá-lo.';

  @override
  String get backupErrorFolderMissing => 'A pasta de backup está faltando';

  @override
  String get backupErrorPermission =>
      'O app perdeu a permissão de escrever na pasta de backup';

  @override
  String get backupErrorVerify =>
      'O backup não pôde ser verificado após a gravação';

  @override
  String get backupErrorWrite => 'Não foi possível gravar o backup';

  @override
  String get importTooMany => 'Esse arquivo tem contas demais';

  @override
  String get importUnreadable => 'Não foi possível ler esse arquivo';

  @override
  String get importFileTooLarge => 'Esse arquivo é grande demais';

  @override
  String get importNeedsHardwareKey =>
      'Esse backup precisa da chave física com que foi gravado';

  @override
  String get importWrongPassword => 'Essa senha não abriu o backup';

  @override
  String get importFileEmpty => 'Esse arquivo está vazio';

  @override
  String get importImageTooLarge => 'Essa imagem é grande demais';

  @override
  String get importNoQr => 'Nenhum código QR encontrado nessa imagem';

  @override
  String get importQrNotAccount => 'Esse código QR não é um link de conta';

  @override
  String get importBackupNoAccounts => 'O backup não tem contas';

  @override
  String get importFormatUnsupported =>
      'Esse formato de arquivo não é suportado';

  @override
  String get importNoLinks => 'Nenhum link de conta encontrado';

  @override
  String get importNoAccounts => 'Nenhuma conta encontrada';

  @override
  String get importMigrationNoData => 'O link de migração não tinha dados';

  @override
  String get importNotOtpauth => 'O link não é um link otpauth';

  @override
  String get importNoSecret => 'O link não tem segredo';

  @override
  String get importMigrationNoAccounts => 'O link de migração não tinha contas';

  @override
  String get importMigrationNoSecret =>
      'A entrada de migração não tinha segredo';

  @override
  String get importAegisIncomplete => 'Esse arquivo Aegis está incompleto';

  @override
  String get importAegisNoSlot => 'Esse arquivo Aegis não tem slot de senha';

  @override
  String get importAegisUnsupported =>
      'Esse arquivo Aegis usa parâmetros não suportados';

  @override
  String get importAegisNoAccounts => 'Esse arquivo Aegis não tem contas';

  @override
  String get importTwofasIncomplete => 'Esse arquivo 2FAS está incompleto';

  @override
  String get importTwofasNoAccounts => 'Esse arquivo 2FAS não tem contas';

  @override
  String get importBitwardenLocked =>
      'Esta exportação Bitwarden está presa à conta dela. Exporte um arquivo protegido por senha em vez disso';

  @override
  String get importBitwardenUnsupported =>
      'Esse arquivo Bitwarden usa parâmetros não suportados';

  @override
  String get importBitwardenUnknownKdf =>
      'Esse arquivo Bitwarden usa uma derivação de chave desconhecida';

  @override
  String get importBitwardenIncomplete =>
      'Esse arquivo Bitwarden está incompleto';

  @override
  String get importBitwardenNoCodes =>
      'Esse arquivo Bitwarden não tem contas com códigos';

  @override
  String get importBitwardenEncType =>
      'Esse arquivo Bitwarden usa um tipo de criptografia não suportado';

  @override
  String get importTruncated => 'Esse arquivo está truncado';

  @override
  String get importProtonNoAccounts => 'Esse backup Proton não tem contas';

  @override
  String get importProtonIncomplete => 'Esse backup Proton está incompleto';

  @override
  String get importProtonVersion =>
      'Essa versão de backup Proton não é suportada';

  @override
  String get importLinkSkipped => 'Um link que não pôde ser lido foi ignorado';

  @override
  String get importFmtSigilbox => 'Backups e arquivos semente do Sigilbox';

  @override
  String get importFmtAegis => 'Aegis, simples e criptografado';

  @override
  String get importFmtAndotp => 'andOTP, simples e criptografado';

  @override
  String get importFmtTwofas => '2FAS, simples e criptografado';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), simples e criptografado';

  @override
  String get importFmtProton => 'Proton Authenticator, simples e criptografado';

  @override
  String get importFmtBitwarden =>
      'Bitwarden JSON, simples e protegido por senha';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Links de migração do Google Authenticator';

  @override
  String get importFmtSteam => 'maFiles do Steam';

  @override
  String get importFmtOtpauth =>
      'Links otpauth e listas em texto simples (ente Auth, WinAuth e outros)';

  @override
  String get importFmtQr =>
      'Imagens de códigos QR (capturas e fotos de códigos de configuração)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Se o Steam pediu para você aprovar este login, aceite no app Steam. O Sigilbox espera aqui até o Steam responder.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'O Steam Guard agora vive no Sigilbox. O autenticador anterior vai parar de gerar códigos. Guarde o código de revogação em outro lugar.';

  @override
  String get stfRevocationCode => 'Código de revogação';

  @override
  String get stfRevocationCodeCopied => 'Código de revogação copiado';

  @override
  String get stcConfirmations => 'Confirmações';

  @override
  String get stcSteamStillNeedsTheSms =>
      'O Steam ainda precisa do código SMS antes de concluir este autenticador. O código de revogação está na tela de configuração.';

  @override
  String get stcFinishSetup => 'Concluir configuração';

  @override
  String get stcSetUpSteamGuard => 'Configurar Steam Guard';

  @override
  String get stcSignIn => 'Entrar';

  @override
  String get stcSignInAgain => 'Entrar novamente';

  @override
  String get stcAllow => 'Permitir';

  @override
  String get stcDeny => 'Negar';

  @override
  String get stcThatAccountIsNoLonger => 'Essa conta não está mais no cofre';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'O navegador não consegue contatar o Steam. Abra o Sigilbox em um telefone ou desktop para permitir ou negar confirmações. Os códigos continuam funcionando aqui.';

  @override
  String get stcNothingIsWaiting => 'Nada está esperando.';

  @override
  String get stcRefresh => 'Atualizar';

  @override
  String get stqApproveASignIn => 'Aprovar um login';

  @override
  String get stqScanQr => 'Escanear QR';

  @override
  String get stqLookUpSignIn => 'Buscar login';

  @override
  String get stqApproveAnother => 'Aprovar outro';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'O navegador não consegue contatar o Steam. Abra o Sigilbox em um telefone ou desktop para aprovar um login por QR. Os códigos continuam funcionando aqui.';

  @override
  String get stqThisNetworkHasSignedIn => 'Esta rede já fez login antes.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Permita ou negue o que o Steam está esperando para $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Escaneie o código QR que o Steam mostra no outro dispositivo. Isto faz login de $account lá. Verifique o lugar antes de permitir.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Entre uma vez para que o Sigilbox possa aprovar um login por QR de $account. A senha é enviada ao Steam e não é guardada.';
  }

  @override
  String get synScanTheQrCode => 'Escaneie o código QR';

  @override
  String get synPair => 'Vincular';

  @override
  String get synSyncNow => 'Sincronizar agora';

  @override
  String get synNameForExampleHome => 'Nome, por exemplo Casa';

  @override
  String get synPairedTheFirstSyncIs =>
      'Vinculado. A primeira sincronização está em andamento.';

  @override
  String get synApply => 'Aplicar';

  @override
  String get synNoPairedDevicesYet => 'Nenhum dispositivo vinculado ainda';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Desativa a sincronização e remove todos os vínculos';

  @override
  String get synNumbersMatch => 'Os números conferem';

  @override
  String get synShownToDevicesYouPair =>
      'Mostrado aos dispositivos que você vincula';

  @override
  String get synItWillNeedToPair =>
      'Ele precisará se vincular de novo antes de poder sincronizar.';

  @override
  String get synForgetDevice => 'Esquecer dispositivo?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'A sincronização copia todo o seu cofre, incluindo os tokens de login Steam, para os dispositivos que você vincula. É criptografada de ponta a ponta na sua rede local. Não há servidores nem nuvem. Só funciona enquanto o app está aberto e o cofre desbloqueado.';

  @override
  String get synAutoSync => 'Sincronização automática';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Todo o seu cofre, incluindo os tokens de login Steam, irá para os dispositivos que você vincula. Criptografado de ponta a ponta na sua rede local. Sem servidores, sem nuvem.';

  @override
  String get synSyncIsNotAvailableIn =>
      'A sincronização não está disponível no navegador. Use o app Android, Linux ou desktop.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Este número confere nos dois dispositivos?';

  @override
  String get synSync => 'Sincronização';

  @override
  String get synWhileAPairedDeviceIs =>
      'Enquanto um dispositivo vinculado estiver alcançável';

  @override
  String get synRemove => 'Remover';

  @override
  String get synShowCodeOnThisDevice => 'Mostrar código neste dispositivo';

  @override
  String get synTurnOnSync => 'Ativar sincronização?';

  @override
  String get synIgnore => 'Ignorar';

  @override
  String get synConnectByAddress => 'Conectar por endereço';

  @override
  String get synTurnOffSync => 'Desativar sincronização';

  @override
  String get synShowACodeOrEnter => 'Mostre um código ou digite um';

  @override
  String get synTrustThisNetwork => 'Confiar nesta rede';

  @override
  String get synForgetAllDevices => 'Esquecer todos os dispositivos';

  @override
  String get synApplyDeletions => 'Aplicar exclusões?';

  @override
  String get synNameOrLeaveEmptyTo => 'Nome, ou deixe vazio para pular';

  @override
  String get synEnterACode => 'Digite um código';

  @override
  String get synForget => 'Esquecer';

  @override
  String get synTurnOn => 'Ativar';

  @override
  String get synPairADevice => 'Vincular um dispositivo';

  @override
  String get synPairedDevicesAreKept =>
      'Os dispositivos vinculados são mantidos';

  @override
  String get brsForget => 'Esquecer';

  @override
  String get brsDoesThisNumberMatchIn => 'Este número confere na extensão?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Vinculado. O navegador já pode pedir códigos.';

  @override
  String get brsSixWordsOrAQr =>
      'Seis palavras ou um código QR, válido uma vez';

  @override
  String get brsRelayAddress => 'Endereço do relay';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Os navegadores deste dispositivo alcançam o app em 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Somente o código atual é enviado, dentro do canal criptografado. O segredo nunca sai do cofre.';

  @override
  String get brsPort => 'Porta';

  @override
  String get brsThisHostNameIsShown =>
      'Este nome de host é mostrado como punycode porque contém caracteres que podem imitar outras letras. Verifique com cuidado.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'A ponte de navegador precisa de um servidor local, que a versão web não consegue executar. Use o app de desktop ou móvel.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Nada ainda. Os pedidos aparecem aqui enquanto o app roda.';

  @override
  String get brsBrowserBridge => 'Ponte de navegador';

  @override
  String get brsLocal => 'Local';

  @override
  String get brsNoBrowsersPairedYet => 'Nenhum navegador vinculado ainda';

  @override
  String get brsDecline => 'Recusar';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry =>
      'A vinculação não terminou. Tente novamente.';

  @override
  String get brsBrowserExtension => 'Extensão de navegador';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Navegadores nas suas redes de sincronização confiáveis podem alcançar o app. Nunca em dados móveis ou VPN';

  @override
  String get brsPairABrowser => 'Vincular um navegador';

  @override
  String get brsTrustedNetworks => 'Redes confiáveis';

  @override
  String get synTurnOnSyncAction => 'Ativar sincronização';

  @override
  String get steamAccountInvalid => 'O nome da conta não é válido';

  @override
  String get steamPasswordInvalid => 'A senha não é válida';

  @override
  String get steamGuardCodeInvalid => 'O código Steam Guard não é válido';

  @override
  String get steamDeviceIdInvalid => 'O ID do dispositivo não é válido';

  @override
  String get steamSmsCodeInvalid => 'O código SMS não é válido';

  @override
  String get steamSmsRejected => 'Esse código SMS não foi aceito';

  @override
  String get steamActivateFailed => 'O Steam não ativou o autenticador';

  @override
  String get steamTimeMissing => 'O Steam não retornou a hora';

  @override
  String get steamQrNotSignin => 'Esse código QR não é um login Steam.';

  @override
  String get steamSigninRejected => 'O Steam não aceitou esse login.';

  @override
  String get steamConfirmationInvalid => 'A confirmação não é válida';

  @override
  String get steamSigninNotStarted => 'O login não começou';

  @override
  String get steamSharedSecretMissing =>
      'O segredo compartilhado está faltando';

  @override
  String get steamIdInvalid => 'O Steam ID não é válido';

  @override
  String get steamIdentitySecretMissing =>
      'O segredo de identidade está faltando';

  @override
  String get steamTimeInvalid => 'A hora não é válida';

  @override
  String get steamSessionMissing => 'A sessão Steam está faltando';

  @override
  String get steamKeyRejected => 'O Steam rejeitou a chave de login';

  @override
  String get steamPasswordTooLong => 'A senha é longa demais';

  @override
  String get steamEncryptionFailed => 'A criptografia da senha falhou';

  @override
  String get steamRefreshFailed => 'O Steam não renovou a sessão';

  @override
  String get steamQrRejected => 'O Steam rejeitou esse QR de login.';

  @override
  String get steamResponseRejected => 'A resposta do Steam foi rejeitada';

  @override
  String get steamAuthResponseRejected =>
      'A resposta do autenticador Steam foi rejeitada';

  @override
  String get steamSigninAgain => 'Entre novamente para carregar confirmações.';

  @override
  String get steamSigninUnfinished => 'O Steam não concluiu o login';

  @override
  String get steamUnreachable => 'Não foi possível contatar o Steam';

  @override
  String steamRequestRejected(String detail) {
    return 'O Steam rejeitou o pedido ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'O Steam já tem um autenticador nesta conta. Remova-o ou conclua o código SMS dele e tente novamente.';

  @override
  String get steamAskedAgain =>
      'O Steam pediu outro código de autenticador. Tente o código SMS novamente.';

  @override
  String get steamDidNotAdd =>
      'O Steam não adicionou o autenticador. Remova o antigo ou conclua o código SMS dele e tente novamente.';

  @override
  String get steamSigninUnfinishedApprove =>
      'O Steam não concluiu o login. Aprove-o no app Steam ou tente novamente.';

  @override
  String get steamNoConfirmations =>
      'O Steam não retornou confirmações. Entre novamente.';

  @override
  String get steamRateLimitSetup =>
      'O Steam está limitando a configuração do autenticador. Aguarde e tente novamente.';

  @override
  String get steamRateLimitApproval =>
      'O Steam está limitando a aprovação de logins. Aguarde e tente novamente.';

  @override
  String get steamQrExpired =>
      'Esse QR de login expirou. Atualize-o no outro dispositivo e escaneie de novo.';

  @override
  String get steamSessionExpiredSms =>
      'A sessão Steam expirou. Entre novamente e depois conclua o código SMS.';

  @override
  String get steamSessionExpiredQr =>
      'A sessão Steam expirou. Entre novamente e depois escaneie o código QR.';

  @override
  String get steamRequestUnfinished =>
      'O Steam não conseguiu concluir esse pedido';

  @override
  String get steamAuthRejected => 'O Steam rejeitou o pedido do autenticador';

  @override
  String get steamCodeMismatch =>
      'O código do autenticador não conferiu. Tente novamente.';

  @override
  String get steamAllowFailed => 'O Steam não permitiu a confirmação';

  @override
  String get steamDenyFailed => 'O Steam não negou a confirmação';

  @override
  String get steamSigninRejectedGeneric => 'O Steam rejeitou o login';

  @override
  String get steamAddressRejected => 'O endereço Steam foi rejeitado';

  @override
  String get steamRedirectRejected =>
      'O Steam redirecionou para fora do pedido';

  @override
  String get steamNativeOnly =>
      'O registro Steam, as confirmações e o login por QR rodam nos apps de telefone e desktop';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'A resposta do Steam era grande demais';

  @override
  String get steamUnreachableGeneric => 'Não foi possível contatar o Steam';

  @override
  String get steamAccountGone => 'Essa conta Steam não está mais no cofre';

  @override
  String get syncErrNotEnabled => 'A sincronização está desativada';

  @override
  String get syncErrLocked => 'Desbloqueie o cofre para sincronizar';

  @override
  String get syncErrNoNetwork => 'Nenhuma rede disponível';

  @override
  String get syncErrNetworkNotAllowed =>
      'Esta rede não é confiável para sincronizar';

  @override
  String get syncErrPeerNotFound => 'O outro dispositivo não foi encontrado';

  @override
  String get syncErrPeerUnreachable =>
      'Não foi possível alcançar o outro dispositivo';

  @override
  String get syncErrAuthFailed => 'O outro dispositivo não pôde ser verificado';

  @override
  String get syncErrVersionMismatch =>
      'O outro dispositivo roda uma versão incompatível';

  @override
  String get syncErrTimeout => 'A sincronização expirou';

  @override
  String get syncErrTooLarge => 'Os dados de sincronização eram grandes demais';

  @override
  String get syncErrMergeNeedsConfirm =>
      'A sincronização quer excluir muitas contas';

  @override
  String get syncErrPairingExpired => 'O código de vinculação expirou';

  @override
  String get syncErrPairingFailed => 'O código de vinculação não confere';

  @override
  String get syncErrCancelled => 'A sincronização foi cancelada';

  @override
  String get syncErrInternal => 'A sincronização falhou';

  @override
  String get syncHintNetworkNotAllowed =>
      'Confie nesta rede abaixo ou conecte-se a uma confiável';

  @override
  String get syncHintNoNetwork => 'Entre em uma rede wifi ou ethernet';

  @override
  String get syncPaused => 'Pausada';

  @override
  String get syncFailed => 'Sincronização falhou';

  @override
  String syncLastSync(String time) {
    return 'Última sincronização: $time';
  }

  @override
  String get syncNoSyncYet => 'Ainda não sincronizado';

  @override
  String get comfortAsk => 'Perguntar sempre';

  @override
  String get comfortActive => 'Só enquanto o Sigilbox está aberto e ativo';

  @override
  String get comfortUnlocked => 'Sempre que o cofre estiver desbloqueado';

  @override
  String get comfortAskSub =>
      'Cada pedido de código mostra um aviso de aprovação aqui';

  @override
  String get comfortActiveSub =>
      'Sites vinculados são respondidos automaticamente enquanto o app está em frente';

  @override
  String get comfortUnlockedSub =>
      'Sites vinculados são respondidos mesmo em segundo plano. Use isto apenas para um navegador em que você confia totalmente';

  @override
  String get brAuditCodeServed => 'código servido';

  @override
  String get brAuditLinkDenied => 'vínculo negado';

  @override
  String get brAuditLinked => 'vinculado';

  @override
  String get brAuditDeniedLocked => 'negado, cofre bloqueado';

  @override
  String get brAuditDeniedDeclined => 'negado, recusado';

  @override
  String get brAuditDeniedInactive => 'negado, inativo';

  @override
  String get brAuditDeniedUnlinked => 'negado, site não vinculado';

  @override
  String get brAuditDeniedRate => 'negado, limite de ritmo';

  @override
  String get brAuditDeniedUnsupported => 'negado, não suportado';

  @override
  String wordNumber(int n) {
    return 'palavra $n';
  }

  @override
  String pairingWith(String name) {
    return 'com $name';
  }

  @override
  String promptAccount(String label) {
    return 'Conta: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser quer vincular esta conta a:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser pede o código atual para usar em:';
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
    return 'A porta $port não está disponível neste dispositivo';
  }

  @override
  String get brLanBindFailed =>
      'O listener LAN não pôde se vincular nesta rede';

  @override
  String get disguiseSearchEvents => 'Buscar eventos';

  @override
  String get stfAccountNameLabel => 'Nome da conta';

  @override
  String get synDeviceName => 'Nome do dispositivo';

  @override
  String get synTrustNetworkAutoSync =>
      'Confiar nesta rede para sincronização automática?';

  @override
  String get brTurnOnBridge => 'Ativar a ponte de navegador?';

  @override
  String get brRelayAddress => 'Endereço do relay';

  @override
  String get brPairedBrowsers => 'Navegadores vinculados';

  @override
  String get brRecentRequests => 'Pedidos recentes';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Última sincronização: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# adicionados',
      one: '# adicionado',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# atualizados',
      one: '# atualizado',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# removidos',
      one: '# removido',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Sem alterações';

  @override
  String get synJustNow => 'Agora mesmo';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há # min',
      one: 'há # min',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há # h',
      one: 'há # h',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há # d',
      one: 'há # d',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O outro dispositivo apagou # contas. Aplique as mesmas exclusões aqui ou ignore-as.',
      one: 'O outro dispositivo apagou # conta. Aplique as mesmas exclusões aqui ou ignore-as.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Dispositivos emparelhados';

  @override
  String get synAllowedNetworks => 'Redes permitidas';

  @override
  String get synNetworkAlreadyTrusted => 'Esta rede já é confiável';

  @override
  String get synAutoSyncOnlyTrusted =>
      'A sincronização automática só funciona em redes confiáveis';

  @override
  String get synOnlyWifiEthernet =>
      'Disponível apenas em wifi ou ethernet, nunca em dados móveis ou VPN';

  @override
  String get synNetworkFallback => 'Rede';

  @override
  String get synCurrentNetwork => 'Rede atual';

  @override
  String get synTrusted => 'Confiável';

  @override
  String get synTurnOffHeader => 'Desativar';

  @override
  String get synReady => 'Pronto';

  @override
  String get synLookingForOther => 'Procurando o outro dispositivo';

  @override
  String get synSyncingState => 'Sincronizando';

  @override
  String get synOnTrustedNetwork => 'Em uma rede confiável';

  @override
  String get synPairingWorksNoTrust =>
      'O emparelhamento funciona nesta rede. A sincronização automática precisa de confiança.';

  @override
  String get synBothDevicesOpen =>
      'Os dois dispositivos devem estar abertos, desbloqueados e na mesma rede';

  @override
  String get synRemoveTrustedNetworkQ => 'Remover a rede confiável?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'A sincronização automática deixará de funcionar nesta rede.';

  @override
  String get synForgetAllDevicesQ => 'Esquecer todos os dispositivos?';

  @override
  String get synTurnOffSyncQ => 'Desativar a sincronização?';

  @override
  String get synEveryPairingRemoved =>
      'Todos os emparelhamentos são removidos. Os dispositivos precisarão emparelhar de novo.';

  @override
  String get synSyncStopsPairingsKept =>
      'A sincronização para. Os emparelhamentos ficam guardados para a próxima vez.';

  @override
  String get synForgetAll => 'Esquecer tudo';

  @override
  String get synTurnOffAction => 'Desativar';

  @override
  String get synWordsDoNotMatch =>
      'Essas palavras não correspondem a nenhum código de emparelhamento';

  @override
  String get synEnterAllSixWords =>
      'Digite as seis palavras separadas por espaços';

  @override
  String get synShowPairingCode => 'Mostrar código de emparelhamento';

  @override
  String get synEnterPairingCode => 'Digitar código de emparelhamento';

  @override
  String get synOrTypeSixWords =>
      'Ou digite as seis palavras separadas por espaços';

  @override
  String get synHostPortExample => 'host:porta, por exemplo 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Expira em $seconds s. O código funciona uma única vez.';
  }

  @override
  String get brTurnOnBody =>
      'Uma extensão de navegador emparelhada pode então pedir a este app os códigos das contas que você vincular a um site. Apenas um código de um site vinculado sai do app, para um navegador que você emparelhou, dentro de um canal criptografado. Nada mais é compartilhado.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'Quando $name pode obter códigos?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return 'Esquecer $name?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'O navegador é desemparelhado imediatamente e precisa emparelhar de novo para pedir códigos.';

  @override
  String get brBridgeIntroBody =>
      'A extensão de navegador do Sigilbox pode pedir a este app o código atual de uma conta que você vinculou a um site. Apenas um código de um site vinculado sai do app, somente para um navegador que você emparelhou, dentro de um canal criptografado. Segredos, contas e sites nunca são enviados.';

  @override
  String get brRelaySetAddressFirst =>
      'Através de um servidor relay que você hospeda. Configure primeiro o endereço';

  @override
  String brThroughRelayUrl(String url) {
    return 'Através de $url';
  }

  @override
  String get brNotSet => 'Não definido';

  @override
  String brEnterInExtension(int seconds) {
    return 'Digite-os na extensão. Expira em $seconds s. O código funciona uma única vez.';
  }

  @override
  String get brLinkWebsiteQ => 'Vincular um site?';

  @override
  String get brSendCodeQ => 'Enviar um código?';

  @override
  String get brLinkAction => 'Vincular';

  @override
  String get brSendOnce => 'Enviar uma vez';

  @override
  String get brPortHint => '1024 a 65535, padrão 47892';

  @override
  String get setNewPin => 'Novo PIN';

  @override
  String get setRemovePassphraseBody =>
      'O cofre não vai mais precisar de uma frase-senha neste dispositivo. Quem conseguir abrir o armazenamento do app pode conseguir abrir o cofre.';

  @override
  String get setRemoveHardwareBody =>
      'A chave de hardware não vai mais proteger este cofre. Apenas a frase-senha será necessária.';

  @override
  String get setRemoveDuressBody =>
      'O PIN de coação vai deixar de funcionar. Isso não apaga o cofre.';

  @override
  String get setupPinWeakBody =>
      'Quem copiar o arquivo do cofre pode adivinhar um PIN rapidamente. Uma senha ou uma chave de hardware é muito mais forte.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# contas prontas para importar',
      one: '# conta pronta para importar',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Entrar no Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Código do Steam Guard';

  @override
  String get stfWaitingForSteam => 'Aguardando o Steam';

  @override
  String get stfConfirmBySms => 'Confirmar por SMS';

  @override
  String get stfSteamGuardIsOn => 'O Steam Guard está ativado';

  @override
  String get stfWebCannotCall =>
      'O navegador não consegue chamar o Steam. Use o app de celular ou de desktop para ativar o Steam Guard e permitir confirmações. Os códigos que já estão no cofre continuam funcionando aqui.';

  @override
  String get stfMoveSteamGuardBody =>
      'Isso move o Steam Guard para este dispositivo. O Steam pode pedir um código de e-mail, um código do autenticador atual ou uma aprovação no app do Steam. A senha é enviada ao Steam e não é guardada.';

  @override
  String get stfSignInLoadBody =>
      'Entre para carregar as confirmações desta conta. A senha é enviada ao Steam e não é guardada.';

  @override
  String get stfHidePassword => 'Ocultar senha';

  @override
  String get stfShowPassword => 'Mostrar senha';

  @override
  String get stfEnterEmailCode =>
      'Digite o código que o Steam enviou por e-mail.';

  @override
  String get stfEnterAuthCode =>
      'Digite o código do autenticador que está ativo agora.';

  @override
  String get stfWriteRevocation =>
      'Anote o código de revogação antes de digitar o código SMS. O Steam o usa se você perder este dispositivo. O autenticador já está guardado no cofre.';

  @override
  String get stfSmsCode => 'Código SMS';

  @override
  String get stfSteamNoCode => 'O Steam não devolveu um código';

  @override
  String get stfSetupGone => 'A configuração do Steam não está mais no cofre';

  @override
  String get stcCannotConfirmYet =>
      'Esta conta pode gerar códigos, mas ainda não pode confirmar trocas. Ative o Steam Guard ou importe um maFile que inclua o identity secret e o device id.';

  @override
  String get stcConfirmationsForGuard =>
      'As confirmações são para contas do Steam Guard.';

  @override
  String get stcSignInOnceConfirmations =>
      'Entre uma vez para que o Sigilbox possa perguntar ao Steam o que está pendente. A sessão fica no cofre.';

  @override
  String get stqSignInOnceApprove =>
      'Entre uma vez para que o Sigilbox possa aprovar este login.';

  @override
  String get stqSharedSecretMissing => 'O shared secret está faltando';

  @override
  String get stqSignInLink => 'Link de login';

  @override
  String get stqCanFinish => 'O Steam pode concluir o login nesse dispositivo.';

  @override
  String get stqDenied => 'Esse login foi negado.';

  @override
  String get stqLocationMismatch =>
      'O local do login não corresponde a este dispositivo.';

  @override
  String get stqManyAttempts =>
      'O Steam viu muitas tentativas de login neste pedido.';

  @override
  String get stqNetworkNew => 'Esta rede nunca fez login antes.';

  @override
  String get stqSteamSignIn => 'Login no Steam';

  @override
  String get stqSteamClient => 'Cliente Steam';

  @override
  String get stqMobileApp => 'App móvel';

  @override
  String get stqUnknownDevice => 'Dispositivo desconhecido';

  @override
  String get bioUnlockSigilbox => 'Desbloquear o Sigilbox';
}
