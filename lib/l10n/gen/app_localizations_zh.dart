// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get back => '返回';

  @override
  String get next => '下一步';

  @override
  String get password => '密码';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get close => '关闭';

  @override
  String get done => '完成';

  @override
  String get unlock => '解锁';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => '输入您的密码短语';

  @override
  String get useBiometrics => '使用生物识别';

  @override
  String get useBiometricsUnlock => '使用生物识别解锁';

  @override
  String get biometricsLockedOut => '生物识别已锁定。请使用密码短语或稍后再试';

  @override
  String get biometricsFailed => '生物识别未能解锁保险库';

  @override
  String get hardwareKeyRequired => '需要硬件密钥';

  @override
  String get hardwareKeyNotRead => '无法读取硬件密钥';

  @override
  String get hardwareKeyTouch => '触摸硬件密钥';

  @override
  String get enterPasswordThenKey => '输入密码，然后触摸硬件密钥';

  @override
  String get enterPinThenKey => '输入 PIN,然后触摸硬件密钥';

  @override
  String get deviceCannotReadKey => '此设备无法读取硬件密钥';

  @override
  String get hardwareKeyTransportHint =>
      'Linux 和 Android 上使用 USB。Android 和 iOS 上使用 NFC。';

  @override
  String get passphraseMismatch => '密码短语不匹配';

  @override
  String get pinPadHint => '输入您的 PIN';

  @override
  String get setupWelcomeTitle => '保险库已密封';

  @override
  String get setupChooseLock => '选择锁';

  @override
  String get setupSetLock => '设置锁';

  @override
  String get setupChoosePin => '选择 PIN';

  @override
  String get setupEnterPinAgain => '再次输入 PIN';

  @override
  String get setupConfirmPassword => '确认密码';

  @override
  String get setupCreateVault => '创建保险库';

  @override
  String get setupPinsMismatch => 'PIN 不匹配';

  @override
  String get setupPasswordsMismatch => '密码不匹配';

  @override
  String get setupPinLength => 'PIN 必须为 6 至 12 位数字';

  @override
  String get setupAddAccount => '按您的方式添加账户';

  @override
  String get setupCodesStayHere => '验证码留在这里';

  @override
  String get setupImportBackup => '导入备份或导出文件';

  @override
  String get setupSkipForNow => '暂时跳过';

  @override
  String get setupStartAgain => '重新开始';

  @override
  String get importAccountsTitle => '导入账户';

  @override
  String get importAccountsBody => '添加到保险库,或替换所有已保存的账户。';

  @override
  String get importFinished => '导入完成。';

  @override
  String get importFileUnreadable => '无法读取该文件';

  @override
  String get backupPassword => '备份密码';

  @override
  String get chooseFile => '选择文件';

  @override
  String get continueButton => '继续';

  @override
  String get replace => '替换';

  @override
  String get supportedFormats => '支持的格式';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 # 个账户。',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已跳过 # 条记录。',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => '扫描二维码';

  @override
  String get cameraUnavailable => '相机不可用。请改为粘贴链接。';

  @override
  String get shareQrTitle => '以二维码分享';

  @override
  String get shareQrWarning => '任何扫描此码的人都能生成您的验证码。只向您自己的设备展示。';

  @override
  String get accountGone => '该账户已不存在';

  @override
  String get vaultOpenError => '无法打开保险库';

  @override
  String get startFreshTitle => '重新开始?';

  @override
  String get startFresh => '重新开始';

  @override
  String get startFreshDelete => '删除并重新开始';

  @override
  String get startFreshFromBackup => '从备份重新开始';

  @override
  String get addAccountTitle => '添加账户';

  @override
  String get addScanQr => '扫描二维码';

  @override
  String get addScanQrHint => '将相机对准设置二维码';

  @override
  String get addManual => '手动输入';

  @override
  String get addManualHint => '自己输入密钥和详细信息';

  @override
  String get addImportFile => '导入文件';

  @override
  String get addImportFileHint => '从其他应用导入账户';

  @override
  String get addImportImage => '导入二维码图片';

  @override
  String get addImportImageHint => '从截图或照片中读取设置二维码';

  @override
  String get addPasteLink => '粘贴链接';

  @override
  String get addPasteLinkHint => '使用剪贴板中的 otpauth 链接';

  @override
  String get addSteam => '设置 Steam Guard';

  @override
  String get addSteamHint => '将 Steam 令牌移到这里';

  @override
  String get vaultBrokenBody => '损坏的保险库文件将被永久删除。仅存在于其中的内容无法恢复。';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '# 秒后关闭',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'otpauth 链接';

  @override
  String get biometricInvalidated => '此设备上的生物识别已更改。请用密码短语解锁,然后重新启用生物识别解锁';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '# 秒后重试',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      '将密钥插入 Linux 或 Android 设备,或靠近 Android 或 iOS 手机。';

  @override
  String get importPickFileBody =>
      '选择从其他应用导出的文件。加密文件会要求输入其备份密码。Sigilbox 保险库副本和备份使用写入时生效的密码短语打开。';

  @override
  String enterBackupPasswordFor(String app) {
    return '输入 $app 的备份密码';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 个账户',
    );
    return '$_temp0';
  }

  @override
  String get add => '添加';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入完成。已跳过 # 条记录。',
    );
    return '$_temp0';
  }

  @override
  String get language => '语言';

  @override
  String get systemDefault => '系统语言';

  @override
  String get setupPinExplain =>
      'PIN 为 6 至 12 位数字。密码至少 8 个字符。在手机或桌面上可以跳过。浏览器保险库始终需要密码短语。';

  @override
  String get setupRestoreExplain => '导入备份或种子文件,然后选择新锁。此设备上已没有可读取的保险库。';

  @override
  String get setupAddExplain =>
      '扫描二维码、粘贴 otpauth 链接、输入密钥、导入备份,或在手机或桌面应用中注册 Steam Guard。';

  @override
  String get setupVaultExplain =>
      '密钥存放在 AES-256-GCM 保险库中。PIN 或密码用 Argon2id 包裹密钥,还可以要求 YubiKey。Android 会阻止截图,复制的验证码可以自动清除。';

  @override
  String get setupWelcomeBody =>
      'Sigilbox 在此设备上生成 TOTP、HOTP 和 Steam Guard 验证码。验证码留在这里。Steam 注册、确认和二维码登录仅在您发起时联系 Steam。';

  @override
  String get vaultEmptyTitle => '还没有账户';

  @override
  String get vaultEmptyBody => '添加 TOTP、HOTP 或 Steam Guard 账户。';

  @override
  String get vaultNoMatch => '无匹配结果';

  @override
  String get vaultNoMatchHint => '试试其他搜索或分组。';

  @override
  String get vaultAllAccounts => '所有账户';

  @override
  String get vaultFavorites => '收藏';

  @override
  String get vaultGroups => '分组';

  @override
  String get search => '搜索';

  @override
  String get searchShortcut => '搜索 (Ctrl+F)';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get settings => '设置';

  @override
  String get sync => '同步';

  @override
  String get import => '导入';

  @override
  String get lock => '锁定';

  @override
  String get lockShortcut => '锁定 (Ctrl+L)';

  @override
  String get addAccountShortcut => '添加账户 (Ctrl+N)';

  @override
  String get lockNeedsPin => '设置 PIN 后可用锁定';

  @override
  String get moreActions => '更多操作';

  @override
  String get edit => '编辑';

  @override
  String get shareAccount => '分享此账户';

  @override
  String get showQrCode => '显示二维码';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get deleteAccountBody => '这会从保险库中移除密钥。';

  @override
  String get shareQrBody => '二维码携带账户密钥。任何扫描它的人都能生成您的验证码。';

  @override
  String get pinToTop => '置顶';

  @override
  String get unpin => '取消置顶';

  @override
  String get nextCode => '下一个验证码';

  @override
  String get confirmations => '确认';

  @override
  String get approveSignIn => '批准登录';

  @override
  String get finishSteamSetup => '完成 Steam 设置';

  @override
  String get signInWithQr => '二维码登录';

  @override
  String get linkedWebsites => '关联网站';

  @override
  String get confirmPassphrase => '确认密码短语';

  @override
  String get passphrase => '密码短语';

  @override
  String get retry => '重试';

  @override
  String backupFailing(String error) {
    return '自动备份失败。$error';
  }

  @override
  String browserDomainsBody(String domains) {
    return '已配对的浏览器可以在以下网站请求此账户的验证码:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '验证码 # 秒后过期',
    );
    return '$_temp0';
  }

  @override
  String get on => '开';

  @override
  String get off => '关';

  @override
  String get chooseIcon => '选择图标';

  @override
  String get searchIcons => '搜索图标';

  @override
  String get iconAuto => '自动';

  @override
  String get iconLetter => '字母';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title。$line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 秒',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 分钟',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => '立即';

  @override
  String get autoLockNever => '从不';

  @override
  String get sortIssuer => '发行方';

  @override
  String get sortAccountName => '账户名';

  @override
  String get sortManual => '手动';

  @override
  String get launcherCalculator => '计算器';

  @override
  String get launcherCalendar => '日历';

  @override
  String get settingsTitle => '设置';

  @override
  String get secDisplay => '显示';

  @override
  String get secSecurity => '安全';

  @override
  String get secBackup => '备份与导入';

  @override
  String get secSync => '同步';

  @override
  String get secBrowser => '浏览器扩展';

  @override
  String get secAbout => '关于';

  @override
  String get appearanceTile => '外观';

  @override
  String get appearanceSubtitle => '主题、强调色、字体和大小';

  @override
  String get sortTile => '排序';

  @override
  String get hideCodesTile => '点击前隐藏验证码';

  @override
  String get keepAwakeTile => '保持屏幕常亮';

  @override
  String get vaultPassphrase => '保险库密码短语';

  @override
  String get passphraseType => '密码短语类型';

  @override
  String get changePassphrase => '更改密码短语';

  @override
  String get removePassphrase => '移除密码短语';

  @override
  String get passphraseUpdated => '密码短语已更新';

  @override
  String get passphraseRemoved => '密码短语已移除';

  @override
  String get currentPassphrase => '当前密码短语';

  @override
  String get newPassword => '新密码';

  @override
  String get atLeast8 => '至少 8 个字符';

  @override
  String get pinDigits => '4 至 12 位数字';

  @override
  String get pinWeakWarning => '复制保险库文件的人可以很快猜出 PIN。密码或硬件密钥要强大得多。';

  @override
  String get passwordsMismatch => '密码不匹配';

  @override
  String get entriesMismatch => '输入不匹配';

  @override
  String get confirmMismatch => '确认不匹配';

  @override
  String get repeat => '重复';

  @override
  String get current => '当前';

  @override
  String get autoLockTile => '自动锁定';

  @override
  String get biometricUnlock => '生物识别解锁';

  @override
  String get biometricSubtitle => '用指纹或人脸解锁。密钥保存在 Android Keystore 中';

  @override
  String get biometricStoreKey => '将保险库密钥存放在安全存储中';

  @override
  String get biometricHardwareConflict => '使用生物识别前请关闭硬件密钥';

  @override
  String get noBiometrics => '此设备没有生物识别';

  @override
  String get hardwareKeyEnroll => '注册硬件密钥';

  @override
  String get hardwareKeyEnrolled => '硬件密钥已注册';

  @override
  String get hardwareKeyRemoved => '硬件密钥已移除';

  @override
  String get hardwareKeyRemove => '移除硬件密钥';

  @override
  String get hardwareKeyReplace => '更换硬件密钥';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 插槽 2,通过 USB 或 NFC,外加 PIN 或密码';

  @override
  String get hardwareKeyTransport =>
      'Linux 和 Android 上使用 USB。Android 和 iOS 上使用 NFC';

  @override
  String get blockScreenshots => '阻止截图';

  @override
  String get blockScreenshotsAndroid => 'Android 阻止截图和屏幕录制';

  @override
  String get blockScreenshotsOther => '仅限 Android。其他平台在应用切换器中遮盖验证码';

  @override
  String get clipboardTile => '清除剪贴板';

  @override
  String get clipboardSection => '剪贴板';

  @override
  String get duressPin => '胁迫 PIN';

  @override
  String get duressPinSet => '设置胁迫 PIN';

  @override
  String get duressPinChange => '更改胁迫 PIN';

  @override
  String get duressPinRemove => '移除胁迫 PIN';

  @override
  String get duressPinSaved => '胁迫 PIN 已保存';

  @override
  String get duressPinWipes => '胁迫 PIN 会清空保险库';

  @override
  String get duressScreen => '胁迫界面';

  @override
  String get duressKeepDisguise => '伪装保持不动。只从备份恢复';

  @override
  String get disguiseTile => '伪装';

  @override
  String get disguiseSubtitle => '打开伪装,不显示验证码';

  @override
  String get launcherIcon => '应用图标';

  @override
  String launcherAppliedNote(String label) {
    return '$label。主屏幕可能需要片刻才会更新';
  }

  @override
  String get needsPinFirst => '请先设置 PIN 或密码';

  @override
  String get lockTile => '锁';

  @override
  String get processSandbox => '进程沙盒';

  @override
  String get autoBackups => '自动备份';

  @override
  String get backupCopyNote => '加密保险库的副本,由您的密码短语保护';

  @override
  String get backupNoPassphraseNote => '备份复制加密保险库,因此只能用密码短语读取。此保险库没有密码短语。';

  @override
  String get backupNeedFolder => '自动备份需要一个应用可写入的文件夹。在此平台上请使用导出。';

  @override
  String get backupNow => '立即备份';

  @override
  String get backupSaved => '备份已保存';

  @override
  String get backupVerified => '备份已写入并验证';

  @override
  String get backupFolderHint => '由于沙盒限制,请选择文档、下载或桌面中的文件夹';

  @override
  String get folderBad => '无法使用该文件夹';

  @override
  String get folderTile => '文件夹';

  @override
  String get frequencyTile => '频率';

  @override
  String get freqAfterChange => '每次更改后';

  @override
  String get freqDaily => '每天';

  @override
  String get freqWeekly => '每周';

  @override
  String get backupsToKeep => '保留的备份数';

  @override
  String get lastBackup => '上次备份';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name,$size';
  }

  @override
  String get noBackupYet => '尚未写入备份';

  @override
  String get notChosen => '未选择';

  @override
  String get exportEncrypted => '导出加密备份';

  @override
  String get exportSeed => '导出种子文件';

  @override
  String get seedSavedNote => '种子文件已保存。未加密';

  @override
  String get exportCancelled => '导出已取消';

  @override
  String get confirmExportTitle => '确认导出';

  @override
  String get confirmEraseTitle => '确认删除';

  @override
  String get confirmWipeTitle => '确认销毁';

  @override
  String get typeExport => '输入 EXPORT';

  @override
  String get typeErase => '输入 ERASE';

  @override
  String get typeWipe => '输入 WIPE';

  @override
  String get wipeNotEnabled => '销毁未启用';

  @override
  String get notEncryptedConfirm => '未加密。保存前请确认';

  @override
  String get eraseVault => '删除保险库';

  @override
  String get eraseVaultSubtitle => '删除所有账户并重新显示设置';

  @override
  String get eraseConfirmBody => '这会删除此设备上的所有账户。已保存的备份不会被删除。无法撤销。';

  @override
  String get erase => '删除';

  @override
  String get importTile => '导入';

  @override
  String get syncOff => '已关闭。在您的局域网中配对设备';

  @override
  String get syncOn => '已开启。设备在您的局域网中配对';

  @override
  String get bridgeTile => '浏览器桥';

  @override
  String get bridgeOff => '已关闭。允许已配对的浏览器请求验证码';

  @override
  String get bridgeOn => '已开启。已配对的浏览器可以为关联网站请求验证码';

  @override
  String get steamAlerts => 'Steam 确认提醒';

  @override
  String get steamAlertsSubtitle => '保险库解锁时提醒。锁定后检查停止。';

  @override
  String get needsAttention => '需要您注意';

  @override
  String get checking => '检查中';

  @override
  String get livePreviewNote => '实时预览,全局生效';

  @override
  String aboutVersion(String version) {
    return '版本 $version。Apache License 2.0。验证码在设备上生成。';
  }

  @override
  String get noneSet => '未设置';

  @override
  String get notAvailableBrowser => '浏览器中不可用';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 字节',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => '注册硬件密钥';

  @override
  String get whileAppOpen => 'Sigilbox 打开时';

  @override
  String get themeSigilDark => 'Sigil 深色';

  @override
  String get themeAmoled => '纯黑';

  @override
  String get themePaperLight => '纸白';

  @override
  String get themeDusk => '黄昏';

  @override
  String get themeContrast => '高对比度';

  @override
  String get themeSystem => '系统';

  @override
  String get accentCopper => '铜色';

  @override
  String get accentAmber => '琥珀';

  @override
  String get accentRose => '玫瑰';

  @override
  String get accentViolet => '紫罗兰';

  @override
  String get accentIndigo => '靛蓝';

  @override
  String get accentAzure => '天蓝';

  @override
  String get accentTeal => '青绿';

  @override
  String get accentGreen => '绿色';

  @override
  String get accentLime => '青柠';

  @override
  String get accentGraphite => '石墨';

  @override
  String get accentCustom => '自定义';

  @override
  String get fontSameAsInterface => '与界面相同';

  @override
  String get densityCompact => '紧凑';

  @override
  String get densityComfortable => '舒适';

  @override
  String get densitySpacious => '宽松';

  @override
  String get sizeSmall => '小';

  @override
  String get sizeMedium => '中';

  @override
  String get sizeLarge => '大';

  @override
  String get sizeXlarge => '特大';

  @override
  String get cornerSharp => '直角';

  @override
  String get cornerRounded => '圆角';

  @override
  String get cornerRound => '圆形';

  @override
  String get motionSystem => '系统';

  @override
  String get motionReduce => '减少';

  @override
  String get motionFull => '完整';

  @override
  String get appearancePreview => '预览';

  @override
  String get appearancePreviewNote => '您的验证码和设置在包括锁屏在内的所有地方都使用这些颜色和字体。';

  @override
  String get accentAdjusted => '已为可读性调整';

  @override
  String get themeSection => '主题';

  @override
  String get accentSection => '强调色';

  @override
  String get interfaceFont => '界面字体';

  @override
  String get codeFontTile => '验证码字体';

  @override
  String textSize(int percent) {
    return '文字大小 $percent%';
  }

  @override
  String get reset => '重置';

  @override
  String get densityTile => '密度';

  @override
  String get codeSizeTile => '验证码大小';

  @override
  String get cornersTile => '圆角';

  @override
  String get motionTile => '动画';

  @override
  String get countdownRings => '倒计时环';

  @override
  String get resetAppearance => '重置外观';

  @override
  String get resetAppearanceBody => '主题、强调色、字体、大小和密度恢复默认。';

  @override
  String themeSwatchSemantics(String name) {
    return '主题 $name';
  }

  @override
  String get formAccount => '账户';

  @override
  String get formAddWebsite => '添加网站';

  @override
  String get formAlgorithm => '算法';

  @override
  String get formAlreadyListed => '已在列表中';

  @override
  String get formMaxWebsites => '每个账户最多 5 个网站';

  @override
  String get formCounter => '计数器';

  @override
  String get formDeviceId => '设备 ID';

  @override
  String get formDigits => '位数';

  @override
  String get formEditTitle => '编辑账户';

  @override
  String get formGroup => '分组';

  @override
  String get formWebsitesHint => '已配对浏览器可使用的主机名,如 example.com';

  @override
  String get formIdentitySecret => '身份密钥';

  @override
  String get formIssuer => '发行方';

  @override
  String get formDeviceIdHint => '形如 android: 后跟 UUID';

  @override
  String get formIconHint => '按名称选择,或选择一个字母';

  @override
  String get formNeededForConfirmations => '确认时需要';

  @override
  String get formNote => '备注';

  @override
  String get formPeriod => '周期';

  @override
  String get formRevocationCode => '撤销码';

  @override
  String get formSecret => '密钥';

  @override
  String get formSharedSecret => '共享密钥';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => '这不是有效的主机名';

  @override
  String get formType => '类型';

  @override
  String get formWebsites => '网站';

  @override
  String formAutoService(String service) {
    return '自动,$service';
  }

  @override
  String get formAutoLetter => '自动,字母';

  @override
  String get iconLetterShort => '字母';

  @override
  String get hexColor => '十六进制颜色';

  @override
  String get hexColorHint => '使用六位十六进制,如 d7a15e';

  @override
  String get useThisColor => '使用此颜色';

  @override
  String get lightness => '亮度';

  @override
  String accentSemantics(String label) {
    return '强调色 $label';
  }

  @override
  String get vaultFileUnreadable => '无法读取保险库文件';

  @override
  String get passphraseRequiredBrowser => '浏览器中需要密码短语';

  @override
  String get vaultCreateFailed => '无法创建保险库';

  @override
  String get fileOpenFailed => '无法打开该文件';

  @override
  String get fileSaveFailed => '无法保存文件';

  @override
  String get unlockFirst => '请先解锁保险库';

  @override
  String get setPinOrPasswordFirst => '请先设置 PIN 或密码';

  @override
  String get deviceNoHardwareKey => '此设备无法与硬件密钥通信';

  @override
  String get touchCurrentHardwareKey => '触摸当前的硬件密钥';

  @override
  String get noHardwareEnrolled => '未注册硬件密钥';

  @override
  String get typeEraseConfirm => '输入 ERASE 确认';

  @override
  String get vaultMissing => '保险库缺失';

  @override
  String get currentPassphraseMismatch => '当前密码短语不匹配';

  @override
  String get browserVaultNeedsPassphrase => '浏览器保险库需要密码短语';

  @override
  String get noPassphraseSet => '未设置密码短语';

  @override
  String get removeHardwareFirst => '请先移除硬件密钥';

  @override
  String get setVaultPinFirst => '请先设置保险库 PIN';

  @override
  String get duressPinLength => '胁迫 PIN 必须为 4 至 12 位数字';

  @override
  String get duressPinDifferent => '请选择与保险库 PIN 不同的 PIN';

  @override
  String get duressPinAlreadySet => '该胁迫 PIN 已设置';

  @override
  String get setPinBeforeDisguise => '伪装应用前请先设置 PIN';

  @override
  String get calculatorNeedsNumericPin => '计算器伪装需要数字 PIN';

  @override
  String get passwordLengthError => '密码必须为 8 至 128 个字符';

  @override
  String get saveFailedKeepsMemory => '无法保存您的更改。更改会保留在内存中,直到保险库可以写入。请重试或导出备份。';

  @override
  String get steamConfirmationTitle => 'Steam 确认';

  @override
  String get browserApprovalAlert => '已配对的浏览器正在请求批准';

  @override
  String steamConfirmationWaiting(String who) {
    return '有一条确认正在等待 $who。';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 条 Steam 确认等待中。',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing => '保险库密钥缺失。导入备份以恢复';

  @override
  String get vaultUnreadableRestore => '无法读取保险库文件。导入备份以恢复。';

  @override
  String get backupErrorFolderMissing => '备份文件夹缺失';

  @override
  String get backupErrorPermission => '应用失去了写入备份文件夹的权限';

  @override
  String get backupErrorVerify => '备份写入后无法验证';

  @override
  String get backupErrorWrite => '无法写入备份';

  @override
  String get importTooMany => '该文件中的账户过多';

  @override
  String get importUnreadable => '无法读取该文件';

  @override
  String get importFileTooLarge => '该文件过大';

  @override
  String get importNeedsHardwareKey => '该备份需要写入时使用的硬件密钥';

  @override
  String get importWrongPassword => '该密码无法打开备份';

  @override
  String get importFileEmpty => '该文件为空';

  @override
  String get importImageTooLarge => '该图片过大';

  @override
  String get importNoQr => '该图片中未找到二维码';

  @override
  String get importQrNotAccount => '该二维码不是账户链接';

  @override
  String get importBackupNoAccounts => '备份中没有账户';

  @override
  String get importFormatUnsupported => '不支持该文件格式';

  @override
  String get importNoLinks => '未找到账户链接';

  @override
  String get importNoAccounts => '未找到账户';

  @override
  String get importMigrationNoData => '迁移链接中没有数据';

  @override
  String get importNotOtpauth => '该链接不是 otpauth 链接';

  @override
  String get importNoSecret => '链接中没有密钥';

  @override
  String get importMigrationNoAccounts => '迁移链接中没有账户';

  @override
  String get importMigrationNoSecret => '迁移条目中没有密钥';

  @override
  String get importAegisIncomplete => '该 Aegis 文件不完整';

  @override
  String get importAegisNoSlot => '该 Aegis 文件没有密码槽';

  @override
  String get importAegisUnsupported => '该 Aegis 文件使用了不支持的参数';

  @override
  String get importAegisNoAccounts => '该 Aegis 文件中没有账户';

  @override
  String get importTwofasIncomplete => '该 2FAS 文件不完整';

  @override
  String get importTwofasNoAccounts => '该 2FAS 文件中没有账户';

  @override
  String get importBitwardenLocked => '此 Bitwarden 导出绑定到其账户。请改为导出受密码保护的文件';

  @override
  String get importBitwardenUnsupported => '该 Bitwarden 文件使用了不支持的参数';

  @override
  String get importBitwardenUnknownKdf => '该 Bitwarden 文件使用了未知的密钥派生';

  @override
  String get importBitwardenIncomplete => '该 Bitwarden 文件不完整';

  @override
  String get importBitwardenNoCodes => '该 Bitwarden 文件中没有带验证码的账户';

  @override
  String get importBitwardenEncType => '该 Bitwarden 文件使用了不支持的加密类型';

  @override
  String get importTruncated => '该文件被截断';

  @override
  String get importProtonNoAccounts => '该 Proton 备份中没有账户';

  @override
  String get importProtonIncomplete => '该 Proton 备份不完整';

  @override
  String get importProtonVersion => '不支持该 Proton 备份版本';

  @override
  String get importLinkSkipped => '跳过了无法读取的链接';

  @override
  String get importFmtSigilbox => 'Sigilbox 备份和种子文件';

  @override
  String get importFmtAegis => 'Aegis,明文和加密';

  @override
  String get importFmtAndotp => 'andOTP,明文和加密';

  @override
  String get importFmtTwofas => '2FAS,明文和加密';

  @override
  String get importFmtStratum => 'Stratum (Authenticator Pro),明文和加密';

  @override
  String get importFmtProton => 'Proton Authenticator,明文和加密';

  @override
  String get importFmtBitwarden => 'Bitwarden JSON,明文和密码保护';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Google Authenticator 迁移链接';

  @override
  String get importFmtSteam => 'Steam maFiles';

  @override
  String get importFmtOtpauth => 'otpauth 链接和纯文本列表(ente Auth、WinAuth 等)';

  @override
  String get importFmtQr => '二维码图片(设置二维码的截图和照片)';

  @override
  String get stfIfSteamAskedYouTo =>
      '如果 Steam 要求您批准此次登录,请在 Steam 应用中批准。Sigilbox 会在此等待 Steam 回应。';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard 现在位于 Sigilbox。旧令牌将停止生成验证码。请将撤销码保存在别处。';

  @override
  String get stfRevocationCode => '撤销码';

  @override
  String get stfRevocationCodeCopied => '撤销码已复制';

  @override
  String get stcConfirmations => '确认';

  @override
  String get stcSteamStillNeedsTheSms => 'Steam 仍需要短信验证码才能完成此令牌。撤销码在设置屏幕上。';

  @override
  String get stcFinishSetup => '完成设置';

  @override
  String get stcSetUpSteamGuard => '设置 Steam Guard';

  @override
  String get stcSignIn => '登录';

  @override
  String get stcSignInAgain => '重新登录';

  @override
  String get stcAllow => '允许';

  @override
  String get stcDeny => '拒绝';

  @override
  String get stcThatAccountIsNoLonger => '该账户已不在保险库中';

  @override
  String get stcTheBrowserCannotCallSteam =>
      '浏览器无法联系 Steam。请在手机或桌面上打开 Sigilbox 来允许或拒绝确认。验证码仍在此正常工作。';

  @override
  String get stcNothingIsWaiting => '没有等待中的事项。';

  @override
  String get stcRefresh => '刷新';

  @override
  String get stqApproveASignIn => '批准登录';

  @override
  String get stqScanQr => '扫描二维码';

  @override
  String get stqLookUpSignIn => '查询登录';

  @override
  String get stqApproveAnother => '批准另一个';

  @override
  String get stqTheBrowserCannotCallSteam =>
      '浏览器无法联系 Steam。请在手机或桌面上打开 Sigilbox 来批准二维码登录。验证码仍在此正常工作。';

  @override
  String get stqThisNetworkHasSignedIn => '此网络之前登录过。';

  @override
  String stcAllowOrDenyFor(String account) {
    return '允许或拒绝 Steam 正在为 $account 等待的事项。';
  }

  @override
  String stqScanQrHint(String account) {
    return '扫描 Steam 在另一台设备上显示的二维码。这会让 $account 在那里登录。允许前请核对地点。';
  }

  @override
  String stqSignInOnceHint(String account) {
    return '登录一次,Sigilbox 才能批准 $account 的二维码登录。密码会发送给 Steam,不会被保存。';
  }

  @override
  String get synScanTheQrCode => '扫描二维码';

  @override
  String get synPair => '配对';

  @override
  String get synSyncNow => '立即同步';

  @override
  String get synNameForExampleHome => '名称,例如家';

  @override
  String get synPairedTheFirstSyncIs => '已配对。首次同步进行中。';

  @override
  String get synApply => '应用';

  @override
  String get synNoPairedDevicesYet => '还没有配对设备';

  @override
  String get synTurnsOffSyncAndRemoves => '关闭同步并移除所有配对';

  @override
  String get synNumbersMatch => '数字匹配';

  @override
  String get synShownToDevicesYouPair => '显示给您配对的设备';

  @override
  String get synItWillNeedToPair => '需要重新配对后才能同步。';

  @override
  String get synForgetDevice => '忘记设备?';

  @override
  String get synSyncCopiesYourWholeVault =>
      '同步会将您的整个保险库(包括 Steam 登录令牌)复制到您配对的设备。在您的局域网中端到端加密。没有服务器,没有云。仅在应用打开且保险库解锁时工作。';

  @override
  String get synAutoSync => '自动同步';

  @override
  String get synYourWholeVaultIncludingSteam =>
      '您的整个保险库(包括 Steam 登录令牌)将发送到您配对的设备。在您的局域网中端到端加密。没有服务器,没有云。';

  @override
  String get synSyncIsNotAvailableIn => '浏览器中无法同步。请使用 Android、Linux 或桌面应用。';

  @override
  String get synDoesThisNumberMatchOn => '两台设备上的数字是否匹配?';

  @override
  String get synSync => '同步';

  @override
  String get synWhileAPairedDeviceIs => '当配对设备可达时';

  @override
  String get synRemove => '移除';

  @override
  String get synShowCodeOnThisDevice => '在此设备上显示代码';

  @override
  String get synTurnOnSync => '开启同步?';

  @override
  String get synIgnore => '忽略';

  @override
  String get synConnectByAddress => '按地址连接';

  @override
  String get synTurnOffSync => '关闭同步';

  @override
  String get synShowACodeOrEnter => '显示一个代码或输入一个';

  @override
  String get synTrustThisNetwork => '信任此网络';

  @override
  String get synForgetAllDevices => '忘记所有设备';

  @override
  String get synApplyDeletions => '应用删除?';

  @override
  String get synNameOrLeaveEmptyTo => '名称,或留空跳过';

  @override
  String get synEnterACode => '输入代码';

  @override
  String get synForget => '忘记';

  @override
  String get synTurnOn => '开启';

  @override
  String get synPairADevice => '配对设备';

  @override
  String get synPairedDevicesAreKept => '配对设备会被保留';

  @override
  String get brsForget => '忘记';

  @override
  String get brsDoesThisNumberMatchIn => '此数字是否与扩展中的匹配?';

  @override
  String get brsPairedTheBrowserCanNow => '已配对。浏览器现在可以请求验证码。';

  @override
  String get brsSixWordsOrAQr => '六个单词或一个二维码,一次性有效';

  @override
  String get brsRelayAddress => 'Relay 地址';

  @override
  String get brsBrowsersOnThisDeviceReach => '此设备上的浏览器通过 127.0.0.1 连接应用';

  @override
  String get brsOnlyTheCurrentCodeIs => '只有当前验证码会在加密通道内发送。密钥永不离开保险库。';

  @override
  String get brsPort => '端口';

  @override
  String get brsThisHostNameIsShown =>
      '此主机名以 punycode 显示,因为它含有可能模仿其他字母的字符。请仔细核对。';

  @override
  String get brsTheBrowserBridgeNeedsA => '浏览器桥需要本地服务器,网页版无法运行。请使用桌面或移动应用。';

  @override
  String get brsNothingYetRequestsShowHere => '暂无。应用运行时请求会显示在这里。';

  @override
  String get brsBrowserBridge => '浏览器桥';

  @override
  String get brsLocal => '本地';

  @override
  String get brsNoBrowsersPairedYet => '还没有配对浏览器';

  @override
  String get brsDecline => '拒绝';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry => '配对未完成。请重试。';

  @override
  String get brsBrowserExtension => '浏览器扩展';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      '您受信任同步网络上的浏览器可以连接应用。绝不在移动数据或 VPN 上';

  @override
  String get brsPairABrowser => '配对浏览器';

  @override
  String get brsTrustedNetworks => '受信任网络';

  @override
  String get synTurnOnSyncAction => '开启同步';

  @override
  String get steamAccountInvalid => '账户名无效';

  @override
  String get steamPasswordInvalid => '密码无效';

  @override
  String get steamGuardCodeInvalid => 'Steam Guard 验证码无效';

  @override
  String get steamDeviceIdInvalid => '设备 ID 无效';

  @override
  String get steamSmsCodeInvalid => '短信验证码无效';

  @override
  String get steamSmsRejected => '该短信验证码未被接受';

  @override
  String get steamActivateFailed => 'Steam 未激活令牌';

  @override
  String get steamTimeMissing => 'Steam 未返回时间';

  @override
  String get steamQrNotSignin => '该二维码不是 Steam 登录。';

  @override
  String get steamSigninRejected => 'Steam 未接受该登录。';

  @override
  String get steamConfirmationInvalid => '确认无效';

  @override
  String get steamSigninNotStarted => '登录未开始';

  @override
  String get steamSharedSecretMissing => '共享密钥缺失';

  @override
  String get steamIdInvalid => 'Steam ID 无效';

  @override
  String get steamIdentitySecretMissing => '身份密钥缺失';

  @override
  String get steamTimeInvalid => '时间无效';

  @override
  String get steamSessionMissing => 'Steam 会话缺失';

  @override
  String get steamKeyRejected => 'Steam 拒绝了登录密钥';

  @override
  String get steamPasswordTooLong => '密码过长';

  @override
  String get steamEncryptionFailed => '密码加密失败';

  @override
  String get steamRefreshFailed => 'Steam 未刷新会话';

  @override
  String get steamQrRejected => 'Steam 拒绝了该登录二维码。';

  @override
  String get steamResponseRejected => 'Steam 的响应被拒绝';

  @override
  String get steamAuthResponseRejected => 'Steam 令牌的响应被拒绝';

  @override
  String get steamSigninAgain => '重新登录以加载确认。';

  @override
  String get steamSigninUnfinished => 'Steam 未完成登录';

  @override
  String get steamUnreachable => '无法联系 Steam';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam 拒绝了请求($detail)';
  }

  @override
  String get steamAlreadyHasAuth => '此账户已有 Steam 令牌。请移除它或完成其短信验证码后重试。';

  @override
  String get steamAskedAgain => 'Steam 又要求令牌验证码。请重试短信验证码。';

  @override
  String get steamDidNotAdd => 'Steam 未添加令牌。请移除旧令牌或完成其短信验证码后重试。';

  @override
  String get steamSigninUnfinishedApprove => 'Steam 未完成登录。请在 Steam 应用中批准或重试。';

  @override
  String get steamNoConfirmations => 'Steam 未返回确认。请重新登录。';

  @override
  String get steamRateLimitSetup => 'Steam 正在限制令牌设置。请稍后重试。';

  @override
  String get steamRateLimitApproval => 'Steam 正在限制登录批准。请稍后重试。';

  @override
  String get steamQrExpired => '该登录二维码已过期。请在另一台设备上刷新后重新扫描。';

  @override
  String get steamSessionExpiredSms => 'Steam 会话已过期。请重新登录,然后完成短信验证码。';

  @override
  String get steamSessionExpiredQr => 'Steam 会话已过期。请重新登录,然后扫描二维码。';

  @override
  String get steamRequestUnfinished => 'Steam 无法完成该请求';

  @override
  String get steamAuthRejected => 'Steam 拒绝了令牌请求';

  @override
  String get steamCodeMismatch => '令牌验证码不匹配。请重试。';

  @override
  String get steamAllowFailed => 'Steam 未能允许确认';

  @override
  String get steamDenyFailed => 'Steam 未能拒绝确认';

  @override
  String get steamSigninRejectedGeneric => 'Steam 拒绝了登录';

  @override
  String get steamAddressRejected => 'Steam 地址被拒绝';

  @override
  String get steamRedirectRejected => 'Steam 重定向到请求之外';

  @override
  String get steamNativeOnly => 'Steam 注册、确认和二维码登录在手机和桌面应用中运行';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Steam 的响应过大';

  @override
  String get steamUnreachableGeneric => '无法联系 Steam';

  @override
  String get steamAccountGone => '该 Steam 账户已不在保险库中';

  @override
  String get syncErrNotEnabled => '同步已关闭';

  @override
  String get syncErrLocked => '解锁保险库以同步';

  @override
  String get syncErrNoNetwork => '没有可用网络';

  @override
  String get syncErrNetworkNotAllowed => '此网络不被信任用于同步';

  @override
  String get syncErrPeerNotFound => '未找到另一台设备';

  @override
  String get syncErrPeerUnreachable => '无法连接另一台设备';

  @override
  String get syncErrAuthFailed => '无法验证另一台设备';

  @override
  String get syncErrVersionMismatch => '另一台设备运行不兼容的版本';

  @override
  String get syncErrTimeout => '同步超时';

  @override
  String get syncErrTooLarge => '同步数据过大';

  @override
  String get syncErrMergeNeedsConfirm => '同步想要删除很多账户';

  @override
  String get syncErrPairingExpired => '配对码已过期';

  @override
  String get syncErrPairingFailed => '配对码不匹配';

  @override
  String get syncErrCancelled => '同步已取消';

  @override
  String get syncErrInternal => '同步失败';

  @override
  String get syncHintNetworkNotAllowed => '在下方信任此网络或连接到受信任网络';

  @override
  String get syncHintNoNetwork => '连接到 wifi 或以太网';

  @override
  String get syncPaused => '已暂停';

  @override
  String get syncFailed => '同步失败';

  @override
  String syncLastSync(String time) {
    return '上次同步:$time';
  }

  @override
  String get syncNoSyncYet => '尚未同步';

  @override
  String get comfortAsk => '每次都问';

  @override
  String get comfortActive => '仅当 Sigilbox 打开且活跃时';

  @override
  String get comfortUnlocked => '只要保险库解锁';

  @override
  String get comfortAskSub => '每个验证码请求都会在此显示批准提示';

  @override
  String get comfortActiveSub => '应用在前台时自动回应关联网站';

  @override
  String get comfortUnlockedSub => '即使在后台也回应关联网站。仅对您完全信任的浏览器使用';

  @override
  String get brAuditCodeServed => '已提供验证码';

  @override
  String get brAuditLinkDenied => '关联被拒绝';

  @override
  String get brAuditLinked => '已关联';

  @override
  String get brAuditDeniedLocked => '已拒绝,保险库已锁定';

  @override
  String get brAuditDeniedDeclined => '已拒绝,被回绝';

  @override
  String get brAuditDeniedInactive => '已拒绝,不活跃';

  @override
  String get brAuditDeniedUnlinked => '已拒绝,网站未关联';

  @override
  String get brAuditDeniedRate => '已拒绝,频率限制';

  @override
  String get brAuditDeniedUnsupported => '已拒绝,不支持';

  @override
  String wordNumber(int n) {
    return '第 $n 个单词';
  }

  @override
  String pairingWith(String name) {
    return '与 $name';
  }

  @override
  String promptAccount(String label) {
    return '账户:$label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser 想将此账户关联到:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser 请求用于以下网站的当前验证码:';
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
    return '端口 $port 在此设备上不可用';
  }

  @override
  String get brLanBindFailed => 'LAN 监听器无法在此网络上绑定';

  @override
  String get disguiseSearchEvents => '搜索事件';

  @override
  String get stfAccountNameLabel => '账户名';

  @override
  String get synDeviceName => '设备名称';

  @override
  String get synTrustNetworkAutoSync => '信任此网络用于自动同步?';

  @override
  String get brTurnOnBridge => '开启浏览器桥?';

  @override
  String get brRelayAddress => 'Relay 地址';

  @override
  String get brPairedBrowsers => '已配对浏览器';

  @override
  String get brRecentRequests => '最近请求';

  @override
  String syncLastSyncFull(String time, String details) {
    return '上次同步:$time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 # 项',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已更新 # 项',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 # 项',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => '没有变化';

  @override
  String get synJustNow => '刚刚';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 分钟前',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 小时前',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 天前',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '另一台设备删除了 # 个账户。在此应用相同的删除，或忽略。',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => '已配对的设备';

  @override
  String get synAllowedNetworks => '允许的网络';

  @override
  String get synNetworkAlreadyTrusted => '此网络已受信任';

  @override
  String get synAutoSyncOnlyTrusted => '自动同步仅在受信任的网络中运行';

  @override
  String get synOnlyWifiEthernet => '仅在 wifi 或以太网下可用，绝不在蜂窝网络或 VPN 下';

  @override
  String get synNetworkFallback => '网络';

  @override
  String get synCurrentNetwork => '当前网络';

  @override
  String get synTrusted => '受信任';

  @override
  String get synTurnOffHeader => '关闭';

  @override
  String get synReady => '就绪';

  @override
  String get synLookingForOther => '正在寻找另一台设备';

  @override
  String get synSyncingState => '正在同步';

  @override
  String get synOnTrustedNetwork => '在受信任的网络中';

  @override
  String get synPairingWorksNoTrust => '配对可在此网络中进行。自动同步需要信任。';

  @override
  String get synBothDevicesOpen => '两台设备都必须打开、解锁并处于同一网络';

  @override
  String get synRemoveTrustedNetworkQ => '移除受信任的网络？';

  @override
  String get synAutoSyncNoLongerRuns => '自动同步将不再在此网络中运行。';

  @override
  String get synForgetAllDevicesQ => '忘记所有设备？';

  @override
  String get synTurnOffSyncQ => '关闭同步？';

  @override
  String get synEveryPairingRemoved => '所有配对都会被移除。设备需要重新配对。';

  @override
  String get synSyncStopsPairingsKept => '同步停止。配对会保留到下次。';

  @override
  String get synForgetAll => '全部忘记';

  @override
  String get synTurnOffAction => '关闭';

  @override
  String get synWordsDoNotMatch => '这些词与任何配对码都不匹配';

  @override
  String get synEnterAllSixWords => '输入全部六个词，用空格分隔';

  @override
  String get synShowPairingCode => '显示配对码';

  @override
  String get synEnterPairingCode => '输入配对码';

  @override
  String get synOrTypeSixWords => '或输入六个词，用空格分隔';

  @override
  String get synHostPortExample => '主机:端口，例如 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return '$seconds 秒后过期。该码只能使用一次。';
  }

  @override
  String get brTurnOnBody =>
      '已配对的浏览器扩展随后可以向此应用请求你链接到网站的账户验证码。只有已链接网站的验证码才会离开应用，发送到你配对的浏览器，并经过加密通道。不会共享任何其他内容。';

  @override
  String brWhenMayGetCodes(String name) {
    return '$name 何时可以获取验证码？';
  }

  @override
  String brForgetBrowserQ(String name) {
    return '忘记 $name？';
  }

  @override
  String get brBrowserUnpairedBody => '浏览器会立即解除配对，必须重新配对才能请求验证码。';

  @override
  String get brBridgeIntroBody =>
      'Sigilbox 浏览器扩展可以向此应用请求你链接到网站的账户当前验证码。只有已链接网站的验证码才会离开应用，只发送到你配对的浏览器，并经过加密通道。密钥、账户和网站绝不会被发送。';

  @override
  String get brRelaySetAddressFirst => '通过你自己托管的 relay 服务器。请先设置地址';

  @override
  String brThroughRelayUrl(String url) {
    return '通过 $url';
  }

  @override
  String get brNotSet => '未设置';

  @override
  String brEnterInExtension(int seconds) {
    return '在扩展中输入这些内容。$seconds 秒后过期。该码只能使用一次。';
  }

  @override
  String get brLinkWebsiteQ => '链接网站？';

  @override
  String get brSendCodeQ => '发送验证码？';

  @override
  String get brLinkAction => '链接';

  @override
  String get brSendOnce => '发送一次';

  @override
  String get brPortHint => '1024 到 65535，默认 47892';

  @override
  String get setNewPin => '新 PIN';

  @override
  String get setRemovePassphraseBody =>
      '此设备上的保险库将不再需要密码短语。任何能打开应用存储的人都可能打开保险库。';

  @override
  String get setRemoveHardwareBody => '硬件密钥将不再保护此保险库。只需要密码短语。';

  @override
  String get setRemoveDuressBody => '胁迫 PIN 将停止工作。这不会删除保险库。';

  @override
  String get setupPinWeakBody => '任何复制保险库文件的人都能很快猜出 PIN。密码或硬件密钥要强大得多。';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 个账户可以导入',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => '登录 Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Steam Guard 验证码';

  @override
  String get stfWaitingForSteam => '正在等待 Steam';

  @override
  String get stfConfirmBySms => '通过短信确认';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard 已开启';

  @override
  String get stfWebCannotCall =>
      '浏览器无法访问 Steam。请使用手机或桌面应用来启用 Steam Guard 并允许确认。保险库中已有的验证码仍可在此使用。';

  @override
  String get stfMoveSteamGuardBody =>
      '这会将 Steam Guard 转移到此设备。Steam 可能会要求邮箱验证码、当前验证器的验证码或 Steam 应用中的批准。密码会发送给 Steam，不会被存储。';

  @override
  String get stfSignInLoadBody => '登录以加载此账户的确认。密码会发送给 Steam，不会被存储。';

  @override
  String get stfHidePassword => '隐藏密码';

  @override
  String get stfShowPassword => '显示密码';

  @override
  String get stfEnterEmailCode => '输入 Steam 通过邮件发给你的验证码。';

  @override
  String get stfEnterAuthCode => '输入当前启用的验证器中的验证码。';

  @override
  String get stfWriteRevocation =>
      '输入短信验证码前，先记下撤销码。如果你丢失此设备，Steam 会用到它。验证器已保存在保险库中。';

  @override
  String get stfSmsCode => '短信验证码';

  @override
  String get stfSteamNoCode => 'Steam 没有返回验证码';

  @override
  String get stfSetupGone => 'Steam 设置已不在保险库中';

  @override
  String get stcCannotConfirmYet =>
      '此账户可以生成验证码，但还不能确认交易。请启用 Steam Guard，或导入包含 identity secret 和 device id 的 maFile。';

  @override
  String get stcConfirmationsForGuard => '确认功能适用于 Steam Guard 账户。';

  @override
  String get stcSignInOnceConfirmations =>
      '登录一次，Sigilbox 就能向 Steam 查询待处理事项。会话保存在保险库中。';

  @override
  String get stqSignInOnceApprove => '登录一次，Sigilbox 就能批准此次登录。';

  @override
  String get stqSharedSecretMissing => '缺少 shared secret';

  @override
  String get stqSignInLink => '登录链接';

  @override
  String get stqCanFinish => 'Steam 可以在那台设备上完成登录。';

  @override
  String get stqDenied => '该登录已被拒绝。';

  @override
  String get stqLocationMismatch => '登录位置与此设备不符。';

  @override
  String get stqManyAttempts => 'Steam 在此请求上检测到大量登录尝试。';

  @override
  String get stqNetworkNew => '此网络以前从未登录过。';

  @override
  String get stqSteamSignIn => 'Steam 登录';

  @override
  String get stqSteamClient => 'Steam 客户端';

  @override
  String get stqMobileApp => '移动应用';

  @override
  String get stqUnknownDevice => '未知设备';

  @override
  String get bioUnlockSigilbox => '解锁 Sigilbox';
}
