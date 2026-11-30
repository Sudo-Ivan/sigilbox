// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get back => '戻る';

  @override
  String get next => '次へ';

  @override
  String get password => 'パスワード';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get copy => 'コピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get close => '閉じる';

  @override
  String get done => '完了';

  @override
  String get unlock => 'ロック解除';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'パスフレーズを入力してください';

  @override
  String get useBiometrics => '生体認証を使用';

  @override
  String get useBiometricsUnlock => '生体認証でロック解除';

  @override
  String get biometricsLockedOut => '生体認証はロックされています。パスフレーズを使うか、後で再試行してください';

  @override
  String get biometricsFailed => '生体認証で金庫を開けませんでした';

  @override
  String get hardwareKeyRequired => 'ハードウェアキーが必要です';

  @override
  String get hardwareKeyNotRead => 'ハードウェアキーを読み取れませんでした';

  @override
  String get hardwareKeyTouch => 'ハードウェアキーにタッチしてください';

  @override
  String get enterPasswordThenKey => 'パスワードを入力し、ハードウェアキーにタッチしてください';

  @override
  String get enterPinThenKey => 'PINを入力し、ハードウェアキーにタッチしてください';

  @override
  String get deviceCannotReadKey => 'このデバイスではハードウェアキーを読み取れません';

  @override
  String get hardwareKeyTransportHint => 'LinuxとAndroidではUSB。AndroidとiOSではNFC。';

  @override
  String get passphraseMismatch => 'パスフレーズが一致しません';

  @override
  String get pinPadHint => 'PINを入力してください';

  @override
  String get setupWelcomeTitle => '金庫は封印されています';

  @override
  String get setupChooseLock => 'ロックを選択';

  @override
  String get setupSetLock => 'ロックを設定';

  @override
  String get setupChoosePin => 'PINを選択';

  @override
  String get setupEnterPinAgain => 'PINを再入力';

  @override
  String get setupConfirmPassword => 'パスワードの確認';

  @override
  String get setupCreateVault => '金庫を作成';

  @override
  String get setupPinsMismatch => 'PINが一致しません';

  @override
  String get setupPasswordsMismatch => 'パスワードが一致しません';

  @override
  String get setupPinLength => 'PINは6〜12桁にしてください';

  @override
  String get setupAddAccount => 'お好みの方法でアカウントを追加';

  @override
  String get setupCodesStayHere => 'コードはここに残ります';

  @override
  String get setupImportBackup => 'バックアップやエクスポートをインポート';

  @override
  String get setupSkipForNow => '今はスキップ';

  @override
  String get setupStartAgain => 'やり直す';

  @override
  String get importAccountsTitle => 'アカウントをインポート';

  @override
  String get importAccountsBody => '金庫に追加するか、保存済みのすべてのアカウントを置き換えます。';

  @override
  String get importFinished => 'インポートが完了しました。';

  @override
  String get importFileUnreadable => 'そのファイルを読み取れませんでした';

  @override
  String get backupPassword => 'バックアップのパスワード';

  @override
  String get chooseFile => 'ファイルを選択';

  @override
  String get continueButton => '続行';

  @override
  String get replace => '置き換え';

  @override
  String get supportedFormats => '対応フォーマット';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#件のアカウントをインポートしました。',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#件のエントリをスキップしました。',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'QRコードをスキャン';

  @override
  String get cameraUnavailable => 'カメラを使用できません。代わりにリンクを貼り付けてください。';

  @override
  String get shareQrTitle => 'QRコードで共有';

  @override
  String get shareQrWarning =>
      'これをスキャンした人は誰でもあなたのコードを生成できます。自分のデバイスにだけ見せてください。';

  @override
  String get accountGone => 'そのアカウントはもうありません';

  @override
  String get vaultOpenError => '金庫を開けませんでした';

  @override
  String get startFreshTitle => '最初からやり直しますか?';

  @override
  String get startFresh => '最初から';

  @override
  String get startFreshDelete => '削除して最初から';

  @override
  String get startFreshFromBackup => 'バックアップからやり直す';

  @override
  String get addAccountTitle => 'アカウントを追加';

  @override
  String get addScanQr => 'QRコードをスキャン';

  @override
  String get addScanQrHint => 'カメラを設定用コードに向けてください';

  @override
  String get addManual => '手動で入力';

  @override
  String get addManualHint => 'シークレットと詳細を自分で入力します';

  @override
  String get addImportFile => 'ファイルをインポート';

  @override
  String get addImportFileHint => '他のアプリからアカウントを取り込みます';

  @override
  String get addImportImage => 'QR画像をインポート';

  @override
  String get addImportImageHint => 'スクリーンショットや写真から設定用コードを読み取ります';

  @override
  String get addPasteLink => 'リンクを貼り付け';

  @override
  String get addPasteLinkHint => 'クリップボードのotpauthリンクを使います';

  @override
  String get addSteam => 'Steam Guardを設定';

  @override
  String get addSteamHint => 'Steam認証をここに移します';

  @override
  String get vaultBrokenBody => '壊れた金庫ファイルは完全に削除されます。そこにだけあったものは復元できません。';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '#秒後に閉じます',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'otpauthリンク';

  @override
  String get biometricInvalidated =>
      'このデバイスの生体認証が変わりました。パスフレーズでロック解除し、生体認証のロック解除を再度有効にしてください';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '#秒後に再試行してください',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'キーをLinuxまたはAndroidデバイスに挿すか、AndroidまたはiOSのスマホに近づけてください。';

  @override
  String get importPickFileBody =>
      '他のアプリからエクスポートしたファイルを選んでください。暗号化されたファイルはバックアップパスワードを求めます。Sigilbox金庫のコピーとバックアップは、書き込まれた時点のパスフレーズで開きます。';

  @override
  String enterBackupPasswordFor(String app) {
    return '$appのバックアップパスワードを入力してください';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#件のアカウント',
    );
    return '$_temp0';
  }

  @override
  String get add => '追加';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'インポートが完了しました。#件のエントリをスキップしました。',
    );
    return '$_temp0';
  }

  @override
  String get language => '言語';

  @override
  String get systemDefault => 'システムの言語';

  @override
  String get setupPinExplain =>
      'PINは6〜12桁です。パスワードは8文字以上です。スマホやデスクトップではスキップできます。ブラウザの金庫には常にパスフレーズが必要です。';

  @override
  String get setupRestoreExplain =>
      'バックアップまたはシードファイルをインポートし、新しいロックを選んでください。このデバイスには読み取れる金庫がもうありません。';

  @override
  String get setupAddExplain =>
      'QRコードをスキャン、otpauthリンクを貼り付け、シークレットを入力、バックアップをインポート、またはスマホやデスクトップアプリでSteam Guardを登録してください。';

  @override
  String get setupVaultExplain =>
      'シークレットはAES-256-GCMの金庫に入ります。PINまたはパスワードがArgon2idで鍵を包み、YubiKeyも要求できます。Androidはスクリーンショットをブロックし、コピーしたコードは自動で消去できます。';

  @override
  String get setupWelcomeBody =>
      'SigilboxはこのデバイスでTOTP、HOTP、Steam Guardのコードを生成します。コードはここに残ります。Steamの登録、確認、QRログインはあなたが始めたときだけSteamに接続します。';

  @override
  String get vaultEmptyTitle => 'まだアカウントがありません';

  @override
  String get vaultEmptyBody => 'TOTP、HOTP、Steam Guardのアカウントを追加してください。';

  @override
  String get vaultNoMatch => '一致するものがありません';

  @override
  String get vaultNoMatchHint => '別の検索やグループを試してください。';

  @override
  String get vaultAllAccounts => 'すべてのアカウント';

  @override
  String get vaultFavorites => 'お気に入り';

  @override
  String get vaultGroups => 'グループ';

  @override
  String get search => '検索';

  @override
  String get searchShortcut => '検索 (Ctrl+F)';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get settings => '設定';

  @override
  String get sync => '同期';

  @override
  String get import => 'インポート';

  @override
  String get lock => 'ロック';

  @override
  String get lockShortcut => 'ロック (Ctrl+L)';

  @override
  String get addAccountShortcut => 'アカウントを追加 (Ctrl+N)';

  @override
  String get lockNeedsPin => 'PINを設定するとロックを使えます';

  @override
  String get moreActions => 'その他の操作';

  @override
  String get edit => '編集';

  @override
  String get shareAccount => 'このアカウントを共有';

  @override
  String get showQrCode => 'QRコードを表示';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountBody => '金庫からシークレットを削除します。';

  @override
  String get shareQrBody =>
      'QRコードにはアカウントのシークレットが入っています。スキャンした人は誰でもあなたのコードを生成できます。';

  @override
  String get pinToTop => '上に固定';

  @override
  String get unpin => '固定を解除';

  @override
  String get nextCode => '次のコード';

  @override
  String get confirmations => '確認';

  @override
  String get approveSignIn => 'ログインを承認';

  @override
  String get finishSteamSetup => 'Steam設定を完了';

  @override
  String get signInWithQr => 'QRでログイン';

  @override
  String get linkedWebsites => 'リンク済みサイト';

  @override
  String get confirmPassphrase => 'パスフレーズの確認';

  @override
  String get passphrase => 'パスフレーズ';

  @override
  String get retry => '再試行';

  @override
  String backupFailing(String error) {
    return '自動バックアップに失敗しています。$error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'ペアリング済みブラウザは次のサイトでこのアカウントのコードを要求できます:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'コードは#秒で期限切れ',
    );
    return '$_temp0';
  }

  @override
  String get on => 'オン';

  @override
  String get off => 'オフ';

  @override
  String get chooseIcon => 'アイコンを選択';

  @override
  String get searchIcons => 'アイコンを検索';

  @override
  String get iconAuto => '自動';

  @override
  String get iconLetter => '文字';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title。$line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#秒',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#分',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'すぐに';

  @override
  String get autoLockNever => 'しない';

  @override
  String get sortIssuer => '発行者';

  @override
  String get sortAccountName => 'アカウント名';

  @override
  String get sortManual => '手動';

  @override
  String get launcherCalculator => '電卓';

  @override
  String get launcherCalendar => 'カレンダー';

  @override
  String get settingsTitle => '設定';

  @override
  String get secDisplay => '表示';

  @override
  String get secSecurity => 'セキュリティ';

  @override
  String get secBackup => 'バックアップとインポート';

  @override
  String get secSync => '同期';

  @override
  String get secBrowser => 'ブラウザ拡張';

  @override
  String get secAbout => '情報';

  @override
  String get appearanceTile => '外観';

  @override
  String get appearanceSubtitle => 'テーマ、アクセント、フォント、サイズ';

  @override
  String get sortTile => '並び順';

  @override
  String get hideCodesTile => 'タップするまでコードを隠す';

  @override
  String get keepAwakeTile => '画面を常時点灯';

  @override
  String get vaultPassphrase => '金庫のパスフレーズ';

  @override
  String get passphraseType => 'パスフレーズの種類';

  @override
  String get changePassphrase => 'パスフレーズを変更';

  @override
  String get removePassphrase => 'パスフレーズを削除';

  @override
  String get passphraseUpdated => 'パスフレーズを更新しました';

  @override
  String get passphraseRemoved => 'パスフレーズを削除しました';

  @override
  String get currentPassphrase => '現在のパスフレーズ';

  @override
  String get newPassword => '新しいパスワード';

  @override
  String get atLeast8 => '8文字以上';

  @override
  String get pinDigits => '4〜12桁';

  @override
  String get pinWeakWarning =>
      '金庫ファイルをコピーした人はPINをすぐ推測できます。パスワードやハードウェアキーのほうがはるかに強力です。';

  @override
  String get passwordsMismatch => 'パスワードが一致しません';

  @override
  String get entriesMismatch => '入力が一致しません';

  @override
  String get confirmMismatch => '確認が一致しません';

  @override
  String get repeat => '繰り返し';

  @override
  String get current => '現在';

  @override
  String get autoLockTile => '自動ロック';

  @override
  String get biometricUnlock => '生体認証ロック解除';

  @override
  String get biometricSubtitle => '指紋や顔で開きます。鍵はAndroid Keystoreに残ります';

  @override
  String get biometricStoreKey => '金庫の鍵を安全なストレージに保管します';

  @override
  String get biometricHardwareConflict => '生体認証を使う前にハードウェアキーをオフにしてください';

  @override
  String get noBiometrics => 'このデバイスには生体認証がありません';

  @override
  String get hardwareKeyEnroll => 'ハードウェアキーを登録';

  @override
  String get hardwareKeyEnrolled => 'ハードウェアキーを登録しました';

  @override
  String get hardwareKeyRemoved => 'ハードウェアキーを削除しました';

  @override
  String get hardwareKeyRemove => 'ハードウェアキーを削除';

  @override
  String get hardwareKeyReplace => 'ハードウェアキーを交換';

  @override
  String get hardwareKeySubtitle =>
      'スロット2のYubiKey HMAC-SHA1、USBまたはNFC経由、PINまたはパスワードに加えて';

  @override
  String get hardwareKeyTransport => 'LinuxとAndroidではUSB。AndroidとiOSではNFC';

  @override
  String get blockScreenshots => 'スクリーンショットをブロック';

  @override
  String get blockScreenshotsAndroid => 'Androidはスクリーンショットと画面録画をブロックします';

  @override
  String get blockScreenshotsOther => 'Androidのみ。他のプラットフォームではアプリ切り替えでコードを隠します';

  @override
  String get clipboardTile => 'クリップボードを消去';

  @override
  String get clipboardSection => 'クリップボード';

  @override
  String get duressPin => '脅迫PIN';

  @override
  String get duressPinSet => '脅迫PINを設定';

  @override
  String get duressPinChange => '脅迫PINを変更';

  @override
  String get duressPinRemove => '脅迫PINを削除';

  @override
  String get duressPinSaved => '脅迫PINを保存しました';

  @override
  String get duressPinWipes => '脅迫PINは金庫を消去します';

  @override
  String get duressScreen => '脅迫画面';

  @override
  String get duressKeepDisguise => '偽装はそのままです。バックアップからのみ復元してください';

  @override
  String get disguiseTile => '偽装';

  @override
  String get disguiseSubtitle => '偽装を開き、コードを表示しません';

  @override
  String get launcherIcon => 'アプリアイコン';

  @override
  String launcherAppliedNote(String label) {
    return '$label。ホーム画面の更新には少し時間がかかることがあります';
  }

  @override
  String get needsPinFirst => '先にPINまたはパスワードを設定してください';

  @override
  String get lockTile => 'ロック';

  @override
  String get processSandbox => 'プロセスサンドボックス';

  @override
  String get autoBackups => '自動バックアップ';

  @override
  String get backupCopyNote => '暗号化された金庫のコピー。パスフレーズで保護されています';

  @override
  String get backupNoPassphraseNote =>
      'バックアップは暗号化された金庫をコピーするため、パスフレーズがないと読めません。この金庫にはパスフレーズがありません。';

  @override
  String get backupNeedFolder =>
      '自動バックアップにはアプリが書き込めるフォルダが必要です。このプラットフォームではエクスポートを使ってください。';

  @override
  String get backupNow => '今すぐバックアップ';

  @override
  String get backupSaved => 'バックアップを保存しました';

  @override
  String get backupVerified => 'バックアップを書き込み、検証しました';

  @override
  String get backupFolderHint =>
      'サンドボックスのため、ドキュメント、ダウンロード、デスクトップ内のフォルダを選んでください';

  @override
  String get folderBad => 'そのフォルダは使えませんでした';

  @override
  String get folderTile => 'フォルダ';

  @override
  String get frequencyTile => '頻度';

  @override
  String get freqAfterChange => '変更のたび';

  @override
  String get freqDaily => '毎日';

  @override
  String get freqWeekly => '毎週';

  @override
  String get backupsToKeep => '保持するバックアップ数';

  @override
  String get lastBackup => '前回のバックアップ';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name、$size';
  }

  @override
  String get noBackupYet => 'まだバックアップは書き込まれていません';

  @override
  String get notChosen => '未選択';

  @override
  String get exportEncrypted => '暗号化バックアップをエクスポート';

  @override
  String get exportSeed => 'シードファイルをエクスポート';

  @override
  String get seedSavedNote => 'シードファイルを保存しました。暗号化されていません';

  @override
  String get exportCancelled => 'エクスポートをキャンセルしました';

  @override
  String get confirmExportTitle => 'エクスポートの確認';

  @override
  String get confirmEraseTitle => '消去の確認';

  @override
  String get confirmWipeTitle => '完全消去の確認';

  @override
  String get typeExport => 'EXPORTと入力';

  @override
  String get typeErase => 'ERASEと入力';

  @override
  String get typeWipe => 'WIPEと入力';

  @override
  String get wipeNotEnabled => '完全消去は有効になっていませんでした';

  @override
  String get notEncryptedConfirm => '暗号化されていません。保存前に確認してください';

  @override
  String get eraseVault => '金庫を消去';

  @override
  String get eraseVaultSubtitle => 'すべてのアカウントを削除し、設定を再表示します';

  @override
  String get eraseConfirmBody =>
      'このデバイス上のすべてのアカウントを削除します。保存済みのバックアップは削除されません。元に戻せません。';

  @override
  String get erase => '消去';

  @override
  String get importTile => 'インポート';

  @override
  String get syncOff => 'オフ。ローカルネットワークでデバイスをペアリング';

  @override
  String get syncOn => 'オン。デバイスはローカルネットワークでペアリングします';

  @override
  String get bridgeTile => 'ブラウザブリッジ';

  @override
  String get bridgeOff => 'オフ。ペアリング済みブラウザにコードの要求を許可';

  @override
  String get bridgeOn => 'オン。ペアリング済みブラウザはリンク済みサイトのコードを要求できます';

  @override
  String get steamAlerts => 'Steam確認アラート';

  @override
  String get steamAlertsSubtitle => '金庫が開いている間通知します。ロックされるとチェックは止まります。';

  @override
  String get needsAttention => '注意が必要です';

  @override
  String get checking => '確認中';

  @override
  String get livePreviewNote => 'ライブプレビュー、全体に適用されます';

  @override
  String aboutVersion(String version) {
    return 'バージョン$version。Apache License 2.0。コードはデバイス上で生成されます。';
  }

  @override
  String get noneSet => '未設定';

  @override
  String get notAvailableBrowser => 'ブラウザでは利用できません';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#バイト',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => 'ハードウェアキーを登録';

  @override
  String get whileAppOpen => 'Sigilboxが開いている間';

  @override
  String get themeSigilDark => 'Sigilダーク';

  @override
  String get themeAmoled => 'AMOLEDブラック';

  @override
  String get themePaperLight => 'ペーパーライト';

  @override
  String get themeDusk => '夕暮れ';

  @override
  String get themeContrast => 'ハイコントラスト';

  @override
  String get themeSystem => 'システム';

  @override
  String get accentCopper => 'カッパー';

  @override
  String get accentAmber => 'アンバー';

  @override
  String get accentRose => 'ローズ';

  @override
  String get accentViolet => 'バイオレット';

  @override
  String get accentIndigo => 'インディゴ';

  @override
  String get accentAzure => 'アズール';

  @override
  String get accentTeal => 'ティール';

  @override
  String get accentGreen => 'グリーン';

  @override
  String get accentLime => 'ライム';

  @override
  String get accentGraphite => 'グラファイト';

  @override
  String get accentCustom => 'カスタム';

  @override
  String get fontSameAsInterface => 'インターフェースと同じ';

  @override
  String get densityCompact => 'コンパクト';

  @override
  String get densityComfortable => '標準';

  @override
  String get densitySpacious => 'ゆったり';

  @override
  String get sizeSmall => '小';

  @override
  String get sizeMedium => '中';

  @override
  String get sizeLarge => '大';

  @override
  String get sizeXlarge => '特大';

  @override
  String get cornerSharp => '角張り';

  @override
  String get cornerRounded => '丸み';

  @override
  String get cornerRound => '円形';

  @override
  String get motionSystem => 'システム';

  @override
  String get motionReduce => '減らす';

  @override
  String get motionFull => 'フル';

  @override
  String get appearancePreview => 'プレビュー';

  @override
  String get appearancePreviewNote => 'コードと設定はロック画面を含めすべてでこれらの色とフォントを使います。';

  @override
  String get accentAdjusted => '読みやすさのため調整済み';

  @override
  String get themeSection => 'テーマ';

  @override
  String get accentSection => 'アクセント';

  @override
  String get interfaceFont => 'インターフェースフォント';

  @override
  String get codeFontTile => 'コードフォント';

  @override
  String textSize(int percent) {
    return '文字サイズ $percent%';
  }

  @override
  String get reset => 'リセット';

  @override
  String get densityTile => '密度';

  @override
  String get codeSizeTile => 'コードサイズ';

  @override
  String get cornersTile => '角';

  @override
  String get motionTile => 'アニメーション';

  @override
  String get countdownRings => 'カウントダウンリング';

  @override
  String get resetAppearance => '外観をリセット';

  @override
  String get resetAppearanceBody => 'テーマ、アクセント、フォント、サイズ、密度がデフォルトに戻ります。';

  @override
  String themeSwatchSemantics(String name) {
    return 'テーマ$name';
  }

  @override
  String get formAccount => 'アカウント';

  @override
  String get formAddWebsite => 'サイトを追加';

  @override
  String get formAlgorithm => 'アルゴリズム';

  @override
  String get formAlreadyListed => 'すでにリストにあります';

  @override
  String get formMaxWebsites => 'アカウントごと最大5サイト';

  @override
  String get formCounter => 'カウンター';

  @override
  String get formDeviceId => 'デバイスID';

  @override
  String get formDigits => '桁数';

  @override
  String get formEditTitle => 'アカウントを編集';

  @override
  String get formGroup => 'グループ';

  @override
  String get formWebsitesHint => 'ペアリング済みブラウザが使えるホスト名。例 example.com';

  @override
  String get formIdentitySecret => 'アイデンティティシークレット';

  @override
  String get formIssuer => '発行者';

  @override
  String get formDeviceIdHint => 'android: にUUIDが続く形です';

  @override
  String get formIconHint => '名前から選ばれます。文字も選べます';

  @override
  String get formNeededForConfirmations => '確認に必要です';

  @override
  String get formNote => 'メモ';

  @override
  String get formPeriod => '周期';

  @override
  String get formRevocationCode => '失効コード';

  @override
  String get formSecret => 'シークレット';

  @override
  String get formSharedSecret => '共有シークレット';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => '有効なホスト名ではありません';

  @override
  String get formType => '種類';

  @override
  String get formWebsites => 'サイト';

  @override
  String formAutoService(String service) {
    return '自動、$service';
  }

  @override
  String get formAutoLetter => '自動、文字';

  @override
  String get iconLetterShort => '文字';

  @override
  String get hexColor => '16進カラー';

  @override
  String get hexColorHint => 'd7a15eのような16進6桁を使ってください';

  @override
  String get useThisColor => 'この色を使う';

  @override
  String get lightness => '明るさ';

  @override
  String accentSemantics(String label) {
    return 'アクセント$label';
  }

  @override
  String get vaultFileUnreadable => '金庫ファイルを読み取れませんでした';

  @override
  String get passphraseRequiredBrowser => 'ブラウザではパスフレーズが必要です';

  @override
  String get vaultCreateFailed => '金庫を作成できませんでした';

  @override
  String get fileOpenFailed => 'そのファイルを開けませんでした';

  @override
  String get fileSaveFailed => 'ファイルを保存できませんでした';

  @override
  String get unlockFirst => '先に金庫のロックを解除してください';

  @override
  String get setPinOrPasswordFirst => '先にPINまたはパスワードを設定してください';

  @override
  String get deviceNoHardwareKey => 'このデバイスはハードウェアキーと通信できません';

  @override
  String get touchCurrentHardwareKey => '現在のハードウェアキーにタッチしてください';

  @override
  String get noHardwareEnrolled => '登録済みのハードウェアキーがありません';

  @override
  String get typeEraseConfirm => '確認のためERASEと入力してください';

  @override
  String get vaultMissing => '金庫がありません';

  @override
  String get currentPassphraseMismatch => '現在のパスフレーズが一致しません';

  @override
  String get browserVaultNeedsPassphrase => 'ブラウザの金庫にはパスフレーズが必要です';

  @override
  String get noPassphraseSet => 'パスフレーズが設定されていません';

  @override
  String get removeHardwareFirst => '先にハードウェアキーを削除してください';

  @override
  String get setVaultPinFirst => '先に金庫のPINを設定してください';

  @override
  String get duressPinLength => '脅迫PINは4〜12桁にしてください';

  @override
  String get duressPinDifferent => '金庫のPINとは違うPINを選んでください';

  @override
  String get duressPinAlreadySet => 'その脅迫PINはすでに設定されています';

  @override
  String get setPinBeforeDisguise => 'アプリを偽装する前にPINを設定してください';

  @override
  String get calculatorNeedsNumericPin => '電卓の偽装には数字のPINが必要です';

  @override
  String get passwordLengthError => 'パスワードは8〜128文字にしてください';

  @override
  String get saveFailedKeepsMemory =>
      '変更を保存できませんでした。金庫に書き込めるまでメモリに残ります。再試行するかバックアップをエクスポートしてください。';

  @override
  String get steamConfirmationTitle => 'Steam確認';

  @override
  String get browserApprovalAlert => 'ペアリング済みブラウザが承認を求めています';

  @override
  String steamConfirmationWaiting(String who) {
    return '$whoの確認が1件待っています。';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#件のSteam確認が待っています。',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing => '金庫の鍵がありません。バックアップをインポートして復元してください';

  @override
  String get vaultUnreadableRestore =>
      '金庫ファイルを読み取れませんでした。バックアップをインポートして復元してください。';

  @override
  String get backupErrorFolderMissing => 'バックアップフォルダがありません';

  @override
  String get backupErrorPermission => 'アプリはバックアップフォルダへの書き込み権限を失いました';

  @override
  String get backupErrorVerify => 'バックアップは書き込み後に検証できませんでした';

  @override
  String get backupErrorWrite => 'バックアップを書き込めませんでした';

  @override
  String get importTooMany => 'そのファイルにはアカウントが多すぎます';

  @override
  String get importUnreadable => 'そのファイルを読み取れませんでした';

  @override
  String get importFileTooLarge => 'そのファイルは大きすぎます';

  @override
  String get importNeedsHardwareKey => 'そのバックアップには書き込み時のハードウェアキーが必要です';

  @override
  String get importWrongPassword => 'そのパスワードではバックアップを開けませんでした';

  @override
  String get importFileEmpty => 'そのファイルは空です';

  @override
  String get importImageTooLarge => 'その画像は大きすぎます';

  @override
  String get importNoQr => 'その画像にQRコードが見つかりません';

  @override
  String get importQrNotAccount => 'そのQRコードはアカウントリンクではありません';

  @override
  String get importBackupNoAccounts => 'バックアップにアカウントがありません';

  @override
  String get importFormatUnsupported => 'そのファイル形式は未対応です';

  @override
  String get importNoLinks => 'アカウントリンクが見つかりません';

  @override
  String get importNoAccounts => 'アカウントが見つかりません';

  @override
  String get importMigrationNoData => '移行リンクにデータがありませんでした';

  @override
  String get importNotOtpauth => 'そのリンクはotpauthリンクではありません';

  @override
  String get importNoSecret => 'リンクにシークレットがありません';

  @override
  String get importMigrationNoAccounts => '移行リンクにアカウントがありませんでした';

  @override
  String get importMigrationNoSecret => '移行エントリにシークレットがありませんでした';

  @override
  String get importAegisIncomplete => 'そのAegisファイルは不完全です';

  @override
  String get importAegisNoSlot => 'そのAegisファイルにパスワードスロットがありません';

  @override
  String get importAegisUnsupported => 'そのAegisファイルは未対応のパラメータを使っています';

  @override
  String get importAegisNoAccounts => 'そのAegisファイルにアカウントがありません';

  @override
  String get importTwofasIncomplete => 'その2FASファイルは不完全です';

  @override
  String get importTwofasNoAccounts => 'その2FASファイルにアカウントがありません';

  @override
  String get importBitwardenLocked =>
      'このBitwardenエクスポートはアカウントに紐付いています。代わりにパスワード保護されたファイルをエクスポートしてください';

  @override
  String get importBitwardenUnsupported => 'そのBitwardenファイルは未対応のパラメータを使っています';

  @override
  String get importBitwardenUnknownKdf => 'そのBitwardenファイルは不明な鍵導出を使っています';

  @override
  String get importBitwardenIncomplete => 'そのBitwardenファイルは不完全です';

  @override
  String get importBitwardenNoCodes => 'そのBitwardenファイルにコード付きアカウントがありません';

  @override
  String get importBitwardenEncType => 'そのBitwardenファイルは未対応の暗号化タイプを使っています';

  @override
  String get importTruncated => 'そのファイルは途中で切れています';

  @override
  String get importProtonNoAccounts => 'そのProtonバックアップにアカウントがありません';

  @override
  String get importProtonIncomplete => 'そのProtonバックアップは不完全です';

  @override
  String get importProtonVersion => 'そのProtonバックアップのバージョンは未対応です';

  @override
  String get importLinkSkipped => '読み取れないリンクを1件スキップしました';

  @override
  String get importFmtSigilbox => 'Sigilboxのバックアップとシードファイル';

  @override
  String get importFmtAegis => 'Aegis、平文と暗号化';

  @override
  String get importFmtAndotp => 'andOTP、平文と暗号化';

  @override
  String get importFmtTwofas => '2FAS、平文と暗号化';

  @override
  String get importFmtStratum => 'Stratum (Authenticator Pro)、平文と暗号化';

  @override
  String get importFmtProton => 'Proton Authenticator、平文と暗号化';

  @override
  String get importFmtBitwarden => 'Bitwarden JSON、平文とパスワード保護';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Google Authenticatorの移行リンク';

  @override
  String get importFmtSteam => 'Steam maFiles';

  @override
  String get importFmtOtpauth => 'otpauthリンクと平文リスト(ente Auth、WinAuthなど)';

  @override
  String get importFmtQr => 'QRコード画像(設定コードのスクリーンショットや写真)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Steamがこのログインの承認を求めた場合は、Steamアプリで承認してください。SigilboxはSteamの応答をここで待ちます。';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam GuardはSigilboxに移りました。以前の認証はコード生成を停止します。失効コードは別の場所に保管してください。';

  @override
  String get stfRevocationCode => '失効コード';

  @override
  String get stfRevocationCodeCopied => '失効コードをコピーしました';

  @override
  String get stcConfirmations => '確認';

  @override
  String get stcSteamStillNeedsTheSms =>
      'この認証を完了するには、まだSteamのSMSコードが必要です。失効コードは設定画面にあります。';

  @override
  String get stcFinishSetup => '設定を完了';

  @override
  String get stcSetUpSteamGuard => 'Steam Guardを設定';

  @override
  String get stcSignIn => 'ログイン';

  @override
  String get stcSignInAgain => '再ログイン';

  @override
  String get stcAllow => '許可';

  @override
  String get stcDeny => '拒否';

  @override
  String get stcThatAccountIsNoLonger => 'そのアカウントは金庫にありません';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'ブラウザはSteamに接続できません。確認を許可または拒否するには、スマホかデスクトップでSigilboxを開いてください。コードはここで動き続けます。';

  @override
  String get stcNothingIsWaiting => '待っているものはありません。';

  @override
  String get stcRefresh => '更新';

  @override
  String get stqApproveASignIn => 'ログインを承認';

  @override
  String get stqScanQr => 'QRコードをスキャン';

  @override
  String get stqLookUpSignIn => 'ログインを照会';

  @override
  String get stqApproveAnother => '別のログインを承認';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'ブラウザはSteamに接続できません。QRログインを承認するには、スマホかデスクトップでSigilboxを開いてください。コードはここで動き続けます。';

  @override
  String get stqThisNetworkHasSignedIn => 'このネットワークは以前ログインしています。';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Steamが$accountについて待っていることを許可または拒否してください。';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Steamが他のデバイスに表示するQRコードをスキャンしてください。これで$accountがそこにログインします。許可する前に場所を確認してください。';
  }

  @override
  String stqSignInOnceHint(String account) {
    return '$accountのQRログインをSigilboxが承認できるよう、一度ログインしてください。パスワードはSteamに送信され、保存されません。';
  }

  @override
  String get synScanTheQrCode => 'QRコードをスキャン';

  @override
  String get synPair => 'ペアリング';

  @override
  String get synSyncNow => '今すぐ同期';

  @override
  String get synNameForExampleHome => '名前。例:自宅';

  @override
  String get synPairedTheFirstSyncIs => 'ペアリングしました。最初の同期が進行中です。';

  @override
  String get synApply => '適用';

  @override
  String get synNoPairedDevicesYet => 'まだペアリング済みデバイスがありません';

  @override
  String get synTurnsOffSyncAndRemoves => '同期をオフにし、すべてのペアリングを削除します';

  @override
  String get synNumbersMatch => '数字が一致します';

  @override
  String get synShownToDevicesYouPair => 'ペアリングするデバイスに表示されます';

  @override
  String get synItWillNeedToPair => '同期するには再度ペアリングが必要です。';

  @override
  String get synForgetDevice => 'デバイスを忘れますか?';

  @override
  String get synSyncCopiesYourWholeVault =>
      '同期はSteamログイントークンを含む金庫全体をペアリングしたデバイスにコピーします。ローカルネットワーク上でエンドツーエンド暗号化。サーバーなし、クラウドなし。アプリが開いていて金庫が開いている間だけ動作します。';

  @override
  String get synAutoSync => '自動同期';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Steamログイントークンを含む金庫全体がペアリングしたデバイスに送られます。ローカルネットワーク上でエンドツーエンド暗号化。サーバーなし、クラウドなし。';

  @override
  String get synSyncIsNotAvailableIn =>
      'ブラウザでは同期できません。Android、Linux、デスクトップアプリを使ってください。';

  @override
  String get synDoesThisNumberMatchOn => 'この数字は両方のデバイスで一致していますか?';

  @override
  String get synSync => '同期';

  @override
  String get synWhileAPairedDeviceIs => 'ペアリング済みデバイスに届く間';

  @override
  String get synRemove => '削除';

  @override
  String get synShowCodeOnThisDevice => 'このデバイスでコードを表示';

  @override
  String get synTurnOnSync => '同期をオンにしますか?';

  @override
  String get synIgnore => '無視';

  @override
  String get synConnectByAddress => 'アドレスで接続';

  @override
  String get synTurnOffSync => '同期をオフ';

  @override
  String get synShowACodeOrEnter => 'コードを表示するか入力してください';

  @override
  String get synTrustThisNetwork => 'このネットワークを信頼';

  @override
  String get synForgetAllDevices => 'すべてのデバイスを忘れる';

  @override
  String get synApplyDeletions => '削除を適用しますか?';

  @override
  String get synNameOrLeaveEmptyTo => '名前。スキップする場合は空のまま';

  @override
  String get synEnterACode => 'コードを入力';

  @override
  String get synForget => '忘れる';

  @override
  String get synTurnOn => 'オンにする';

  @override
  String get synPairADevice => 'デバイスをペアリング';

  @override
  String get synPairedDevicesAreKept => 'ペアリング済みデバイスは保持されます';

  @override
  String get brsForget => '忘れる';

  @override
  String get brsDoesThisNumberMatchIn => 'この数字は拡張機能と一致していますか?';

  @override
  String get brsPairedTheBrowserCanNow => 'ペアリングしました。ブラウザがコードを要求できるようになりました。';

  @override
  String get brsSixWordsOrAQr => '6つの単語かQRコード。1回限り有効';

  @override
  String get brsRelayAddress => 'リレーアドレス';

  @override
  String get brsBrowsersOnThisDeviceReach => 'このデバイスのブラウザは127.0.0.1でアプリに接続します';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      '現在のコードだけが暗号化チャネル内で送られます。シークレットが金庫を出ることはありません。';

  @override
  String get brsPort => 'ポート';

  @override
  String get brsThisHostNameIsShown =>
      'このホスト名は他の文字に見せかける可能性のある文字を含むためpunycodeで表示されています。注意深く確認してください。';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'ブラウザブリッジにはローカルサーバーが必要で、Web版では動かせません。デスクトップまたはモバイルアプリを使ってください。';

  @override
  String get brsNothingYetRequestsShowHere => 'まだありません。アプリの動作中、要求はここに表示されます。';

  @override
  String get brsBrowserBridge => 'ブラウザブリッジ';

  @override
  String get brsLocal => 'ローカル';

  @override
  String get brsNoBrowsersPairedYet => 'まだペアリング済みブラウザがありません';

  @override
  String get brsDecline => '辞退';

  @override
  String get brsRelay => 'リレー';

  @override
  String get brsPairingDidNotFinishTry => 'ペアリングが完了しませんでした。再試行してください。';

  @override
  String get brsBrowserExtension => 'ブラウザ拡張';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      '信頼済み同期ネットワーク上のブラウザはアプリに接続できます。モバイルデータやVPNでは決して使えません';

  @override
  String get brsPairABrowser => 'ブラウザをペアリング';

  @override
  String get brsTrustedNetworks => '信頼済みネットワーク';

  @override
  String get synTurnOnSyncAction => '同期をオンにする';

  @override
  String get steamAccountInvalid => 'アカウント名が無効です';

  @override
  String get steamPasswordInvalid => 'パスワードが無効です';

  @override
  String get steamGuardCodeInvalid => 'Steam Guardコードが無効です';

  @override
  String get steamDeviceIdInvalid => 'デバイスIDが無効です';

  @override
  String get steamSmsCodeInvalid => 'SMSコードが無効です';

  @override
  String get steamSmsRejected => 'そのSMSコードは受け付けられませんでした';

  @override
  String get steamActivateFailed => 'Steamは認証を有効にしませんでした';

  @override
  String get steamTimeMissing => 'Steamは時刻を返しませんでした';

  @override
  String get steamQrNotSignin => 'そのQRコードはSteamログインではありません。';

  @override
  String get steamSigninRejected => 'Steamはそのログインを受け付けませんでした。';

  @override
  String get steamConfirmationInvalid => '確認が無効です';

  @override
  String get steamSigninNotStarted => 'ログインが始まっていません';

  @override
  String get steamSharedSecretMissing => '共有シークレットがありません';

  @override
  String get steamIdInvalid => 'Steam IDが無効です';

  @override
  String get steamIdentitySecretMissing => 'アイデンティティシークレットがありません';

  @override
  String get steamTimeInvalid => '時刻が無効です';

  @override
  String get steamSessionMissing => 'Steamセッションがありません';

  @override
  String get steamKeyRejected => 'Steamはログインキーを拒否しました';

  @override
  String get steamPasswordTooLong => 'パスワードが長すぎます';

  @override
  String get steamEncryptionFailed => 'パスワードの暗号化に失敗しました';

  @override
  String get steamRefreshFailed => 'Steamはセッションを更新しませんでした';

  @override
  String get steamQrRejected => 'SteamはそのログインQRを拒否しました。';

  @override
  String get steamResponseRejected => 'Steamの応答が拒否されました';

  @override
  String get steamAuthResponseRejected => 'Steam認証の応答が拒否されました';

  @override
  String get steamSigninAgain => '確認を読み込むには再ログインしてください。';

  @override
  String get steamSigninUnfinished => 'Steamはログインを完了しませんでした';

  @override
  String get steamUnreachable => 'Steamに接続できませんでした';

  @override
  String steamRequestRejected(String detail) {
    return 'Steamはリクエストを拒否しました($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'このアカウントにはすでにSteam認証があります。削除するかSMSコードを完了してから再試行してください。';

  @override
  String get steamAskedAgain => 'Steamは再度認証コードを求めました。SMSコードをもう一度試してください。';

  @override
  String get steamDidNotAdd =>
      'Steamは認証を追加しませんでした。古い認証を削除するかSMSコードを完了してから再試行してください。';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steamはログインを完了しませんでした。Steamアプリで承認するか再試行してください。';

  @override
  String get steamNoConfirmations => 'Steamは確認を返しませんでした。再ログインしてください。';

  @override
  String get steamRateLimitSetup => 'Steamは認証の設定を制限しています。待ってから再試行してください。';

  @override
  String get steamRateLimitApproval => 'Steamはログイン承認を制限しています。待ってから再試行してください。';

  @override
  String get steamQrExpired => 'そのログインQRは期限切れです。他のデバイスで更新して再度スキャンしてください。';

  @override
  String get steamSessionExpiredSms =>
      'Steamセッションが期限切れです。再ログインしてからSMSコードを完了してください。';

  @override
  String get steamSessionExpiredQr =>
      'Steamセッションが期限切れです。再ログインしてからQRコードをスキャンしてください。';

  @override
  String get steamRequestUnfinished => 'Steamはそのリクエストを完了できませんでした';

  @override
  String get steamAuthRejected => 'Steamは認証リクエストを拒否しました';

  @override
  String get steamCodeMismatch => '認証コードが一致しませんでした。再試行してください。';

  @override
  String get steamAllowFailed => 'Steamは確認を許可できませんでした';

  @override
  String get steamDenyFailed => 'Steamは確認を拒否できませんでした';

  @override
  String get steamSigninRejectedGeneric => 'Steamはログインを拒否しました';

  @override
  String get steamAddressRejected => 'Steamアドレスが拒否されました';

  @override
  String get steamRedirectRejected => 'Steamはリクエストの外にリダイレクトしました';

  @override
  String get steamNativeOnly => 'Steam登録、確認、QRログインはスマホとデスクトップアプリで動作します';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Steamの応答が大きすぎました';

  @override
  String get steamUnreachableGeneric => 'Steamに接続できませんでした';

  @override
  String get steamAccountGone => 'そのSteamアカウントは金庫にありません';

  @override
  String get syncErrNotEnabled => '同期がオフです';

  @override
  String get syncErrLocked => '同期するには金庫のロックを解除してください';

  @override
  String get syncErrNoNetwork => '利用できるネットワークがありません';

  @override
  String get syncErrNetworkNotAllowed => 'このネットワークは同期に信頼されていません';

  @override
  String get syncErrPeerNotFound => '相手のデバイスが見つかりません';

  @override
  String get syncErrPeerUnreachable => '相手のデバイスに接続できません';

  @override
  String get syncErrAuthFailed => '相手のデバイスを検証できませんでした';

  @override
  String get syncErrVersionMismatch => '相手のデバイスは互換性のないバージョンを実行しています';

  @override
  String get syncErrTimeout => '同期がタイムアウトしました';

  @override
  String get syncErrTooLarge => '同期データが大きすぎました';

  @override
  String get syncErrMergeNeedsConfirm => '同期は多くのアカウントを削除しようとしています';

  @override
  String get syncErrPairingExpired => 'ペアリングコードが期限切れです';

  @override
  String get syncErrPairingFailed => 'ペアリングコードが一致しません';

  @override
  String get syncErrCancelled => '同期はキャンセルされました';

  @override
  String get syncErrInternal => '同期に失敗しました';

  @override
  String get syncHintNetworkNotAllowed =>
      '下でこのネットワークを信頼するか、信頼済みネットワークに接続してください';

  @override
  String get syncHintNoNetwork => 'wifiまたは有線ネットワークに接続してください';

  @override
  String get syncPaused => '一時停止';

  @override
  String get syncFailed => '同期に失敗しました';

  @override
  String syncLastSync(String time) {
    return '前回の同期:$time';
  }

  @override
  String get syncNoSyncYet => 'まだ同期していません';

  @override
  String get comfortAsk => '毎回確認';

  @override
  String get comfortActive => 'Sigilboxが開いていてアクティブな間だけ';

  @override
  String get comfortUnlocked => '金庫が開いている間';

  @override
  String get comfortAskSub => 'コード要求ごとにここに承認プロンプトが表示されます';

  @override
  String get comfortActiveSub => 'アプリが前面にある間、リンク済みサイトに自動応答します';

  @override
  String get comfortUnlockedSub =>
      'バックグラウンドでもリンク済みサイトに応答します。完全に信頼するブラウザにだけ使ってください';

  @override
  String get brAuditCodeServed => 'コードを提供';

  @override
  String get brAuditLinkDenied => 'リンク拒否';

  @override
  String get brAuditLinked => 'リンク済み';

  @override
  String get brAuditDeniedLocked => '拒否、金庫ロック中';

  @override
  String get brAuditDeniedDeclined => '拒否、辞退';

  @override
  String get brAuditDeniedInactive => '拒否、非アクティブ';

  @override
  String get brAuditDeniedUnlinked => '拒否、未リンクのサイト';

  @override
  String get brAuditDeniedRate => '拒否、レート制限';

  @override
  String get brAuditDeniedUnsupported => '拒否、未対応';

  @override
  String wordNumber(int n) {
    return '$n番目の単語';
  }

  @override
  String pairingWith(String name) {
    return '$nameと';
  }

  @override
  String promptAccount(String label) {
    return 'アカウント:$label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browserはこのアカウントを次にリンクしたがっています:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browserは次で使う現在のコードを要求しています:';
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
    return 'ポート$portはこのデバイスで使えません';
  }

  @override
  String get brLanBindFailed => 'LANリスナーはこのネットワークにバインドできませんでした';

  @override
  String get disguiseSearchEvents => '予定を検索';

  @override
  String get stfAccountNameLabel => 'アカウント名';

  @override
  String get synDeviceName => 'デバイス名';

  @override
  String get synTrustNetworkAutoSync => '自動同期のためこのネットワークを信頼しますか?';

  @override
  String get brTurnOnBridge => 'ブラウザブリッジをオンにしますか?';

  @override
  String get brRelayAddress => 'リレーアドレス';

  @override
  String get brPairedBrowsers => 'ペアリング済みブラウザ';

  @override
  String get brRecentRequests => '最近のリクエスト';

  @override
  String syncLastSyncFull(String time, String details) {
    return '前回の同期:$time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 件追加',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 件更新',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 件削除',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => '変更なし';

  @override
  String get synJustNow => 'たった今';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 分前',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 時間前',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 日前',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'もう一方のデバイスで # 件のアカウントが削除されました。同じ削除をここにも適用するか、無視してください。',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'ペアリング済みデバイス';

  @override
  String get synAllowedNetworks => '許可されたネットワーク';

  @override
  String get synNetworkAlreadyTrusted => 'このネットワークはすでに信頼されています';

  @override
  String get synAutoSyncOnlyTrusted => '自動同期は信頼されたネットワークでのみ動作します';

  @override
  String get synOnlyWifiEthernet =>
      'wifi または ethernet のみ利用可能。モバイル回線や VPN では利用できません';

  @override
  String get synNetworkFallback => 'ネットワーク';

  @override
  String get synCurrentNetwork => '現在のネットワーク';

  @override
  String get synTrusted => '信頼済み';

  @override
  String get synTurnOffHeader => 'オフにする';

  @override
  String get synReady => '準備完了';

  @override
  String get synLookingForOther => 'もう一方のデバイスを探しています';

  @override
  String get synSyncingState => '同期中';

  @override
  String get synOnTrustedNetwork => '信頼されたネットワーク上';

  @override
  String get synPairingWorksNoTrust => 'このネットワークではペアリングできます。自動同期には信頼が必要です。';

  @override
  String get synBothDevicesOpen => '両方のデバイスが開いていて、ロック解除され、同じネットワーク上にある必要があります';

  @override
  String get synRemoveTrustedNetworkQ => '信頼されたネットワークを削除しますか？';

  @override
  String get synAutoSyncNoLongerRuns => 'このネットワークでは自動同期が実行されなくなります。';

  @override
  String get synForgetAllDevicesQ => 'すべてのデバイスを忘れますか？';

  @override
  String get synTurnOffSyncQ => '同期をオフにしますか？';

  @override
  String get synEveryPairingRemoved => 'すべてのペアリングが削除されます。デバイスは再度ペアリングが必要です。';

  @override
  String get synSyncStopsPairingsKept => '同期が停止します。ペアリングは次回のために保持されます。';

  @override
  String get synForgetAll => 'すべて忘れる';

  @override
  String get synTurnOffAction => 'オフにする';

  @override
  String get synWordsDoNotMatch => 'これらの単語はどのペアリングコードとも一致しません';

  @override
  String get synEnterAllSixWords => '6 つの単語すべてをスペースで区切って入力してください';

  @override
  String get synShowPairingCode => 'ペアリングコードを表示';

  @override
  String get synEnterPairingCode => 'ペアリングコードを入力';

  @override
  String get synOrTypeSixWords => 'または 6 つの単語をスペースで区切って入力';

  @override
  String get synHostPortExample => 'ホスト:ポート、例 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return '$seconds 秒で期限切れになります。コードは一度だけ使えます。';
  }

  @override
  String get brTurnOnBody =>
      'ペアリング済みのブラウザ拡張機能が、ウェブサイトにリンクしたアカウントのコードをこのアプリに要求できるようになります。アプリから出るのはリンクしたサイトのコードだけで、ペアリングしたブラウザへ暗号化されたチャネルで送られます。それ以外は共有されません。';

  @override
  String brWhenMayGetCodes(String name) {
    return '$name はいつコードを取得できますか？';
  }

  @override
  String brForgetBrowserQ(String name) {
    return '$name を忘れますか？';
  }

  @override
  String get brBrowserUnpairedBody =>
      'ブラウザのペアリングはすぐに解除され、コードを要求するには再度ペアリングが必要です。';

  @override
  String get brBridgeIntroBody =>
      'Sigilbox ブラウザ拡張機能は、ウェブサイトにリンクしたアカウントの現在のコードをこのアプリに要求できます。アプリから出るのはリンクしたサイトのコードだけで、ペアリングしたブラウザにのみ暗号化されたチャネルで送られます。シークレット、アカウント、ウェブサイトが送信されることはありません。';

  @override
  String get brRelaySetAddressFirst => '自分でホストする relay サーバー経由。先にアドレスを設定してください';

  @override
  String brThroughRelayUrl(String url) {
    return '$url 経由';
  }

  @override
  String get brNotSet => '未設定';

  @override
  String brEnterInExtension(int seconds) {
    return 'これらを拡張機能に入力してください。$seconds 秒で期限切れになります。コードは一度だけ使えます。';
  }

  @override
  String get brLinkWebsiteQ => 'ウェブサイトをリンクしますか？';

  @override
  String get brSendCodeQ => 'コードを送信しますか？';

  @override
  String get brLinkAction => 'リンク';

  @override
  String get brSendOnce => '一度だけ送信';

  @override
  String get brPortHint => '1024 から 65535、デフォルト 47892';

  @override
  String get setNewPin => '新しい PIN';

  @override
  String get setRemovePassphraseBody =>
      'このデバイスで vault にパスフレーズが不要になります。アプリのストレージを開ける人は vault を開ける可能性があります。';

  @override
  String get setRemoveHardwareBody =>
      'ハードウェアキーはこの vault を保護しなくなります。パスフレーズだけが必要になります。';

  @override
  String get setRemoveDuressBody => '強制 PIN は動作しなくなります。vault は削除されません。';

  @override
  String get setupPinWeakBody =>
      'vault ファイルをコピーした人は PIN をすぐに推測できます。パスワードやハードウェアキーの方がはるかに強力です。';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# 件のアカウントをインポートできます',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Steam にサインイン';

  @override
  String get stfSteamGuardCodeLabel => 'Steam Guard コード';

  @override
  String get stfWaitingForSteam => 'Steam を待っています';

  @override
  String get stfConfirmBySms => 'SMS で確認';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard が有効です';

  @override
  String get stfWebCannotCall =>
      'ブラウザは Steam にアクセスできません。Steam Guard の登録と確認の許可にはスマートフォンまたはデスクトップアプリを使ってください。vault にあるコードはここで引き続き使えます。';

  @override
  String get stfMoveSteamGuardBody =>
      'Steam Guard がこのデバイスに移行されます。Steam はメールコード、現行の認証アプリのコード、または Steam アプリでの承認を求める場合があります。パスワードは Steam に送信され、保存されません。';

  @override
  String get stfSignInLoadBody =>
      'サインインしてこのアカウントの確認を読み込みます。パスワードは Steam に送信され、保存されません。';

  @override
  String get stfHidePassword => 'パスワードを隠す';

  @override
  String get stfShowPassword => 'パスワードを表示';

  @override
  String get stfEnterEmailCode => 'Steam からメールで届いたコードを入力してください。';

  @override
  String get stfEnterAuthCode => '現在有効な認証アプリのコードを入力してください。';

  @override
  String get stfWriteRevocation =>
      'SMS コードを入力する前に失効コードを書き留めてください。このデバイスを紛失したときに Steam が使用します。認証アプリはすでに vault に保存されています。';

  @override
  String get stfSmsCode => 'SMS コード';

  @override
  String get stfSteamNoCode => 'Steam からコードが返されませんでした';

  @override
  String get stfSetupGone => 'Steam の設定は vault にありません';

  @override
  String get stcCannotConfirmYet =>
      'このアカウントはコードを生成できますが、まだトレードを確認できません。Steam Guard を登録するか、identity secret と device id を含む maFile をインポートしてください。';

  @override
  String get stcConfirmationsForGuard => '確認は Steam Guard アカウント向けです。';

  @override
  String get stcSignInOnceConfirmations =>
      '一度サインインすると、Sigilbox が Steam に待機中の内容を問い合わせられます。セッションは vault に保持されます。';

  @override
  String get stqSignInOnceApprove => '一度サインインすると、Sigilbox がこのサインインを承認できます。';

  @override
  String get stqSharedSecretMissing => 'shared secret がありません';

  @override
  String get stqSignInLink => 'サインインリンク';

  @override
  String get stqCanFinish => 'Steam はそのデバイスでサインインを完了できます。';

  @override
  String get stqDenied => 'そのサインインは拒否されました。';

  @override
  String get stqLocationMismatch => 'サインインの位置がこのデバイスと一致しません。';

  @override
  String get stqManyAttempts => 'Steam はこのリクエストで多数のサインイン試行を検出しています。';

  @override
  String get stqNetworkNew => 'このネットワークからのサインインは初めてです。';

  @override
  String get stqSteamSignIn => 'Steam サインイン';

  @override
  String get stqSteamClient => 'Steam クライアント';

  @override
  String get stqMobileApp => 'モバイルアプリ';

  @override
  String get stqUnknownDevice => '不明なデバイス';

  @override
  String get bioUnlockSigilbox => 'Sigilbox のロックを解除';
}
