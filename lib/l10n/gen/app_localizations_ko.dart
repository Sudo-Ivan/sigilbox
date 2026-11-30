// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get back => '뒤로';

  @override
  String get next => '다음';

  @override
  String get password => '비밀번호';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get copy => '복사';

  @override
  String get copied => '복사됨';

  @override
  String get close => '닫기';

  @override
  String get done => '완료';

  @override
  String get unlock => '잠금 해제';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => '암호문을 입력하세요';

  @override
  String get useBiometrics => '생체 인증 사용';

  @override
  String get useBiometricsUnlock => '생체 인증으로 잠금 해제';

  @override
  String get biometricsLockedOut => '생체 인증이 잠겼습니다. 암호문을 사용하거나 나중에 다시 시도하세요';

  @override
  String get biometricsFailed => '생체 인증으로 금고를 열 수 없습니다';

  @override
  String get hardwareKeyRequired => '하드웨어 키 필요';

  @override
  String get hardwareKeyNotRead => '하드웨어 키를 읽지 못했습니다';

  @override
  String get hardwareKeyTouch => '하드웨어 키를 터치하세요';

  @override
  String get enterPasswordThenKey => '비밀번호를 입력한 후 하드웨어 키를 터치하세요';

  @override
  String get enterPinThenKey => 'PIN을 입력한 후 하드웨어 키를 터치하세요';

  @override
  String get deviceCannotReadKey => '이 기기는 하드웨어 키를 읽을 수 없습니다';

  @override
  String get hardwareKeyTransportHint =>
      'Linux와 Android에서는 USB. Android와 iOS에서는 NFC.';

  @override
  String get passphraseMismatch => '암호문이 일치하지 않습니다';

  @override
  String get pinPadHint => 'PIN을 입력하세요';

  @override
  String get setupWelcomeTitle => '금고가 봉인되어 있습니다';

  @override
  String get setupChooseLock => '잠금 방식 선택';

  @override
  String get setupSetLock => '잠금 설정';

  @override
  String get setupChoosePin => 'PIN 선택';

  @override
  String get setupEnterPinAgain => 'PIN 다시 입력';

  @override
  String get setupConfirmPassword => '비밀번호 확인';

  @override
  String get setupCreateVault => '금고 만들기';

  @override
  String get setupPinsMismatch => 'PIN이 일치하지 않습니다';

  @override
  String get setupPasswordsMismatch => '비밀번호가 일치하지 않습니다';

  @override
  String get setupPinLength => 'PIN은 6~12자리여야 합니다';

  @override
  String get setupAddAccount => '원하는 방식으로 계정 추가';

  @override
  String get setupCodesStayHere => '코드는 여기에 남습니다';

  @override
  String get setupImportBackup => '백업 또는 내보내기 가져오기';

  @override
  String get setupSkipForNow => '나중에 하기';

  @override
  String get setupStartAgain => '다시 시작';

  @override
  String get importAccountsTitle => '계정 가져오기';

  @override
  String get importAccountsBody => '금고에 추가하거나 이미 저장된 모든 계정을 교체합니다.';

  @override
  String get importFinished => '가져오기 완료.';

  @override
  String get importFileUnreadable => '해당 파일을 읽을 수 없습니다';

  @override
  String get backupPassword => '백업 비밀번호';

  @override
  String get chooseFile => '파일 선택';

  @override
  String get continueButton => '계속';

  @override
  String get replace => '교체';

  @override
  String get supportedFormats => '지원 형식';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '계정 #개를 가져왔습니다.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 #개를 건너뛰었습니다.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'QR 스캔';

  @override
  String get cameraUnavailable => '카메라를 사용할 수 없습니다. 대신 링크를 붙여넣으세요.';

  @override
  String get shareQrTitle => 'QR로 공유';

  @override
  String get shareQrWarning =>
      '이것을 스캔하는 사람은 누구든 코드를 생성할 수 있습니다. 본인 기기에만 보여주세요.';

  @override
  String get accountGone => '해당 계정이 더 이상 없습니다';

  @override
  String get vaultOpenError => '금고를 열 수 없습니다';

  @override
  String get startFreshTitle => '처음부터 시작할까요?';

  @override
  String get startFresh => '처음부터 시작';

  @override
  String get startFreshDelete => '삭제하고 처음부터';

  @override
  String get startFreshFromBackup => '백업에서 다시 시작';

  @override
  String get addAccountTitle => '계정 추가';

  @override
  String get addScanQr => 'QR 스캔';

  @override
  String get addScanQrHint => '카메라를 설정 코드에 맞추세요';

  @override
  String get addManual => '수동 입력';

  @override
  String get addManualHint => '비밀 키와 세부 정보를 직접 입력합니다';

  @override
  String get addImportFile => '파일 가져오기';

  @override
  String get addImportFileHint => '다른 앱에서 계정 가져오기';

  @override
  String get addImportImage => 'QR 이미지 가져오기';

  @override
  String get addImportImageHint => '스크린샷이나 사진에서 설정 코드 읽기';

  @override
  String get addPasteLink => '링크 붙여넣기';

  @override
  String get addPasteLinkHint => '클립보드의 otpauth 링크 사용';

  @override
  String get addSteam => 'Steam Guard 설정';

  @override
  String get addSteamHint => 'Steam 인증기를 여기로 옮기기';

  @override
  String get vaultBrokenBody => '손상된 금고 파일은 영구히 삭제됩니다. 그곳에만 있던 것은 복구할 수 없습니다.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '#초 후에 닫힘',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'otpauth 링크';

  @override
  String get biometricInvalidated =>
      '이 기기의 생체 인증이 변경되었습니다. 암호문으로 잠금을 해제한 후 생체 인증 잠금 해제를 다시 켜세요';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '#초 후에 다시 시도하세요',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      '키를 Linux 또는 Android 기기에 연결하거나 Android 또는 iOS 휴대폰에 가까이 대세요.';

  @override
  String get importPickFileBody =>
      '다른 앱에서 내보낸 파일을 선택하세요. 암호화된 파일은 백업 비밀번호를 묻습니다. Sigilbox 금고 사본과 백업은 작성 당시의 암호문으로 열립니다.';

  @override
  String enterBackupPasswordFor(String app) {
    return '$app의 백업 비밀번호를 입력하세요';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '계정 #개',
    );
    return '$_temp0';
  }

  @override
  String get add => '추가';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '가져오기 완료. 항목 #개를 건너뛰었습니다.',
    );
    return '$_temp0';
  }

  @override
  String get language => '언어';

  @override
  String get systemDefault => '시스템 언어';

  @override
  String get setupPinExplain =>
      'PIN은 6~12자리입니다. 비밀번호는 8자 이상입니다. 휴대폰이나 데스크톱에서는 건너뛸 수 있습니다. 브라우저 금고는 항상 암호문이 필요합니다.';

  @override
  String get setupRestoreExplain =>
      '백업 또는 시드 파일을 가져온 후 새 잠금을 선택하세요. 이 기기에는 더 이상 읽을 수 있는 금고가 없습니다.';

  @override
  String get setupAddExplain =>
      'QR 코드를 스캔하거나 otpauth 링크를 붙여넣거나 비밀 키를 입력하거나 백업을 가져오거나 휴대폰 또는 데스크톱 앱에서 Steam Guard를 등록하세요.';

  @override
  String get setupVaultExplain =>
      '비밀 키는 AES-256-GCM 금고에 보관됩니다. PIN이나 비밀번호가 Argon2id로 키를 감싸며 YubiKey도 요구할 수 있습니다. Android는 스크린샷을 차단하고 복사된 코드는 스스로 지워질 수 있습니다.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox는 이 기기에서 TOTP, HOTP, Steam Guard 코드를 생성합니다. 코드는 여기에 남습니다. Steam 등록, 확인, QR 로그인은 사용자가 시작할 때만 Steam에 연결합니다.';

  @override
  String get vaultEmptyTitle => '아직 계정이 없습니다';

  @override
  String get vaultEmptyBody => 'TOTP, HOTP 또는 Steam Guard 계정을 추가하세요.';

  @override
  String get vaultNoMatch => '일치하는 항목 없음';

  @override
  String get vaultNoMatchHint => '다른 검색어나 그룹을 시도하세요.';

  @override
  String get vaultAllAccounts => '모든 계정';

  @override
  String get vaultFavorites => '즐겨찾기';

  @override
  String get vaultGroups => '그룹';

  @override
  String get search => '검색';

  @override
  String get searchShortcut => '검색 (Ctrl+F)';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String get settings => '설정';

  @override
  String get sync => '동기화';

  @override
  String get import => '가져오기';

  @override
  String get lock => '잠금';

  @override
  String get lockShortcut => '잠금 (Ctrl+L)';

  @override
  String get addAccountShortcut => '계정 추가 (Ctrl+N)';

  @override
  String get lockNeedsPin => 'PIN을 설정하면 잠금을 사용할 수 있습니다';

  @override
  String get moreActions => '추가 작업';

  @override
  String get edit => '편집';

  @override
  String get shareAccount => '이 계정 공유';

  @override
  String get showQrCode => 'QR 코드 보기';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountBody => '금고에서 비밀 키를 제거합니다.';

  @override
  String get shareQrBody =>
      'QR 코드에는 계정 비밀 키가 들어 있습니다. 스캔하는 사람은 누구든 코드를 생성할 수 있습니다.';

  @override
  String get pinToTop => '상단에 고정';

  @override
  String get unpin => '고정 해제';

  @override
  String get nextCode => '다음 코드';

  @override
  String get confirmations => '확인';

  @override
  String get approveSignIn => '로그인 승인';

  @override
  String get finishSteamSetup => 'Steam 설정 완료';

  @override
  String get signInWithQr => 'QR로 로그인';

  @override
  String get linkedWebsites => '연결된 사이트';

  @override
  String get confirmPassphrase => '암호문 확인';

  @override
  String get passphrase => '암호문';

  @override
  String get retry => '다시 시도';

  @override
  String backupFailing(String error) {
    return '자동 백업이 실패하고 있습니다. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return '페어링된 브라우저는 다음 사이트에서 이 계정의 코드를 요청할 수 있습니다:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '코드가 #초 후에 만료됨',
    );
    return '$_temp0';
  }

  @override
  String get on => '켜짐';

  @override
  String get off => '꺼짐';

  @override
  String get chooseIcon => '아이콘 선택';

  @override
  String get searchIcons => '아이콘 검색';

  @override
  String get iconAuto => '자동';

  @override
  String get iconLetter => '글자';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#초',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#분',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => '즉시';

  @override
  String get autoLockNever => '안 함';

  @override
  String get sortIssuer => '발급자';

  @override
  String get sortAccountName => '계정 이름';

  @override
  String get sortManual => '수동';

  @override
  String get launcherCalculator => '계산기';

  @override
  String get launcherCalendar => '달력';

  @override
  String get settingsTitle => '설정';

  @override
  String get secDisplay => '화면';

  @override
  String get secSecurity => '보안';

  @override
  String get secBackup => '백업 및 가져오기';

  @override
  String get secSync => '동기화';

  @override
  String get secBrowser => '브라우저 확장';

  @override
  String get secAbout => '정보';

  @override
  String get appearanceTile => '모양';

  @override
  String get appearanceSubtitle => '테마, 강조색, 글꼴, 크기';

  @override
  String get sortTile => '정렬';

  @override
  String get hideCodesTile => '탭할 때까지 코드 숨기기';

  @override
  String get keepAwakeTile => '화면 켜짐 유지';

  @override
  String get vaultPassphrase => '금고 암호문';

  @override
  String get passphraseType => '암호문 종류';

  @override
  String get changePassphrase => '암호문 변경';

  @override
  String get removePassphrase => '암호문 제거';

  @override
  String get passphraseUpdated => '암호문이 업데이트됨';

  @override
  String get passphraseRemoved => '암호문이 제거됨';

  @override
  String get currentPassphrase => '현재 암호문';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get atLeast8 => '8자 이상';

  @override
  String get pinDigits => '4~12자리';

  @override
  String get pinWeakWarning =>
      '금고 파일을 복사한 사람은 PIN을 금방 알아낼 수 있습니다. 비밀번호나 하드웨어 키가 훨씬 강력합니다.';

  @override
  String get passwordsMismatch => '비밀번호가 일치하지 않습니다';

  @override
  String get entriesMismatch => '입력이 일치하지 않습니다';

  @override
  String get confirmMismatch => '확인이 일치하지 않습니다';

  @override
  String get repeat => '반복';

  @override
  String get current => '현재';

  @override
  String get autoLockTile => '자동 잠금';

  @override
  String get biometricUnlock => '생체 인증 잠금 해제';

  @override
  String get biometricSubtitle => '지문이나 얼굴로 엽니다. 키는 Android Keystore에 남습니다';

  @override
  String get biometricStoreKey => '금고 키를 안전한 저장소에 보관합니다';

  @override
  String get biometricHardwareConflict => '생체 인증을 사용하기 전에 하드웨어 키를 끄세요';

  @override
  String get noBiometrics => '이 기기에는 생체 인증이 없습니다';

  @override
  String get hardwareKeyEnroll => '하드웨어 키 등록';

  @override
  String get hardwareKeyEnrolled => '하드웨어 키 등록됨';

  @override
  String get hardwareKeyRemoved => '하드웨어 키 제거됨';

  @override
  String get hardwareKeyRemove => '하드웨어 키 제거';

  @override
  String get hardwareKeyReplace => '하드웨어 키 교체';

  @override
  String get hardwareKeySubtitle =>
      '슬롯 2의 YubiKey HMAC-SHA1, USB 또는 NFC 사용, PIN이나 비밀번호에 추가';

  @override
  String get hardwareKeyTransport =>
      'Linux와 Android에서는 USB. Android와 iOS에서는 NFC';

  @override
  String get blockScreenshots => '스크린샷 차단';

  @override
  String get blockScreenshotsAndroid => 'Android는 스크린샷과 화면 녹화를 차단합니다';

  @override
  String get blockScreenshotsOther => 'Android만 해당. 다른 플랫폼은 앱 전환기에서 코드를 가립니다';

  @override
  String get clipboardTile => '클립보드 지우기';

  @override
  String get clipboardSection => '클립보드';

  @override
  String get duressPin => '협박 PIN';

  @override
  String get duressPinSet => '협박 PIN 설정';

  @override
  String get duressPinChange => '협박 PIN 변경';

  @override
  String get duressPinRemove => '협박 PIN 제거';

  @override
  String get duressPinSaved => '협박 PIN 저장됨';

  @override
  String get duressPinWipes => '협박 PIN은 금고를 지웁니다';

  @override
  String get duressScreen => '협박 화면';

  @override
  String get duressKeepDisguise => '위장은 그대로 유지됩니다. 백업에서만 복원하세요';

  @override
  String get disguiseTile => '위장';

  @override
  String get disguiseSubtitle => '위장을 열고 코드를 보여주지 않습니다';

  @override
  String get launcherIcon => '앱 아이콘';

  @override
  String launcherAppliedNote(String label) {
    return '$label. 홈 화면이 업데이트되는 데 잠시 걸릴 수 있습니다';
  }

  @override
  String get needsPinFirst => '먼저 PIN이나 비밀번호를 설정하세요';

  @override
  String get lockTile => '잠금';

  @override
  String get processSandbox => '프로세스 샌드박스';

  @override
  String get autoBackups => '자동 백업';

  @override
  String get backupCopyNote => '암호화된 금고 사본, 암호문으로 보호됨';

  @override
  String get backupNoPassphraseNote =>
      '백업은 암호화된 금고를 복사하므로 암호문이 있어야 읽을 수 있습니다. 이 금고에는 암호문이 없습니다.';

  @override
  String get backupNeedFolder =>
      '자동 백업에는 앱이 쓸 수 있는 폴더가 필요합니다. 이 플랫폼에서는 내보내기를 사용하세요.';

  @override
  String get backupNow => '지금 백업';

  @override
  String get backupSaved => '백업 저장됨';

  @override
  String get backupVerified => '백업이 기록되고 검증됨';

  @override
  String get backupFolderHint => '샌드박스 때문에 문서, 다운로드 또는 바탕 화면 안의 폴더를 선택하세요';

  @override
  String get folderBad => '해당 폴더를 사용할 수 없습니다';

  @override
  String get folderTile => '폴더';

  @override
  String get frequencyTile => '빈도';

  @override
  String get freqAfterChange => '변경할 때마다';

  @override
  String get freqDaily => '매일';

  @override
  String get freqWeekly => '매주';

  @override
  String get backupsToKeep => '보관할 백업 수';

  @override
  String get lastBackup => '마지막 백업';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => '아직 백업이 기록되지 않았습니다';

  @override
  String get notChosen => '선택 안 함';

  @override
  String get exportEncrypted => '암호화된 백업 내보내기';

  @override
  String get exportSeed => '시드 파일 내보내기';

  @override
  String get seedSavedNote => '시드 파일 저장됨. 암호화되지 않음';

  @override
  String get exportCancelled => '내보내기 취소됨';

  @override
  String get confirmExportTitle => '내보내기 확인';

  @override
  String get confirmEraseTitle => '삭제 확인';

  @override
  String get confirmWipeTitle => '완전 삭제 확인';

  @override
  String get typeExport => 'EXPORT 입력';

  @override
  String get typeErase => 'ERASE 입력';

  @override
  String get typeWipe => 'WIPE 입력';

  @override
  String get wipeNotEnabled => '완전 삭제가 활성화되지 않았습니다';

  @override
  String get notEncryptedConfirm => '암호화되지 않음. 저장하기 전에 확인하세요';

  @override
  String get eraseVault => '금고 삭제';

  @override
  String get eraseVaultSubtitle => '모든 계정을 삭제하고 설정을 다시 표시합니다';

  @override
  String get eraseConfirmBody =>
      '이 기기의 모든 계정을 삭제합니다. 이미 저장한 백업은 삭제되지 않습니다. 되돌릴 수 없습니다.';

  @override
  String get erase => '삭제';

  @override
  String get importTile => '가져오기';

  @override
  String get syncOff => '꺼짐. 로컬 네트워크에서 기기를 페어링하세요';

  @override
  String get syncOn => '켜짐. 기기가 로컬 네트워크에서 페어링됩니다';

  @override
  String get bridgeTile => '브라우저 브리지';

  @override
  String get bridgeOff => '꺼짐. 페어링된 브라우저가 코드를 요청하도록 허용';

  @override
  String get bridgeOn => '켜짐. 페어링된 브라우저는 연결된 사이트의 코드를 요청할 수 있습니다';

  @override
  String get steamAlerts => 'Steam 확인 알림';

  @override
  String get steamAlertsSubtitle => '금고가 열려 있는 동안 알립니다. 잠기면 확인이 멈춥니다.';

  @override
  String get needsAttention => '확인이 필요합니다';

  @override
  String get checking => '확인 중';

  @override
  String get livePreviewNote => '실시간 미리보기, 전체에 적용됩니다';

  @override
  String aboutVersion(String version) {
    return '버전 $version. Apache License 2.0. 코드는 기기에서 생성됩니다.';
  }

  @override
  String get noneSet => '설정된 것 없음';

  @override
  String get notAvailableBrowser => '브라우저에서 사용할 수 없음';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#바이트',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => '하드웨어 키 등록';

  @override
  String get whileAppOpen => 'Sigilbox가 열려 있는 동안';

  @override
  String get themeSigilDark => 'Sigil 다크';

  @override
  String get themeAmoled => 'AMOLED 블랙';

  @override
  String get themePaperLight => '페이퍼 라이트';

  @override
  String get themeDusk => '황혼';

  @override
  String get themeContrast => '고대비';

  @override
  String get themeSystem => '시스템';

  @override
  String get accentCopper => '구리';

  @override
  String get accentAmber => '호박';

  @override
  String get accentRose => '로즈';

  @override
  String get accentViolet => '바이올렛';

  @override
  String get accentIndigo => '인디고';

  @override
  String get accentAzure => '하늘색';

  @override
  String get accentTeal => '청록';

  @override
  String get accentGreen => '초록';

  @override
  String get accentLime => '라임';

  @override
  String get accentGraphite => '흑연';

  @override
  String get accentCustom => '사용자 지정';

  @override
  String get fontSameAsInterface => '인터페이스와 동일';

  @override
  String get densityCompact => '촘촘하게';

  @override
  String get densityComfortable => '편안하게';

  @override
  String get densitySpacious => '넓게';

  @override
  String get sizeSmall => '작게';

  @override
  String get sizeMedium => '중간';

  @override
  String get sizeLarge => '크게';

  @override
  String get sizeXlarge => '아주 크게';

  @override
  String get cornerSharp => '각지게';

  @override
  String get cornerRounded => '둥글게';

  @override
  String get cornerRound => '원형';

  @override
  String get motionSystem => '시스템';

  @override
  String get motionReduce => '줄이기';

  @override
  String get motionFull => '전체';

  @override
  String get appearancePreview => '미리보기';

  @override
  String get appearancePreviewNote =>
      '코드와 설정은 잠금 화면을 포함한 모든 곳에서 이 색상과 글꼴을 사용합니다.';

  @override
  String get accentAdjusted => '가독성을 위해 조정됨';

  @override
  String get themeSection => '테마';

  @override
  String get accentSection => '강조색';

  @override
  String get interfaceFont => '인터페이스 글꼴';

  @override
  String get codeFontTile => '코드 글꼴';

  @override
  String textSize(int percent) {
    return '글자 크기 $percent%';
  }

  @override
  String get reset => '초기화';

  @override
  String get densityTile => '밀도';

  @override
  String get codeSizeTile => '코드 크기';

  @override
  String get cornersTile => '모서리';

  @override
  String get motionTile => '애니메이션';

  @override
  String get countdownRings => '카운트다운 링';

  @override
  String get resetAppearance => '모양 초기화';

  @override
  String get resetAppearanceBody => '테마, 강조색, 글꼴, 크기, 밀도가 기본값으로 돌아갑니다.';

  @override
  String themeSwatchSemantics(String name) {
    return '테마 $name';
  }

  @override
  String get formAccount => '계정';

  @override
  String get formAddWebsite => '사이트 추가';

  @override
  String get formAlgorithm => '알고리즘';

  @override
  String get formAlreadyListed => '이미 목록에 있음';

  @override
  String get formMaxWebsites => '계정당 최대 5개 사이트';

  @override
  String get formCounter => '카운터';

  @override
  String get formDeviceId => '기기 ID';

  @override
  String get formDigits => '자릿수';

  @override
  String get formEditTitle => '계정 편집';

  @override
  String get formGroup => '그룹';

  @override
  String get formWebsitesHint => '페어링된 브라우저가 사용할 수 있는 호스트 이름, 예: example.com';

  @override
  String get formIdentitySecret => '아이덴티티 비밀 키';

  @override
  String get formIssuer => '발급자';

  @override
  String get formDeviceIdHint => 'android: 뒤에 UUID가 오는 형태';

  @override
  String get formIconHint => '이름으로 선택되거나 글자를 선택하세요';

  @override
  String get formNeededForConfirmations => '확인에 필요';

  @override
  String get formNote => '메모';

  @override
  String get formPeriod => '주기';

  @override
  String get formRevocationCode => '해지 코드';

  @override
  String get formSecret => '비밀 키';

  @override
  String get formSharedSecret => '공유 비밀 키';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => '유효한 호스트 이름이 아닙니다';

  @override
  String get formType => '종류';

  @override
  String get formWebsites => '사이트';

  @override
  String formAutoService(String service) {
    return '자동, $service';
  }

  @override
  String get formAutoLetter => '자동, 글자';

  @override
  String get iconLetterShort => '글자';

  @override
  String get hexColor => '16진수 색상';

  @override
  String get hexColorHint => 'd7a15e처럼 16진수 6자리를 사용하세요';

  @override
  String get useThisColor => '이 색상 사용';

  @override
  String get lightness => '밝기';

  @override
  String accentSemantics(String label) {
    return '강조색 $label';
  }

  @override
  String get vaultFileUnreadable => '금고 파일을 읽을 수 없습니다';

  @override
  String get passphraseRequiredBrowser => '브라우저에서는 암호문이 필요합니다';

  @override
  String get vaultCreateFailed => '금고를 만들 수 없습니다';

  @override
  String get fileOpenFailed => '해당 파일을 열 수 없습니다';

  @override
  String get fileSaveFailed => '파일을 저장할 수 없습니다';

  @override
  String get unlockFirst => '먼저 금고 잠금을 해제하세요';

  @override
  String get setPinOrPasswordFirst => '먼저 PIN이나 비밀번호를 설정하세요';

  @override
  String get deviceNoHardwareKey => '이 기기는 하드웨어 키와 통신할 수 없습니다';

  @override
  String get touchCurrentHardwareKey => '현재 하드웨어 키를 터치하세요';

  @override
  String get noHardwareEnrolled => '등록된 하드웨어 키가 없습니다';

  @override
  String get typeEraseConfirm => '확인하려면 ERASE를 입력하세요';

  @override
  String get vaultMissing => '금고가 없습니다';

  @override
  String get currentPassphraseMismatch => '현재 암호문이 일치하지 않습니다';

  @override
  String get browserVaultNeedsPassphrase => '브라우저 금고에는 암호문이 필요합니다';

  @override
  String get noPassphraseSet => '암호문이 설정되지 않았습니다';

  @override
  String get removeHardwareFirst => '먼저 하드웨어 키를 제거하세요';

  @override
  String get setVaultPinFirst => '먼저 금고 PIN을 설정하세요';

  @override
  String get duressPinLength => '협박 PIN은 4~12자리여야 합니다';

  @override
  String get duressPinDifferent => '금고 PIN과 다른 PIN을 선택하세요';

  @override
  String get duressPinAlreadySet => '해당 협박 PIN은 이미 설정되어 있습니다';

  @override
  String get setPinBeforeDisguise => '앱을 위장하기 전에 PIN을 설정하세요';

  @override
  String get calculatorNeedsNumericPin => '계산기 위장에는 숫자 PIN이 필요합니다';

  @override
  String get passwordLengthError => '비밀번호는 8~128자여야 합니다';

  @override
  String get saveFailedKeepsMemory =>
      '변경 사항을 저장할 수 없습니다. 금고에 쓸 수 있을 때까지 메모리에 남습니다. 다시 시도하거나 백업을 내보내세요.';

  @override
  String get steamConfirmationTitle => 'Steam 확인';

  @override
  String get browserApprovalAlert => '페어링된 브라우저가 승인을 요청하고 있습니다';

  @override
  String steamConfirmationWaiting(String who) {
    return '$who의 확인이 기다리고 있습니다.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Steam 확인 #개가 기다리고 있습니다.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing => '금고 키가 없습니다. 백업을 가져와 복원하세요';

  @override
  String get vaultUnreadableRestore => '금고 파일을 읽을 수 없습니다. 백업을 가져와 복원하세요.';

  @override
  String get backupErrorFolderMissing => '백업 폴더가 없습니다';

  @override
  String get backupErrorPermission => '앱이 백업 폴더 쓰기 권한을 잃었습니다';

  @override
  String get backupErrorVerify => '백업을 기록한 후 검증할 수 없었습니다';

  @override
  String get backupErrorWrite => '백업을 기록할 수 없습니다';

  @override
  String get importTooMany => '해당 파일에 계정이 너무 많습니다';

  @override
  String get importUnreadable => '해당 파일을 읽을 수 없습니다';

  @override
  String get importFileTooLarge => '해당 파일이 너무 큽니다';

  @override
  String get importNeedsHardwareKey => '해당 백업에는 기록할 때 사용한 하드웨어 키가 필요합니다';

  @override
  String get importWrongPassword => '해당 비밀번호로 백업을 열 수 없습니다';

  @override
  String get importFileEmpty => '해당 파일이 비어 있습니다';

  @override
  String get importImageTooLarge => '해당 이미지가 너무 큽니다';

  @override
  String get importNoQr => '해당 이미지에서 QR 코드를 찾지 못했습니다';

  @override
  String get importQrNotAccount => '해당 QR 코드는 계정 링크가 아닙니다';

  @override
  String get importBackupNoAccounts => '백업에 계정이 없습니다';

  @override
  String get importFormatUnsupported => '해당 파일 형식은 지원되지 않습니다';

  @override
  String get importNoLinks => '계정 링크를 찾지 못했습니다';

  @override
  String get importNoAccounts => '계정을 찾지 못했습니다';

  @override
  String get importMigrationNoData => '마이그레이션 링크에 데이터가 없었습니다';

  @override
  String get importNotOtpauth => '해당 링크는 otpauth 링크가 아닙니다';

  @override
  String get importNoSecret => '링크에 비밀 키가 없습니다';

  @override
  String get importMigrationNoAccounts => '마이그레이션 링크에 계정이 없었습니다';

  @override
  String get importMigrationNoSecret => '마이그레이션 항목에 비밀 키가 없었습니다';

  @override
  String get importAegisIncomplete => '해당 Aegis 파일이 불완전합니다';

  @override
  String get importAegisNoSlot => '해당 Aegis 파일에 비밀번호 슬롯이 없습니다';

  @override
  String get importAegisUnsupported => '해당 Aegis 파일은 지원되지 않는 매개변수를 사용합니다';

  @override
  String get importAegisNoAccounts => '해당 Aegis 파일에 계정이 없습니다';

  @override
  String get importTwofasIncomplete => '해당 2FAS 파일이 불완전합니다';

  @override
  String get importTwofasNoAccounts => '해당 2FAS 파일에 계정이 없습니다';

  @override
  String get importBitwardenLocked =>
      '이 Bitwarden 내보내기는 해당 계정에 묶여 있습니다. 대신 비밀번호로 보호된 파일을 내보내세요';

  @override
  String get importBitwardenUnsupported =>
      '해당 Bitwarden 파일은 지원되지 않는 매개변수를 사용합니다';

  @override
  String get importBitwardenUnknownKdf => '해당 Bitwarden 파일은 알 수 없는 키 유도를 사용합니다';

  @override
  String get importBitwardenIncomplete => '해당 Bitwarden 파일이 불완전합니다';

  @override
  String get importBitwardenNoCodes => '해당 Bitwarden 파일에 코드가 있는 계정이 없습니다';

  @override
  String get importBitwardenEncType => '해당 Bitwarden 파일은 지원되지 않는 암호화 유형을 사용합니다';

  @override
  String get importTruncated => '해당 파일이 잘려 있습니다';

  @override
  String get importProtonNoAccounts => '해당 Proton 백업에 계정이 없습니다';

  @override
  String get importProtonIncomplete => '해당 Proton 백업이 불완전합니다';

  @override
  String get importProtonVersion => '해당 Proton 백업 버전은 지원되지 않습니다';

  @override
  String get importLinkSkipped => '읽을 수 없는 링크 하나를 건너뛰었습니다';

  @override
  String get importFmtSigilbox => 'Sigilbox 백업 및 시드 파일';

  @override
  String get importFmtAegis => 'Aegis, 평문 및 암호화';

  @override
  String get importFmtAndotp => 'andOTP, 평문 및 암호화';

  @override
  String get importFmtTwofas => '2FAS, 평문 및 암호화';

  @override
  String get importFmtStratum => 'Stratum (Authenticator Pro), 평문 및 암호화';

  @override
  String get importFmtProton => 'Proton Authenticator, 평문 및 암호화';

  @override
  String get importFmtBitwarden => 'Bitwarden JSON, 평문 및 비밀번호 보호';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Google Authenticator 마이그레이션 링크';

  @override
  String get importFmtSteam => 'Steam maFiles';

  @override
  String get importFmtOtpauth => 'otpauth 링크 및 일반 텍스트 목록(ente Auth, WinAuth 등)';

  @override
  String get importFmtQr => 'QR 코드 이미지(설정 코드의 스크린샷과 사진)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Steam에서 이 로그인을 승인하라고 했다면 Steam 앱에서 승인하세요. Sigilbox는 Steam이 응답할 때까지 여기서 기다립니다.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard가 이제 Sigilbox에 있습니다. 이전 인증기는 코드 생성을 멈춥니다. 해지 코드는 다른 곳에 보관하세요.';

  @override
  String get stfRevocationCode => '해지 코드';

  @override
  String get stfRevocationCodeCopied => '해지 코드가 복사됨';

  @override
  String get stcConfirmations => '확인';

  @override
  String get stcSteamStillNeedsTheSms =>
      '이 인증기를 완료하려면 아직 SMS 코드가 필요합니다. 해지 코드는 설정 화면에 있습니다.';

  @override
  String get stcFinishSetup => '설정 완료';

  @override
  String get stcSetUpSteamGuard => 'Steam Guard 설정';

  @override
  String get stcSignIn => '로그인';

  @override
  String get stcSignInAgain => '다시 로그인';

  @override
  String get stcAllow => '허용';

  @override
  String get stcDeny => '거부';

  @override
  String get stcThatAccountIsNoLonger => '해당 계정은 더 이상 금고에 없습니다';

  @override
  String get stcTheBrowserCannotCallSteam =>
      '브라우저는 Steam에 연결할 수 없습니다. 확인을 허용하거나 거부하려면 휴대폰이나 데스크톱에서 Sigilbox를 여세요. 코드는 여기서 계속 작동합니다.';

  @override
  String get stcNothingIsWaiting => '기다리는 것이 없습니다.';

  @override
  String get stcRefresh => '새로고침';

  @override
  String get stqApproveASignIn => '로그인 승인';

  @override
  String get stqScanQr => 'QR 스캔';

  @override
  String get stqLookUpSignIn => '로그인 조회';

  @override
  String get stqApproveAnother => '다른 항목 승인';

  @override
  String get stqTheBrowserCannotCallSteam =>
      '브라우저는 Steam에 연결할 수 없습니다. QR 로그인을 승인하려면 휴대폰이나 데스크톱에서 Sigilbox를 여세요. 코드는 여기서 계속 작동합니다.';

  @override
  String get stqThisNetworkHasSignedIn => '이 네트워크는 이전에 로그인한 적이 있습니다.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Steam이 $account에 대해 기다리는 것을 허용하거나 거부하세요.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Steam이 다른 기기에 보여주는 QR 코드를 스캔하세요. 이렇게 하면 $account가 그곳에 로그인됩니다. 허용하기 전에 위치를 확인하세요.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Sigilbox가 $account의 QR 로그인을 승인할 수 있도록 한 번 로그인하세요. 비밀번호는 Steam으로 전송되며 저장되지 않습니다.';
  }

  @override
  String get synScanTheQrCode => 'QR 코드를 스캔하세요';

  @override
  String get synPair => '페어링';

  @override
  String get synSyncNow => '지금 동기화';

  @override
  String get synNameForExampleHome => '이름, 예: 집';

  @override
  String get synPairedTheFirstSyncIs => '페어링됨. 첫 동기화가 진행 중입니다.';

  @override
  String get synApply => '적용';

  @override
  String get synNoPairedDevicesYet => '아직 페어링된 기기가 없습니다';

  @override
  String get synTurnsOffSyncAndRemoves => '동기화를 끄고 모든 페어링을 제거합니다';

  @override
  String get synNumbersMatch => '숫자가 일치합니다';

  @override
  String get synShownToDevicesYouPair => '페어링하는 기기에 표시됩니다';

  @override
  String get synItWillNeedToPair => '동기화하려면 다시 페어링해야 합니다.';

  @override
  String get synForgetDevice => '기기를 잊을까요?';

  @override
  String get synSyncCopiesYourWholeVault =>
      '동기화는 Steam 로그인 토큰을 포함한 금고 전체를 페어링한 기기에 복사합니다. 로컬 네트워크에서 종단 간 암호화됩니다. 서버도 클라우드도 없습니다. 앱이 열려 있고 금고가 열려 있을 때만 작동합니다.';

  @override
  String get synAutoSync => '자동 동기화';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Steam 로그인 토큰을 포함한 금고 전체가 페어링한 기기로 갑니다. 로컬 네트워크에서 종단 간 암호화. 서버 없음, 클라우드 없음.';

  @override
  String get synSyncIsNotAvailableIn =>
      '브라우저에서는 동기화를 사용할 수 없습니다. Android, Linux 또는 데스크톱 앱을 사용하세요.';

  @override
  String get synDoesThisNumberMatchOn => '이 숫자가 두 기기에서 일치하나요?';

  @override
  String get synSync => '동기화';

  @override
  String get synWhileAPairedDeviceIs => '페어링된 기기에 연결할 수 있는 동안';

  @override
  String get synRemove => '제거';

  @override
  String get synShowCodeOnThisDevice => '이 기기에서 코드 보기';

  @override
  String get synTurnOnSync => '동기화를 켤까요?';

  @override
  String get synIgnore => '무시';

  @override
  String get synConnectByAddress => '주소로 연결';

  @override
  String get synTurnOffSync => '동기화 끄기';

  @override
  String get synShowACodeOrEnter => '코드를 보여주거나 입력하세요';

  @override
  String get synTrustThisNetwork => '이 네트워크 신뢰';

  @override
  String get synForgetAllDevices => '모든 기기 잊기';

  @override
  String get synApplyDeletions => '삭제를 적용할까요?';

  @override
  String get synNameOrLeaveEmptyTo => '이름, 건너뛰려면 비워 두세요';

  @override
  String get synEnterACode => '코드 입력';

  @override
  String get synForget => '잊기';

  @override
  String get synTurnOn => '켜기';

  @override
  String get synPairADevice => '기기 페어링';

  @override
  String get synPairedDevicesAreKept => '페어링된 기기는 유지됩니다';

  @override
  String get brsForget => '잊기';

  @override
  String get brsDoesThisNumberMatchIn => '이 숫자가 확장 프로그램과 일치하나요?';

  @override
  String get brsPairedTheBrowserCanNow => '페어링됨. 이제 브라우저가 코드를 요청할 수 있습니다.';

  @override
  String get brsSixWordsOrAQr => '6개의 단어 또는 QR 코드, 한 번만 유효';

  @override
  String get brsRelayAddress => '릴레이 주소';

  @override
  String get brsBrowsersOnThisDeviceReach => '이 기기의 브라우저는 127.0.0.1로 앱에 연결합니다';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      '현재 코드만 암호화된 채널 안으로 전송됩니다. 비밀 키는 절대 금고를 떠나지 않습니다.';

  @override
  String get brsPort => '포트';

  @override
  String get brsThisHostNameIsShown =>
      '이 호스트 이름은 다른 글자를 흉내 낼 수 있는 문자를 포함하므로 punycode로 표시됩니다. 주의 깊게 확인하세요.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      '브라우저 브리지에는 로컬 서버가 필요하며 웹 버전은 실행할 수 없습니다. 데스크톱 또는 모바일 앱을 사용하세요.';

  @override
  String get brsNothingYetRequestsShowHere =>
      '아직 없음. 앱이 실행되는 동안 요청이 여기에 표시됩니다.';

  @override
  String get brsBrowserBridge => '브라우저 브리지';

  @override
  String get brsLocal => '로컬';

  @override
  String get brsNoBrowsersPairedYet => '아직 페어링된 브라우저가 없습니다';

  @override
  String get brsDecline => '거절';

  @override
  String get brsRelay => '릴레이';

  @override
  String get brsPairingDidNotFinishTry => '페어링이 완료되지 않았습니다. 다시 시도하세요.';

  @override
  String get brsBrowserExtension => '브라우저 확장';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      '신뢰하는 동기화 네트워크의 브라우저는 앱에 연결할 수 있습니다. 모바일 데이터나 VPN에서는 절대 안 됨';

  @override
  String get brsPairABrowser => '브라우저 페어링';

  @override
  String get brsTrustedNetworks => '신뢰하는 네트워크';

  @override
  String get synTurnOnSyncAction => '동기화 켜기';

  @override
  String get steamAccountInvalid => '계정 이름이 유효하지 않습니다';

  @override
  String get steamPasswordInvalid => '비밀번호가 유효하지 않습니다';

  @override
  String get steamGuardCodeInvalid => 'Steam Guard 코드가 유효하지 않습니다';

  @override
  String get steamDeviceIdInvalid => '기기 ID가 유효하지 않습니다';

  @override
  String get steamSmsCodeInvalid => 'SMS 코드가 유효하지 않습니다';

  @override
  String get steamSmsRejected => '해당 SMS 코드가 받아들여지지 않았습니다';

  @override
  String get steamActivateFailed => 'Steam이 인증기를 활성화하지 않았습니다';

  @override
  String get steamTimeMissing => 'Steam이 시간을 반환하지 않았습니다';

  @override
  String get steamQrNotSignin => '해당 QR 코드는 Steam 로그인이 아닙니다.';

  @override
  String get steamSigninRejected => 'Steam이 해당 로그인을 받아들이지 않았습니다.';

  @override
  String get steamConfirmationInvalid => '확인이 유효하지 않습니다';

  @override
  String get steamSigninNotStarted => '로그인이 시작되지 않았습니다';

  @override
  String get steamSharedSecretMissing => '공유 비밀 키가 없습니다';

  @override
  String get steamIdInvalid => 'Steam ID가 유효하지 않습니다';

  @override
  String get steamIdentitySecretMissing => '아이덴티티 비밀 키가 없습니다';

  @override
  String get steamTimeInvalid => '시간이 유효하지 않습니다';

  @override
  String get steamSessionMissing => 'Steam 세션이 없습니다';

  @override
  String get steamKeyRejected => 'Steam이 로그인 키를 거부했습니다';

  @override
  String get steamPasswordTooLong => '비밀번호가 너무 깁니다';

  @override
  String get steamEncryptionFailed => '비밀번호 암호화에 실패했습니다';

  @override
  String get steamRefreshFailed => 'Steam이 세션을 갱신하지 않았습니다';

  @override
  String get steamQrRejected => 'Steam이 해당 로그인 QR을 거부했습니다.';

  @override
  String get steamResponseRejected => 'Steam의 응답이 거부되었습니다';

  @override
  String get steamAuthResponseRejected => 'Steam 인증기의 응답이 거부되었습니다';

  @override
  String get steamSigninAgain => '확인을 불러오려면 다시 로그인하세요.';

  @override
  String get steamSigninUnfinished => 'Steam이 로그인을 완료하지 않았습니다';

  @override
  String get steamUnreachable => 'Steam에 연결할 수 없었습니다';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam이 요청을 거부했습니다($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      '이 계정에는 이미 Steam 인증기가 있습니다. 제거하거나 SMS 코드를 완료한 후 다시 시도하세요.';

  @override
  String get steamAskedAgain => 'Steam이 인증기 코드를 다시 요청했습니다. SMS 코드를 다시 시도하세요.';

  @override
  String get steamDidNotAdd =>
      'Steam이 인증기를 추가하지 않았습니다. 이전 인증기를 제거하거나 SMS 코드를 완료한 후 다시 시도하세요.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam이 로그인을 완료하지 않았습니다. Steam 앱에서 승인하거나 다시 시도하세요.';

  @override
  String get steamNoConfirmations => 'Steam이 확인을 반환하지 않았습니다. 다시 로그인하세요.';

  @override
  String get steamRateLimitSetup => 'Steam이 인증기 설정을 제한하고 있습니다. 기다렸다가 다시 시도하세요.';

  @override
  String get steamRateLimitApproval =>
      'Steam이 로그인 승인을 제한하고 있습니다. 기다렸다가 다시 시도하세요.';

  @override
  String get steamQrExpired => '해당 로그인 QR이 만료되었습니다. 다른 기기에서 새로고침하고 다시 스캔하세요.';

  @override
  String get steamSessionExpiredSms =>
      'Steam 세션이 만료되었습니다. 다시 로그인한 후 SMS 코드를 완료하세요.';

  @override
  String get steamSessionExpiredQr =>
      'Steam 세션이 만료되었습니다. 다시 로그인한 후 QR 코드를 스캔하세요.';

  @override
  String get steamRequestUnfinished => 'Steam이 해당 요청을 완료할 수 없었습니다';

  @override
  String get steamAuthRejected => 'Steam이 인증기 요청을 거부했습니다';

  @override
  String get steamCodeMismatch => '인증기 코드가 일치하지 않았습니다. 다시 시도하세요.';

  @override
  String get steamAllowFailed => 'Steam이 확인을 허용하지 못했습니다';

  @override
  String get steamDenyFailed => 'Steam이 확인을 거부하지 못했습니다';

  @override
  String get steamSigninRejectedGeneric => 'Steam이 로그인을 거부했습니다';

  @override
  String get steamAddressRejected => 'Steam 주소가 거부되었습니다';

  @override
  String get steamRedirectRejected => 'Steam이 요청 밖으로 리디렉션했습니다';

  @override
  String get steamNativeOnly => 'Steam 등록, 확인, QR 로그인은 휴대폰과 데스크톱 앱에서 작동합니다';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Steam의 응답이 너무 컸습니다';

  @override
  String get steamUnreachableGeneric => 'Steam에 연결할 수 없었습니다';

  @override
  String get steamAccountGone => '해당 Steam 계정은 더 이상 금고에 없습니다';

  @override
  String get syncErrNotEnabled => '동기화가 꺼져 있습니다';

  @override
  String get syncErrLocked => '동기화하려면 금고 잠금을 해제하세요';

  @override
  String get syncErrNoNetwork => '사용 가능한 네트워크가 없습니다';

  @override
  String get syncErrNetworkNotAllowed => '이 네트워크는 동기화에 신뢰되지 않습니다';

  @override
  String get syncErrPeerNotFound => '다른 기기를 찾지 못했습니다';

  @override
  String get syncErrPeerUnreachable => '다른 기기에 연결할 수 없습니다';

  @override
  String get syncErrAuthFailed => '다른 기기를 확인할 수 없었습니다';

  @override
  String get syncErrVersionMismatch => '다른 기기가 호환되지 않는 버전을 실행 중입니다';

  @override
  String get syncErrTimeout => '동기화 시간이 초과되었습니다';

  @override
  String get syncErrTooLarge => '동기화 데이터가 너무 컸습니다';

  @override
  String get syncErrMergeNeedsConfirm => '동기화가 많은 계정을 삭제하려 합니다';

  @override
  String get syncErrPairingExpired => '페어링 코드가 만료되었습니다';

  @override
  String get syncErrPairingFailed => '페어링 코드가 일치하지 않습니다';

  @override
  String get syncErrCancelled => '동기화가 취소되었습니다';

  @override
  String get syncErrInternal => '동기화에 실패했습니다';

  @override
  String get syncHintNetworkNotAllowed => '아래에서 이 네트워크를 신뢰하거나 신뢰하는 네트워크에 연결하세요';

  @override
  String get syncHintNoNetwork => 'wifi 또는 이더넷에 연결하세요';

  @override
  String get syncPaused => '일시 중지됨';

  @override
  String get syncFailed => '동기화 실패';

  @override
  String syncLastSync(String time) {
    return '마지막 동기화: $time';
  }

  @override
  String get syncNoSyncYet => '아직 동기화되지 않음';

  @override
  String get comfortAsk => '매번 묻기';

  @override
  String get comfortActive => 'Sigilbox가 열려 있고 활성일 때만';

  @override
  String get comfortUnlocked => '금고가 열려 있는 동안';

  @override
  String get comfortAskSub => '모든 코드 요청이 여기에 승인 프롬프트를 표시합니다';

  @override
  String get comfortActiveSub => '앱이 전면에 있는 동안 연결된 사이트에 자동으로 응답합니다';

  @override
  String get comfortUnlockedSub =>
      '백그라운드에서도 연결된 사이트에 응답합니다. 완전히 신뢰하는 브라우저에만 사용하세요';

  @override
  String get brAuditCodeServed => '코드 제공됨';

  @override
  String get brAuditLinkDenied => '연결 거부됨';

  @override
  String get brAuditLinked => '연결됨';

  @override
  String get brAuditDeniedLocked => '거부됨, 금고 잠김';

  @override
  String get brAuditDeniedDeclined => '거부됨, 거절됨';

  @override
  String get brAuditDeniedInactive => '거부됨, 비활성';

  @override
  String get brAuditDeniedUnlinked => '거부됨, 사이트 미연결';

  @override
  String get brAuditDeniedRate => '거부됨, 속도 제한';

  @override
  String get brAuditDeniedUnsupported => '거부됨, 미지원';

  @override
  String wordNumber(int n) {
    return '$n번째 단어';
  }

  @override
  String pairingWith(String name) {
    return '$name와(과)';
  }

  @override
  String promptAccount(String label) {
    return '계정: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser가 이 계정을 다음에 연결하려 합니다:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser가 다음에서 사용할 현재 코드를 요청합니다:';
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
    return '포트 $port를 이 기기에서 사용할 수 없습니다';
  }

  @override
  String get brLanBindFailed => 'LAN 리스너가 이 네트워크에 바인딩할 수 없었습니다';

  @override
  String get disguiseSearchEvents => '일정 검색';

  @override
  String get stfAccountNameLabel => '계정 이름';

  @override
  String get synDeviceName => '기기 이름';

  @override
  String get synTrustNetworkAutoSync => '자동 동기화를 위해 이 네트워크를 신뢰할까요?';

  @override
  String get brTurnOnBridge => '브라우저 브리지를 켤까요?';

  @override
  String get brRelayAddress => '릴레이 주소';

  @override
  String get brPairedBrowsers => '페어링된 브라우저';

  @override
  String get brRecentRequests => '최근 요청';

  @override
  String syncLastSyncFull(String time, String details) {
    return '마지막 동기화: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#개 추가됨',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#개 업데이트됨',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#개 삭제됨',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => '변경 사항 없음';

  @override
  String get synJustNow => '방금';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#분 전',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#시간 전',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '#일 전',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다른 기기에서 계정 #개를 삭제했습니다. 같은 삭제를 여기에 적용하거나 무시하세요.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => '페어링된 기기';

  @override
  String get synAllowedNetworks => '허용된 네트워크';

  @override
  String get synNetworkAlreadyTrusted => '이 네트워크는 이미 신뢰되었습니다';

  @override
  String get synAutoSyncOnlyTrusted => '자동 동기화는 신뢰된 네트워크에서만 실행됩니다';

  @override
  String get synOnlyWifiEthernet =>
      'wifi 또는 이더넷에서만 사용 가능하며 셀룰러나 VPN에서는 사용할 수 없습니다';

  @override
  String get synNetworkFallback => '네트워크';

  @override
  String get synCurrentNetwork => '현재 네트워크';

  @override
  String get synTrusted => '신뢰됨';

  @override
  String get synTurnOffHeader => '끄기';

  @override
  String get synReady => '준비됨';

  @override
  String get synLookingForOther => '다른 기기를 찾는 중';

  @override
  String get synSyncingState => '동기화 중';

  @override
  String get synOnTrustedNetwork => '신뢰된 네트워크에서';

  @override
  String get synPairingWorksNoTrust =>
      '이 네트워크에서 페어링이 가능합니다. 자동 동기화에는 신뢰가 필요합니다.';

  @override
  String get synBothDevicesOpen => '두 기기가 모두 열려 있고 잠금 해제되어 같은 네트워크에 있어야 합니다';

  @override
  String get synRemoveTrustedNetworkQ => '신뢰된 네트워크를 제거할까요?';

  @override
  String get synAutoSyncNoLongerRuns => '이 네트워크에서 자동 동기화가 더 이상 실행되지 않습니다.';

  @override
  String get synForgetAllDevicesQ => '모든 기기를 잊을까요?';

  @override
  String get synTurnOffSyncQ => '동기화를 끌까요?';

  @override
  String get synEveryPairingRemoved => '모든 페어링이 제거됩니다. 기기를 다시 페어링해야 합니다.';

  @override
  String get synSyncStopsPairingsKept => '동기화가 중지됩니다. 페어링은 다음을 위해 유지됩니다.';

  @override
  String get synForgetAll => '모두 잊기';

  @override
  String get synTurnOffAction => '끄기';

  @override
  String get synWordsDoNotMatch => '이 단어들은 어떤 페어링 코드와도 일치하지 않습니다';

  @override
  String get synEnterAllSixWords => '여섯 단어를 모두 공백으로 구분하여 입력하세요';

  @override
  String get synShowPairingCode => '페어링 코드 표시';

  @override
  String get synEnterPairingCode => '페어링 코드 입력';

  @override
  String get synOrTypeSixWords => '또는 여섯 단어를 공백으로 구분하여 입력';

  @override
  String get synHostPortExample => '호스트:포트, 예 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return '$seconds초 후에 만료됩니다. 코드는 한 번만 사용할 수 있습니다.';
  }

  @override
  String get brTurnOnBody =>
      '페어링된 브라우저 확장 프로그램이 웹사이트에 연결한 계정의 코드를 이 앱에 요청할 수 있습니다. 연결된 사이트의 코드만 암호화된 채널을 통해 페어링한 브라우저로만 앱을 떠납니다. 다른 것은 공유되지 않습니다.';

  @override
  String brWhenMayGetCodes(String name) {
    return '$name이 언제 코드를 받을 수 있습니까?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return '$name을(를) 잊을까요?';
  }

  @override
  String get brBrowserUnpairedBody =>
      '브라우저는 즉시 페어링 해제되며 코드를 요청하려면 다시 페어링해야 합니다.';

  @override
  String get brBridgeIntroBody =>
      'Sigilbox 브라우저 확장 프로그램은 웹사이트에 연결한 계정의 현재 코드를 이 앱에 요청할 수 있습니다. 연결된 사이트의 코드만 암호화된 채널을 통해 페어링한 브라우저로만 앱을 떠납니다. 비밀, 계정, 웹사이트는 절대 전송되지 않습니다.';

  @override
  String get brRelaySetAddressFirst => '직접 호스팅하는 relay 서버를 통해. 먼저 주소를 설정하세요';

  @override
  String brThroughRelayUrl(String url) {
    return '$url을(를) 통해';
  }

  @override
  String get brNotSet => '설정되지 않음';

  @override
  String brEnterInExtension(int seconds) {
    return '확장 프로그램에 입력하세요. $seconds초 후에 만료됩니다. 코드는 한 번만 사용할 수 있습니다.';
  }

  @override
  String get brLinkWebsiteQ => '웹사이트를 연결할까요?';

  @override
  String get brSendCodeQ => '코드를 보낼까요?';

  @override
  String get brLinkAction => '연결';

  @override
  String get brSendOnce => '한 번 보내기';

  @override
  String get brPortHint => '1024에서 65535까지, 기본값 47892';

  @override
  String get setNewPin => '새 PIN';

  @override
  String get setRemovePassphraseBody =>
      '이 기기에서 금고에 더 이상 암호 문구가 필요하지 않습니다. 앱 저장소를 열 수 있는 사람은 누구나 금고를 열 수 있습니다.';

  @override
  String get setRemoveHardwareBody =>
      '하드웨어 키가 더 이상 이 금고를 보호하지 않습니다. 암호 문구만 필요합니다.';

  @override
  String get setRemoveDuressBody => '협박 PIN이 작동을 멈춥니다. 금고가 삭제되지는 않습니다.';

  @override
  String get setupPinWeakBody =>
      '금고 파일을 복사한 사람은 PIN을 빠르게 알아낼 수 있습니다. 비밀번호나 하드웨어 키가 훨씬 강력합니다.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '계정 #개를 가져올 수 있습니다',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Steam에 로그인';

  @override
  String get stfSteamGuardCodeLabel => 'Steam Guard 코드';

  @override
  String get stfWaitingForSteam => 'Steam을 기다리는 중';

  @override
  String get stfConfirmBySms => 'SMS로 확인';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard가 켜져 있습니다';

  @override
  String get stfWebCannotCall =>
      '브라우저는 Steam에 접근할 수 없습니다. Steam Guard를 등록하고 확인을 허용하려면 휴대폰이나 데스크톱 앱을 사용하세요. 금고에 있는 코드는 여기서 계속 사용할 수 있습니다.';

  @override
  String get stfMoveSteamGuardBody =>
      'Steam Guard가 이 기기로 옮겨집니다. Steam은 이메일 코드, 현재 인증기의 코드 또는 Steam 앱의 승인을 요청할 수 있습니다. 비밀번호는 Steam으로 전송되며 저장되지 않습니다.';

  @override
  String get stfSignInLoadBody =>
      '로그인하여 이 계정의 확인을 불러옵니다. 비밀번호는 Steam으로 전송되며 저장되지 않습니다.';

  @override
  String get stfHidePassword => '비밀번호 숨기기';

  @override
  String get stfShowPassword => '비밀번호 표시';

  @override
  String get stfEnterEmailCode => 'Steam이 이메일로 보낸 코드를 입력하세요.';

  @override
  String get stfEnterAuthCode => '현재 활성화된 인증기의 코드를 입력하세요.';

  @override
  String get stfWriteRevocation =>
      'SMS 코드를 입력하기 전에 해지 코드를 적어 두세요. 이 기기를 잃어버리면 Steam이 사용합니다. 인증기는 이미 금고에 저장되어 있습니다.';

  @override
  String get stfSmsCode => 'SMS 코드';

  @override
  String get stfSteamNoCode => 'Steam이 코드를 반환하지 않았습니다';

  @override
  String get stfSetupGone => 'Steam 설정이 더 이상 금고에 없습니다';

  @override
  String get stcCannotConfirmYet =>
      '이 계정은 코드를 만들 수 있지만 아직 거래를 확인할 수 없습니다. Steam Guard를 등록하거나 identity secret과 device id가 포함된 maFile을 가져오세요.';

  @override
  String get stcConfirmationsForGuard => '확인은 Steam Guard 계정용입니다.';

  @override
  String get stcSignInOnceConfirmations =>
      '한 번 로그인하면 Sigilbox가 Steam에 대기 중인 항목을 물어볼 수 있습니다. 세션은 금고에 남습니다.';

  @override
  String get stqSignInOnceApprove => '한 번 로그인하면 Sigilbox가 이 로그인을 승인할 수 있습니다.';

  @override
  String get stqSharedSecretMissing => 'shared secret이 없습니다';

  @override
  String get stqSignInLink => '로그인 링크';

  @override
  String get stqCanFinish => 'Steam이 해당 기기에서 로그인을 완료할 수 있습니다.';

  @override
  String get stqDenied => '해당 로그인이 거부되었습니다.';

  @override
  String get stqLocationMismatch => '로그인 위치가 이 기기와 일치하지 않습니다.';

  @override
  String get stqManyAttempts => 'Steam이 이 요청에서 많은 로그인 시도를 감지했습니다.';

  @override
  String get stqNetworkNew => '이 네트워크는 이전에 로그인한 적이 없습니다.';

  @override
  String get stqSteamSignIn => 'Steam 로그인';

  @override
  String get stqSteamClient => 'Steam 클라이언트';

  @override
  String get stqMobileApp => '모바일 앱';

  @override
  String get stqUnknownDevice => '알 수 없는 기기';

  @override
  String get bioUnlockSigilbox => 'Sigilbox 잠금 해제';
}
