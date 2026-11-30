// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get confirm => 'Onayla';

  @override
  String get back => 'Geri';

  @override
  String get next => 'İleri';

  @override
  String get password => 'Parola';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get close => 'Kapat';

  @override
  String get done => 'Bitti';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Parola cümlenizi girin';

  @override
  String get useBiometrics => 'Biyometri kullan';

  @override
  String get useBiometricsUnlock => 'Kilidi açmak için biyometri kullanın';

  @override
  String get biometricsLockedOut =>
      'Biyometri kilitlendi. Parola cümlenizi kullanın ya da daha sonra yeniden deneyin';

  @override
  String get biometricsFailed => 'Biyometri kasanın kilidini açamadı';

  @override
  String get hardwareKeyRequired => 'Donanım anahtarı gerekli';

  @override
  String get hardwareKeyNotRead => 'Donanım anahtarı okunamadı';

  @override
  String get hardwareKeyTouch => 'Donanım anahtarına dokunun';

  @override
  String get enterPasswordThenKey =>
      'Parolayı girin, ardından donanım anahtarına dokunun';

  @override
  String get enterPinThenKey =>
      'PIN\'i girin, ardından donanım anahtarına dokunun';

  @override
  String get deviceCannotReadKey => 'Bu aygıt donanım anahtarını okuyamıyor';

  @override
  String get hardwareKeyTransportHint =>
      'Linux ve Android\'de USB. Android ve iOS\'ta NFC.';

  @override
  String get passphraseMismatch => 'Parola cümlesi eşleşmiyor';

  @override
  String get pinPadHint => 'PIN\'inizi girin';

  @override
  String get setupWelcomeTitle => 'Kasa mühürlü';

  @override
  String get setupChooseLock => 'Bir kilit seçin';

  @override
  String get setupSetLock => 'Kilit belirle';

  @override
  String get setupChoosePin => 'Bir PIN seçin';

  @override
  String get setupEnterPinAgain => 'PIN\'i yeniden girin';

  @override
  String get setupConfirmPassword => 'Parolayı onayla';

  @override
  String get setupCreateVault => 'Kasa oluştur';

  @override
  String get setupPinsMismatch => 'PIN\'ler eşleşmiyor';

  @override
  String get setupPasswordsMismatch => 'Parolalar eşleşmiyor';

  @override
  String get setupPinLength => 'PIN 6 ile 12 hane arasında olmalı';

  @override
  String get setupAddAccount => 'İstediğiniz gibi bir hesap ekleyin';

  @override
  String get setupCodesStayHere => 'Kodlar burada kalır';

  @override
  String get setupImportBackup => 'Bir yedek ya da dışa aktarma içe aktarın';

  @override
  String get setupSkipForNow => 'Şimdilik atla';

  @override
  String get setupStartAgain => 'Baştan başla';

  @override
  String get importAccountsTitle => 'Hesapları içe aktar';

  @override
  String get importAccountsBody =>
      'Kasaya ekleyin ya da daha önce kaydedilen tüm hesapların yerine geçirin.';

  @override
  String get importFinished => 'İçe aktarma tamamlandı.';

  @override
  String get importFileUnreadable => 'O dosya okunamadı';

  @override
  String get backupPassword => 'Yedek parolası';

  @override
  String get chooseFile => 'Dosya seç';

  @override
  String get continueButton => 'Devam';

  @override
  String get replace => 'Yerine koy';

  @override
  String get supportedFormats => 'Desteklenen biçimler';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hesap içe aktarıldı.',
      one: '# hesap içe aktarıldı.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# kayıt atlandı.',
      one: '# kayıt atlandı.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'QR tara';

  @override
  String get cameraUnavailable =>
      'Kamera kullanılamıyor. Bunun yerine bağlantıyı yapıştırın.';

  @override
  String get shareQrTitle => 'QR olarak paylaş';

  @override
  String get shareQrWarning =>
      'Bunu tarayan herkes kodlarınızı üretebilir. Yalnızca kendi aygıtınıza gösterin.';

  @override
  String get accountGone => 'O hesap artık yok';

  @override
  String get vaultOpenError => 'Kasa açılamadı';

  @override
  String get startFreshTitle => 'Baştan mı başlansın?';

  @override
  String get startFresh => 'Baştan başla';

  @override
  String get startFreshDelete => 'Sil ve baştan başla';

  @override
  String get startFreshFromBackup => 'Bir yedekten baştan başla';

  @override
  String get addAccountTitle => 'Hesap ekle';

  @override
  String get addScanQr => 'QR tara';

  @override
  String get addScanQrHint => 'Kamerayı bir kurulum koduna doğrultun';

  @override
  String get addManual => 'Elle gir';

  @override
  String get addManualHint => 'Gizli anahtarı ve ayrıntıları kendiniz yazın';

  @override
  String get addImportFile => 'Dosya içe aktar';

  @override
  String get addImportFileHint => 'Başka bir uygulamadan hesap getirin';

  @override
  String get addImportImage => 'QR görseli içe aktar';

  @override
  String get addImportImageHint =>
      'Ekran görüntüsünden ya da fotoğraftan kurulum kodları okuyun';

  @override
  String get addPasteLink => 'Bağlantı yapıştır';

  @override
  String get addPasteLinkHint => 'Panodaki bir otpauth bağlantısını kullanın';

  @override
  String get addSteam => 'Steam Guard kur';

  @override
  String get addSteamHint => 'Bir Steam doğrulayıcısını buraya taşıyın';

  @override
  String get vaultBrokenBody =>
      'Bozuk kasa dosyası sonsuza dek silinir. Yalnızca orada bulunanlar geri getirilemez.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '# saniye içinde kapanır',
      one: '# saniye içinde kapanır',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'otpauth bağlantısı';

  @override
  String get biometricInvalidated =>
      'Bu aygıtta biyometri değişti. Parola cümlenizle kilidi açın, ardından biyometrik kilit açmayı yeniden etkinleştirin';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '# saniye içinde yeniden deneyin',
      one: '# saniye içinde yeniden deneyin',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Anahtarı bir Linux ya da Android aygıtına takın ya da bir Android ya da iOS telefona yaklaştırın.';

  @override
  String get importPickFileBody =>
      'Başka bir uygulamadan dışa aktarılmış bir dosya seçin. Şifreli dosyalar yedek parolalarını sorar. Sigilbox kasa kopyaları ve yedekleri, yazıldıkları sırada geçerli olan parola cümlesiyle açılır.';

  @override
  String enterBackupPasswordFor(String app) {
    return '$app yedek parolasını girin';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hesap',
      one: '# hesap',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Ekle';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'İçe aktarma tamamlandı. # kayıt atlandı.',
      one: 'İçe aktarma tamamlandı. # kayıt atlandı.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Dil';

  @override
  String get systemDefault => 'Sistem dili';

  @override
  String get setupPinExplain =>
      'PIN 6 ile 12 hanelidir. Parola en az 8 karakterdir. Telefon ya da masaüstünde bunu atlayabilirsiniz. Tarayıcı kasası her zaman parola cümlesi ister.';

  @override
  String get setupRestoreExplain =>
      'Bir yedek ya da tohum dosyası içe aktarın, ardından yeni bir kilit seçin. Bu aygıtta artık okunabilir bir kasa yok.';

  @override
  String get setupAddExplain =>
      'QR kodu tarayın, otpauth bağlantısı yapıştırın, gizli anahtar yazın, yedek içe aktarın ya da telefon ya da masaüstü uygulamasında Steam Guard kaydedin.';

  @override
  String get setupVaultExplain =>
      'Gizli anahtarlar AES-256-GCM kasasında durur. PIN ya da parola anahtarı Argon2id ile sarar ve ayrıca YubiKey de istenebilir. Android ekran görüntülerini engeller ve kopyalanan kodlar kendiliğinden silinebilir.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox bu aygıtta TOTP, HOTP ve Steam Guard kodları üretir. Kodlar burada kalır. Steam kaydı, onaylar ve QR ile giriş Steam\'e yalnızca siz başlattığınızda ulaşır.';

  @override
  String get vaultEmptyTitle => 'Henüz hesap yok';

  @override
  String get vaultEmptyBody => 'TOTP, HOTP ya da Steam Guard hesabı ekleyin.';

  @override
  String get vaultNoMatch => 'Eşleşme yok';

  @override
  String get vaultNoMatchHint => 'Başka bir arama ya da grup deneyin.';

  @override
  String get vaultAllAccounts => 'Tüm hesaplar';

  @override
  String get vaultFavorites => 'Sık kullanılanlar';

  @override
  String get vaultGroups => 'Gruplar';

  @override
  String get search => 'Ara';

  @override
  String get searchShortcut => 'Ara (Ctrl+F)';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get settings => 'Ayarlar';

  @override
  String get sync => 'Eşitle';

  @override
  String get import => 'İçe aktar';

  @override
  String get lock => 'Kilitle';

  @override
  String get lockShortcut => 'Kilitle (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Hesap ekle (Ctrl+N)';

  @override
  String get lockNeedsPin => 'Kilit, PIN belirlendikten sonra kullanılabilir';

  @override
  String get moreActions => 'Diğer işlemler';

  @override
  String get edit => 'Düzenle';

  @override
  String get shareAccount => 'Bu hesabı paylaş';

  @override
  String get showQrCode => 'QR kodunu göster';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountBody => 'Bu, gizli anahtarı kasadan kaldırır.';

  @override
  String get shareQrBody =>
      'QR kodu hesabın gizli anahtarını taşır. Tarayan herkes kodlarınızı üretebilir.';

  @override
  String get pinToTop => 'Başa sabitle';

  @override
  String get unpin => 'Sabitlemeyi kaldır';

  @override
  String get nextCode => 'Sonraki kod';

  @override
  String get confirmations => 'Onaylar';

  @override
  String get approveSignIn => 'Giriş onayla';

  @override
  String get finishSteamSetup => 'Steam kurulumunu bitir';

  @override
  String get signInWithQr => 'QR ile giriş';

  @override
  String get linkedWebsites => 'Bağlı siteler';

  @override
  String get confirmPassphrase => 'Parola cümlesini onayla';

  @override
  String get passphrase => 'Parola cümlesi';

  @override
  String get retry => 'Yeniden dene';

  @override
  String backupFailing(String error) {
    return 'Otomatik yedekler başarısız oluyor. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Eşleşmiş bir tarayıcı bu hesabın kodunu şuralarda isteyebilir:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'kodun süresi # saniye içinde dolar',
      one: 'kodun süresi # saniye içinde dolar',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Açık';

  @override
  String get off => 'Kapalı';

  @override
  String get chooseIcon => 'Simge seç';

  @override
  String get searchIcons => 'Simge ara';

  @override
  String get iconAuto => 'Oto';

  @override
  String get iconLetter => 'Harf';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# saniye',
      one: '# saniye',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# dakika',
      one: '# dakika',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'Hemen';

  @override
  String get autoLockNever => 'Asla';

  @override
  String get sortIssuer => 'Yayıncı';

  @override
  String get sortAccountName => 'Hesap adı';

  @override
  String get sortManual => 'Elle';

  @override
  String get launcherCalculator => 'Hesap makinesi';

  @override
  String get launcherCalendar => 'Takvim';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get secDisplay => 'Ekran';

  @override
  String get secSecurity => 'Güvenlik';

  @override
  String get secBackup => 'Yedekleme ve içe aktarma';

  @override
  String get secSync => 'Eşitleme';

  @override
  String get secBrowser => 'Tarayıcı uzantısı';

  @override
  String get secAbout => 'Hakkında';

  @override
  String get appearanceTile => 'Görünüm';

  @override
  String get appearanceSubtitle => 'Tema, vurgu, yazı tipleri ve boyutlar';

  @override
  String get sortTile => 'Sıralama';

  @override
  String get hideCodesTile => 'Dokunana dek kodları gizle';

  @override
  String get keepAwakeTile => 'Ekranı açık tut';

  @override
  String get vaultPassphrase => 'Kasa parola cümlesi';

  @override
  String get passphraseType => 'Parola cümlesi türü';

  @override
  String get changePassphrase => 'Parola cümlesini değiştir';

  @override
  String get removePassphrase => 'Parola cümlesini kaldır';

  @override
  String get passphraseUpdated => 'Parola cümlesi güncellendi';

  @override
  String get passphraseRemoved => 'Parola cümlesi kaldırıldı';

  @override
  String get currentPassphrase => 'Geçerli parola cümlesi';

  @override
  String get newPassword => 'Yeni parola';

  @override
  String get atLeast8 => 'En az 8 karakter';

  @override
  String get pinDigits => '4 ile 12 hane';

  @override
  String get pinWeakWarning =>
      'Kasa dosyasını kopyalayan biri PIN\'i hızla tahmin edebilir. Parola ya da donanım anahtarı çok daha güçlüdür.';

  @override
  String get passwordsMismatch => 'Parolalar eşleşmiyor';

  @override
  String get entriesMismatch => 'Girdiler eşleşmiyor';

  @override
  String get confirmMismatch => 'Onay eşleşmiyor';

  @override
  String get repeat => 'Yinele';

  @override
  String get current => 'Geçerli';

  @override
  String get autoLockTile => 'Otomatik kilitleme';

  @override
  String get biometricUnlock => 'Biyometrik kilit açma';

  @override
  String get biometricSubtitle =>
      'Parmak izi ya da yüzle açar. Anahtar Android Keystore\'da kalır';

  @override
  String get biometricStoreKey => 'Kasa anahtarını güvenli depolamada saklar';

  @override
  String get biometricHardwareConflict =>
      'Biyometri kullanmadan önce donanım anahtarını kapatın';

  @override
  String get noBiometrics => 'Bu aygıtta biyometri yok';

  @override
  String get hardwareKeyEnroll => 'Donanım anahtarı kaydet';

  @override
  String get hardwareKeyEnrolled => 'Donanım anahtarı kaydedildi';

  @override
  String get hardwareKeyRemoved => 'Donanım anahtarı kaldırıldı';

  @override
  String get hardwareKeyRemove => 'Donanım anahtarını kaldır';

  @override
  String get hardwareKeyReplace => 'Donanım anahtarını değiştir';

  @override
  String get hardwareKeySubtitle =>
      'Yuva 2\'de YubiKey HMAC-SHA1, USB ya da NFC ile, PIN ya da parolaya ek olarak';

  @override
  String get hardwareKeyTransport =>
      'Linux ve Android\'de USB. Android ve iOS\'ta NFC';

  @override
  String get blockScreenshots => 'Ekran görüntülerini engelle';

  @override
  String get blockScreenshotsAndroid =>
      'Android ekran görüntüsünü ve ekran kaydını engeller';

  @override
  String get blockScreenshotsOther =>
      'Yalnızca Android. Diğer platformlar kodları uygulama seçicide örter';

  @override
  String get clipboardTile => 'Panoyu temizle';

  @override
  String get clipboardSection => 'Pano';

  @override
  String get duressPin => 'Baskı PIN\'i';

  @override
  String get duressPinSet => 'Baskı PIN\'i belirle';

  @override
  String get duressPinChange => 'Baskı PIN\'ini değiştir';

  @override
  String get duressPinRemove => 'Baskı PIN\'ini kaldır';

  @override
  String get duressPinSaved => 'Baskı PIN\'i kaydedildi';

  @override
  String get duressPinWipes => 'Baskı PIN\'i kasayı siler';

  @override
  String get duressScreen => 'Baskı ekranı';

  @override
  String get duressKeepDisguise =>
      'Kılık yerinde kalır. Yalnızca bir yedekten geri yükleyin';

  @override
  String get disguiseTile => 'Kılık';

  @override
  String get disguiseSubtitle => 'Kılığı açar ve kodları göstermez';

  @override
  String get launcherIcon => 'Uygulama simgesi';

  @override
  String launcherAppliedNote(String label) {
    return '$label. Ana ekranın güncellenmesi biraz sürebilir';
  }

  @override
  String get needsPinFirst => 'Önce PIN ya da parola belirleyin';

  @override
  String get lockTile => 'Kilit';

  @override
  String get processSandbox => 'Süreç korumalı alanı';

  @override
  String get autoBackups => 'Otomatik yedekler';

  @override
  String get backupCopyNote =>
      'Şifreli kasanın kopyaları, parola cümlenizle korunur';

  @override
  String get backupNoPassphraseNote =>
      'Yedekler şifreli kasayı kopyalar, bu yüzden yalnızca parola cümlesiyle okunabilirler. Bu kasanın parola cümlesi yok.';

  @override
  String get backupNeedFolder =>
      'Otomatik yedekler uygulamanın yazabildiği bir klasör ister. Bu platformda Dışa aktar\'ı kullanın.';

  @override
  String get backupNow => 'Şimdi yedekle';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get backupVerified => 'Yedek yazıldı ve doğrulandı';

  @override
  String get backupFolderHint =>
      'Korumalı alan yüzünden Belgeler, İndirilenler ya da Masaüstü içinde bir klasör seçin';

  @override
  String get folderBad => 'O klasör kullanılamadı';

  @override
  String get folderTile => 'Klasör';

  @override
  String get frequencyTile => 'Sıklık';

  @override
  String get freqAfterChange => 'Her değişiklikten sonra';

  @override
  String get freqDaily => 'Günlük';

  @override
  String get freqWeekly => 'Haftalık';

  @override
  String get backupsToKeep => 'Saklanacak yedekler';

  @override
  String get lastBackup => 'Son yedek';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Henüz yedek yazılmadı';

  @override
  String get notChosen => 'Seçilmedi';

  @override
  String get exportEncrypted => 'Şifreli yedek dışa aktar';

  @override
  String get exportSeed => 'Tohum dosyası dışa aktar';

  @override
  String get seedSavedNote => 'Tohum dosyası kaydedildi. Şifreli değil';

  @override
  String get exportCancelled => 'Dışa aktarma iptal edildi';

  @override
  String get confirmExportTitle => 'Dışa aktarmayı onayla';

  @override
  String get confirmEraseTitle => 'Silmeyi onayla';

  @override
  String get confirmWipeTitle => 'Yok etmeyi onayla';

  @override
  String get typeExport => 'EXPORT yazın';

  @override
  String get typeErase => 'ERASE yazın';

  @override
  String get typeWipe => 'WIPE yazın';

  @override
  String get wipeNotEnabled => 'Yok etme etkinleştirilmemişti';

  @override
  String get notEncryptedConfirm => 'Şifreli değil. Kaydetmeden önce onaylayın';

  @override
  String get eraseVault => 'Kasayı sil';

  @override
  String get eraseVaultSubtitle =>
      'Tüm hesapları siler ve kurulumu yeniden gösterir';

  @override
  String get eraseConfirmBody =>
      'Bu, aygıttaki tüm hesapları siler. Daha önce kaydettiğiniz yedekler silinmez. Geri alınamaz.';

  @override
  String get erase => 'Sil';

  @override
  String get importTile => 'İçe aktar';

  @override
  String get syncOff => 'Kapalı. Yerel ağınızda aygıtlar eşleştirin';

  @override
  String get syncOn => 'Açık. Aygıtlar yerel ağınızda eşleşir';

  @override
  String get bridgeTile => 'Tarayıcı köprüsü';

  @override
  String get bridgeOff =>
      'Kapalı. Eşleşmiş bir tarayıcının kod istemesine izin verin';

  @override
  String get bridgeOn =>
      'Açık. Eşleşmiş tarayıcılar bağlı siteler için kod isteyebilir';

  @override
  String get steamAlerts => 'Steam onay uyarıları';

  @override
  String get steamAlertsSubtitle =>
      'Kasa açıkken uyarır. Kilitlenince denetimler durur.';

  @override
  String get needsAttention => 'Dikkatiniz gerekiyor';

  @override
  String get checking => 'Denetleniyor';

  @override
  String get livePreviewNote => 'Canlı önizleme, her yerde uygulanır';

  @override
  String aboutVersion(String version) {
    return 'Sürüm $version. Apache License 2.0. Kodlar aygıtta üretilir.';
  }

  @override
  String get noneSet => 'Hiçbiri ayarlanmadı';

  @override
  String get notAvailableBrowser => 'Tarayıcıda kullanılamaz';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# bayt',
      one: '# bayt',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size KB';
  }

  @override
  String get enrollHardwareKeyTitle => 'Donanım anahtarı kaydet';

  @override
  String get whileAppOpen => 'Sigilbox açıkken';

  @override
  String get themeSigilDark => 'Sigil koyu';

  @override
  String get themeAmoled => 'Amoled siyah';

  @override
  String get themePaperLight => 'Kâğıt açık';

  @override
  String get themeDusk => 'Alacakaranlık';

  @override
  String get themeContrast => 'Yüksek kontrast';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get accentCopper => 'Bakır';

  @override
  String get accentAmber => 'Kehribar';

  @override
  String get accentRose => 'Gül';

  @override
  String get accentViolet => 'Menekşe';

  @override
  String get accentIndigo => 'Çivit';

  @override
  String get accentAzure => 'Gök mavisi';

  @override
  String get accentTeal => 'Deniz mavisi';

  @override
  String get accentGreen => 'Yeşil';

  @override
  String get accentLime => 'Limon yeşili';

  @override
  String get accentGraphite => 'Grafit';

  @override
  String get accentCustom => 'Özel';

  @override
  String get fontSameAsInterface => 'Arayüzle aynı';

  @override
  String get densityCompact => 'Sıkı';

  @override
  String get densityComfortable => 'Rahat';

  @override
  String get densitySpacious => 'Ferah';

  @override
  String get sizeSmall => 'Küçük';

  @override
  String get sizeMedium => 'Orta';

  @override
  String get sizeLarge => 'Büyük';

  @override
  String get sizeXlarge => 'Çok büyük';

  @override
  String get cornerSharp => 'Keskin';

  @override
  String get cornerRounded => 'Yuvarlatılmış';

  @override
  String get cornerRound => 'Yuvarlak';

  @override
  String get motionSystem => 'Sistem';

  @override
  String get motionReduce => 'Azalt';

  @override
  String get motionFull => 'Tam';

  @override
  String get appearancePreview => 'Önizleme';

  @override
  String get appearancePreviewNote =>
      'Kodlarınız ve ayarlarınız kilit ekranı dahil her yerde bu renkleri ve yazı tiplerini kullanır.';

  @override
  String get accentAdjusted => 'Okunabilirlik için ayarlandı';

  @override
  String get themeSection => 'Tema';

  @override
  String get accentSection => 'Vurgu';

  @override
  String get interfaceFont => 'Arayüz yazı tipi';

  @override
  String get codeFontTile => 'Kod yazı tipi';

  @override
  String textSize(int percent) {
    return 'Metin boyutu %$percent';
  }

  @override
  String get reset => 'Sıfırla';

  @override
  String get densityTile => 'Yoğunluk';

  @override
  String get codeSizeTile => 'Kod boyutu';

  @override
  String get cornersTile => 'Köşeler';

  @override
  String get motionTile => 'Animasyonlar';

  @override
  String get countdownRings => 'Geri sayım halkaları';

  @override
  String get resetAppearance => 'Görünümü sıfırla';

  @override
  String get resetAppearanceBody =>
      'Tema, vurgu, yazı tipleri, boyutlar ve yoğunluk varsayılanlara döner.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Tema $name';
  }

  @override
  String get formAccount => 'Hesap';

  @override
  String get formAddWebsite => 'Site ekle';

  @override
  String get formAlgorithm => 'Algoritma';

  @override
  String get formAlreadyListed => 'Zaten listede';

  @override
  String get formMaxWebsites => 'Hesap başına en çok 5 site';

  @override
  String get formCounter => 'Sayaç';

  @override
  String get formDeviceId => 'Aygıt kimliği';

  @override
  String get formDigits => 'Haneler';

  @override
  String get formEditTitle => 'Hesabı düzenle';

  @override
  String get formGroup => 'Grup';

  @override
  String get formWebsitesHint =>
      'Eşleşmiş tarayıcının kullanabileceği alan adları, örneğin example.com';

  @override
  String get formIdentitySecret => 'Kimlik gizi';

  @override
  String get formIssuer => 'Yayıncı';

  @override
  String get formDeviceIdHint => 'android: ardından UUID biçiminde görünür';

  @override
  String get formIconHint => 'İsimden seçilir, ya da bir harf seçin';

  @override
  String get formNeededForConfirmations => 'Onaylar için gerekli';

  @override
  String get formNote => 'Not';

  @override
  String get formPeriod => 'Süre';

  @override
  String get formRevocationCode => 'İptal kodu';

  @override
  String get formSecret => 'Giz';

  @override
  String get formSharedSecret => 'Paylaşılan giz';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Bu geçerli bir alan adı değil';

  @override
  String get formType => 'Tür';

  @override
  String get formWebsites => 'Siteler';

  @override
  String formAutoService(String service) {
    return 'Oto, $service';
  }

  @override
  String get formAutoLetter => 'Oto, harf';

  @override
  String get iconLetterShort => 'Harf';

  @override
  String get hexColor => 'Onaltılık renk';

  @override
  String get hexColorHint => 'Altı onaltılık hane kullanın, örneğin d7a15e';

  @override
  String get useThisColor => 'Bu rengi kullan';

  @override
  String get lightness => 'Açıklık';

  @override
  String accentSemantics(String label) {
    return 'Vurgu $label';
  }

  @override
  String get vaultFileUnreadable => 'Kasa dosyası okunamadı';

  @override
  String get passphraseRequiredBrowser => 'Tarayıcıda parola cümlesi gerekli';

  @override
  String get vaultCreateFailed => 'Kasa oluşturulamadı';

  @override
  String get fileOpenFailed => 'O dosya açılamadı';

  @override
  String get fileSaveFailed => 'Dosya kaydedilemedi';

  @override
  String get unlockFirst => 'Önce kasanın kilidini açın';

  @override
  String get setPinOrPasswordFirst => 'Önce PIN ya da parola belirleyin';

  @override
  String get deviceNoHardwareKey =>
      'Bu aygıt donanım anahtarıyla iletişim kuramıyor';

  @override
  String get touchCurrentHardwareKey => 'Geçerli donanım anahtarına dokunun';

  @override
  String get noHardwareEnrolled => 'Kayıtlı donanım anahtarı yok';

  @override
  String get typeEraseConfirm => 'Onaylamak için ERASE yazın';

  @override
  String get vaultMissing => 'Kasa eksik';

  @override
  String get currentPassphraseMismatch => 'Geçerli parola cümlesi eşleşmiyor';

  @override
  String get browserVaultNeedsPassphrase =>
      'Tarayıcı kasası parola cümlesi ister';

  @override
  String get noPassphraseSet => 'Parola cümlesi ayarlanmadı';

  @override
  String get removeHardwareFirst => 'Önce donanım anahtarını kaldırın';

  @override
  String get setVaultPinFirst => 'Önce kasa PIN\'i belirleyin';

  @override
  String get duressPinLength => 'Baskı PIN\'i 4 ile 12 hane arasında olmalı';

  @override
  String get duressPinDifferent => 'Kasa PIN\'inizden farklı bir PIN seçin';

  @override
  String get duressPinAlreadySet => 'O baskı PIN\'i zaten ayarlı';

  @override
  String get setPinBeforeDisguise =>
      'Uygulamayı kılığa sokmadan önce PIN belirleyin';

  @override
  String get calculatorNeedsNumericPin =>
      'Hesap makinesi kılığı sayısal PIN ister';

  @override
  String get passwordLengthError => 'Parola 8 ile 128 karakter arasında olmalı';

  @override
  String get saveFailedKeepsMemory =>
      'Değişiklikleriniz kaydedilemedi. Kasa yazılana dek bellekte kalırlar. Yeniden deneyin ya da bir yedek dışa aktarın.';

  @override
  String get steamConfirmationTitle => 'Steam onayı';

  @override
  String get browserApprovalAlert => 'Eşleşmiş bir tarayıcı onay istiyor';

  @override
  String steamConfirmationWaiting(String who) {
    return '$who için bir onay bekliyor.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Steam onayı bekliyor.',
      one: '# Steam onayı bekliyor.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'Kasa anahtarı eksik. Geri getirmek için bir yedek içe aktarın';

  @override
  String get vaultUnreadableRestore =>
      'Kasa dosyası okunamadı. Geri getirmek için bir yedek içe aktarın.';

  @override
  String get backupErrorFolderMissing => 'Yedek klasörü eksik';

  @override
  String get backupErrorPermission =>
      'Uygulama yedek klasörüne yazma iznini yitirdi';

  @override
  String get backupErrorVerify => 'Yedek yazıldıktan sonra doğrulanamadı';

  @override
  String get backupErrorWrite => 'Yedek yazılamadı';

  @override
  String get importTooMany => 'O dosyada çok fazla hesap var';

  @override
  String get importUnreadable => 'O dosya okunamadı';

  @override
  String get importFileTooLarge => 'O dosya çok büyük';

  @override
  String get importNeedsHardwareKey =>
      'O yedek, yazıldığı donanım anahtarını ister';

  @override
  String get importWrongPassword => 'O parola yedeği açmadı';

  @override
  String get importFileEmpty => 'O dosya boş';

  @override
  String get importImageTooLarge => 'O görsel çok büyük';

  @override
  String get importNoQr => 'O görselde QR kodu bulunamadı';

  @override
  String get importQrNotAccount => 'O QR kodu bir hesap bağlantısı değil';

  @override
  String get importBackupNoAccounts => 'Yedekte hesap yok';

  @override
  String get importFormatUnsupported => 'O dosya biçimi desteklenmiyor';

  @override
  String get importNoLinks => 'Hesap bağlantısı bulunamadı';

  @override
  String get importNoAccounts => 'Hesap bulunamadı';

  @override
  String get importMigrationNoData => 'Taşıma bağlantısında veri yoktu';

  @override
  String get importNotOtpauth => 'Bağlantı bir otpauth bağlantısı değil';

  @override
  String get importNoSecret => 'Bağlantıda giz yok';

  @override
  String get importMigrationNoAccounts => 'Taşıma bağlantısında hesap yoktu';

  @override
  String get importMigrationNoSecret => 'Taşıma kaydında giz yoktu';

  @override
  String get importAegisIncomplete => 'O Aegis dosyası eksik';

  @override
  String get importAegisNoSlot => 'O Aegis dosyasında parola yuvası yok';

  @override
  String get importAegisUnsupported =>
      'O Aegis dosyası desteklenmeyen parametreler kullanıyor';

  @override
  String get importAegisNoAccounts => 'O Aegis dosyasında hesap yok';

  @override
  String get importTwofasIncomplete => 'O 2FAS dosyası eksik';

  @override
  String get importTwofasNoAccounts => 'O 2FAS dosyasında hesap yok';

  @override
  String get importBitwardenLocked =>
      'Bu Bitwarden dışa aktarması kendi hesabına bağlı. Onun yerine parola korumalı bir dosya dışa aktarın';

  @override
  String get importBitwardenUnsupported =>
      'O Bitwarden dosyası desteklenmeyen parametreler kullanıyor';

  @override
  String get importBitwardenUnknownKdf =>
      'O Bitwarden dosyası bilinmeyen bir anahtar türetme kullanıyor';

  @override
  String get importBitwardenIncomplete => 'O Bitwarden dosyası eksik';

  @override
  String get importBitwardenNoCodes => 'O Bitwarden dosyasında kodlu hesap yok';

  @override
  String get importBitwardenEncType =>
      'O Bitwarden dosyası desteklenmeyen bir şifreleme türü kullanıyor';

  @override
  String get importTruncated => 'O dosya kesilmiş';

  @override
  String get importProtonNoAccounts => 'O Proton yedeğinde hesap yok';

  @override
  String get importProtonIncomplete => 'O Proton yedeği eksik';

  @override
  String get importProtonVersion => 'O Proton yedek sürümü desteklenmiyor';

  @override
  String get importLinkSkipped => 'Okunamayan bir bağlantı atlandı';

  @override
  String get importFmtSigilbox => 'Sigilbox yedekleri ve tohum dosyaları';

  @override
  String get importFmtAegis => 'Aegis, düz ve şifreli';

  @override
  String get importFmtAndotp => 'andOTP, düz ve şifreli';

  @override
  String get importFmtTwofas => '2FAS, düz ve şifreli';

  @override
  String get importFmtStratum => 'Stratum (Authenticator Pro), düz ve şifreli';

  @override
  String get importFmtProton => 'Proton Authenticator, düz ve şifreli';

  @override
  String get importFmtBitwarden => 'Bitwarden JSON, düz ve parola korumalı';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Google Authenticator taşıma bağlantıları';

  @override
  String get importFmtSteam => 'Steam maFiles';

  @override
  String get importFmtOtpauth =>
      'otpauth bağlantıları ve düz metin listeleri (ente Auth, WinAuth ve diğerleri)';

  @override
  String get importFmtQr =>
      'QR kodu görselleri (kurulum kodlarının ekran görüntüleri ve fotoğrafları)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Steam bu girişi onaylamanızı istediyse Steam uygulamasında onaylayın. Sigilbox, Steam yanıt verene dek burada bekler.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard artık Sigilbox\'ta. Önceki doğrulayıcı kod üretmeyi bırakacak. İptal kodunu başka bir yerde saklayın.';

  @override
  String get stfRevocationCode => 'İptal kodu';

  @override
  String get stfRevocationCodeCopied => 'İptal kodu kopyalandı';

  @override
  String get stcConfirmations => 'Onaylar';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam bu doğrulayıcıyı bitirmeden önce hâlâ SMS kodunu istiyor. İptal kodu kurulum ekranında.';

  @override
  String get stcFinishSetup => 'Kurulumu bitir';

  @override
  String get stcSetUpSteamGuard => 'Steam Guard kur';

  @override
  String get stcSignIn => 'Giriş yap';

  @override
  String get stcSignInAgain => 'Yeniden giriş yap';

  @override
  String get stcAllow => 'İzin ver';

  @override
  String get stcDeny => 'Reddet';

  @override
  String get stcThatAccountIsNoLonger => 'O hesap artık kasada değil';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'Tarayıcı Steam\'e ulaşamıyor. Onaylara izin vermek ya da reddetmek için Sigilbox\'u telefon ya da masaüstünde açın. Kodlar burada çalışmaya devam eder.';

  @override
  String get stcNothingIsWaiting => 'Bekleyen bir şey yok.';

  @override
  String get stcRefresh => 'Yenile';

  @override
  String get stqApproveASignIn => 'Giriş onayla';

  @override
  String get stqScanQr => 'QR tara';

  @override
  String get stqLookUpSignIn => 'Giriş ara';

  @override
  String get stqApproveAnother => 'Bir başkasını onayla';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'Tarayıcı Steam\'e ulaşamıyor. QR ile girişi onaylamak için Sigilbox\'u telefon ya da masaüstünde açın. Kodlar burada çalışmaya devam eder.';

  @override
  String get stqThisNetworkHasSignedIn => 'Bu ağ daha önce giriş yaptı.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Steam\'in $account için beklediğine izin verin ya da reddedin.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Steam\'in diğer aygıtta gösterdiği QR kodunu tarayın. Bu, $account hesabının orada giriş yapmasını sağlar. İzin vermeden önce yeri kontrol edin.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Sigilbox\'un $account için QR ile girişi onaylayabilmesi adına bir kez giriş yapın. Parola Steam\'e gönderilir ve saklanmaz.';
  }

  @override
  String get synScanTheQrCode => 'QR kodunu tarayın';

  @override
  String get synPair => 'Eşleştir';

  @override
  String get synSyncNow => 'Şimdi eşitle';

  @override
  String get synNameForExampleHome => 'Ad, örneğin Ev';

  @override
  String get synPairedTheFirstSyncIs => 'Eşleşti. İlk eşitleme sürüyor.';

  @override
  String get synApply => 'Uygula';

  @override
  String get synNoPairedDevicesYet => 'Henüz eşleşmiş aygıt yok';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Eşitlemeyi kapatır ve tüm eşleşmeleri kaldırır';

  @override
  String get synNumbersMatch => 'Numaralar eşleşiyor';

  @override
  String get synShownToDevicesYouPair => 'Eşleştirdiğiniz aygıtlara gösterilir';

  @override
  String get synItWillNeedToPair =>
      'Eşitleyebilmesi için yeniden eşleştirilmesi gerekir.';

  @override
  String get synForgetDevice => 'Aygıt unutulsun mu?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'Eşitleme, Steam giriş jetonları dahil tüm kasanızı eşleştirdiğiniz aygıtlara kopyalar. Yerel ağınızda uçtan uca şifrelidir. Sunucu yok, bulut yok. Yalnızca uygulama açık ve kasanın kilidi açıkken çalışır.';

  @override
  String get synAutoSync => 'Otomatik eşitleme';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Steam giriş jetonları dahil tüm kasanız eşleştirdiğiniz aygıtlara gider. Yerel ağınızda uçtan uca şifreli. Sunucu yok, bulut yok.';

  @override
  String get synSyncIsNotAvailableIn =>
      'Eşitleme tarayıcıda kullanılamaz. Android, Linux ya da masaüstü uygulamasını kullanın.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Bu numara iki aygıtta da eşleşiyor mu?';

  @override
  String get synSync => 'Eşitleme';

  @override
  String get synWhileAPairedDeviceIs => 'Eşleşmiş bir aygıt ulaşılabilirken';

  @override
  String get synRemove => 'Kaldır';

  @override
  String get synShowCodeOnThisDevice => 'Bu aygıtta kod göster';

  @override
  String get synTurnOnSync => 'Eşitleme açılsın mı?';

  @override
  String get synIgnore => 'Yoksay';

  @override
  String get synConnectByAddress => 'Adresle bağlan';

  @override
  String get synTurnOffSync => 'Eşitlemeyi kapat';

  @override
  String get synShowACodeOrEnter => 'Bir kod gösterin ya da girin';

  @override
  String get synTrustThisNetwork => 'Bu ağa güven';

  @override
  String get synForgetAllDevices => 'Tüm aygıtları unut';

  @override
  String get synApplyDeletions => 'Silmeler uygulansın mı?';

  @override
  String get synNameOrLeaveEmptyTo => 'Ad, ya da atlamak için boş bırakın';

  @override
  String get synEnterACode => 'Bir kod girin';

  @override
  String get synForget => 'Unut';

  @override
  String get synTurnOn => 'Aç';

  @override
  String get synPairADevice => 'Aygıt eşleştir';

  @override
  String get synPairedDevicesAreKept => 'Eşleşmiş aygıtlar saklanır';

  @override
  String get brsForget => 'Unut';

  @override
  String get brsDoesThisNumberMatchIn => 'Bu numara uzantıda eşleşiyor mu?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Eşleşti. Tarayıcı artık kod isteyebilir.';

  @override
  String get brsSixWordsOrAQr =>
      'Altı kelime ya da bir QR kodu, bir kez geçerli';

  @override
  String get brsRelayAddress => 'Relay adresi';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Bu aygıttaki tarayıcılar uygulamaya 127.0.0.1 üzerinden ulaşır';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Yalnızca geçerli kod, şifreli kanalın içinde gönderilir. Giz kasadan asla çıkmaz.';

  @override
  String get brsPort => 'Bağlantı noktası';

  @override
  String get brsThisHostNameIsShown =>
      'Bu alan adı, başka harfleri taklit edebilen karakterler içerdiği için punycode olarak gösteriliyor. Dikkatle kontrol edin.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'Tarayıcı köprüsü, web sürümünün çalıştıramadığı bir yerel sunucu ister. Masaüstü ya da mobil uygulamayı kullanın.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Henüz bir şey yok. Uygulama çalışırken istekler burada görünür.';

  @override
  String get brsBrowserBridge => 'Tarayıcı köprüsü';

  @override
  String get brsLocal => 'Yerel';

  @override
  String get brsNoBrowsersPairedYet => 'Henüz eşleşmiş tarayıcı yok';

  @override
  String get brsDecline => 'Reddet';

  @override
  String get brsRelay => 'Relay';

  @override
  String get brsPairingDidNotFinishTry =>
      'Eşleştirme bitmedi. Yeniden deneyin.';

  @override
  String get brsBrowserExtension => 'Tarayıcı uzantısı';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Güvenilir eşitleme ağlarınızdaki tarayıcılar uygulamaya ulaşabilir. Asla mobil veri ya da VPN üzerinden değil';

  @override
  String get brsPairABrowser => 'Tarayıcı eşleştir';

  @override
  String get brsTrustedNetworks => 'Güvenilir ağlar';

  @override
  String get synTurnOnSyncAction => 'Eşitlemeyi aç';

  @override
  String get steamAccountInvalid => 'Hesap adı geçerli değil';

  @override
  String get steamPasswordInvalid => 'Parola geçerli değil';

  @override
  String get steamGuardCodeInvalid => 'Steam Guard kodu geçerli değil';

  @override
  String get steamDeviceIdInvalid => 'Aygıt kimliği geçerli değil';

  @override
  String get steamSmsCodeInvalid => 'SMS kodu geçerli değil';

  @override
  String get steamSmsRejected => 'O SMS kodu kabul edilmedi';

  @override
  String get steamActivateFailed => 'Steam doğrulayıcıyı etkinleştirmedi';

  @override
  String get steamTimeMissing => 'Steam saati döndürmedi';

  @override
  String get steamQrNotSignin => 'O QR kodu bir Steam girişi değil.';

  @override
  String get steamSigninRejected => 'Steam o girişi kabul etmedi.';

  @override
  String get steamConfirmationInvalid => 'Onay geçerli değil';

  @override
  String get steamSigninNotStarted => 'Giriş başlamadı';

  @override
  String get steamSharedSecretMissing => 'Paylaşılan giz eksik';

  @override
  String get steamIdInvalid => 'Steam ID geçerli değil';

  @override
  String get steamIdentitySecretMissing => 'Kimlik gizi eksik';

  @override
  String get steamTimeInvalid => 'Saat geçerli değil';

  @override
  String get steamSessionMissing => 'Steam oturumu eksik';

  @override
  String get steamKeyRejected => 'Steam giriş anahtarını reddetti';

  @override
  String get steamPasswordTooLong => 'Parola çok uzun';

  @override
  String get steamEncryptionFailed => 'Parola şifrelemesi başarısız oldu';

  @override
  String get steamRefreshFailed => 'Steam oturumu yenilemedi';

  @override
  String get steamQrRejected => 'Steam o giriş QR\'ını reddetti.';

  @override
  String get steamResponseRejected => 'Steam\'in yanıtı reddedildi';

  @override
  String get steamAuthResponseRejected =>
      'Steam doğrulayıcısının yanıtı reddedildi';

  @override
  String get steamSigninAgain => 'Onayları yüklemek için yeniden giriş yapın.';

  @override
  String get steamSigninUnfinished => 'Steam girişi bitirmedi';

  @override
  String get steamUnreachable => 'Steam\'e ulaşılamadı';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam isteği reddetti ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'Bu hesapta zaten bir Steam doğrulayıcısı var. Onu kaldırın ya da SMS kodunu bitirip yeniden deneyin.';

  @override
  String get steamAskedAgain =>
      'Steam başka bir doğrulayıcı kodu istedi. SMS kodunu yeniden deneyin.';

  @override
  String get steamDidNotAdd =>
      'Steam doğrulayıcıyı eklemedi. Eski olanı kaldırın ya da SMS kodunu bitirip yeniden deneyin.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam girişi bitirmedi. Steam uygulamasında onaylayın ya da yeniden deneyin.';

  @override
  String get steamNoConfirmations =>
      'Steam onay döndürmedi. Yeniden giriş yapın.';

  @override
  String get steamRateLimitSetup =>
      'Steam doğrulayıcı kurulumunu sınırlıyor. Bekleyin ve yeniden deneyin.';

  @override
  String get steamRateLimitApproval =>
      'Steam giriş onaylarını sınırlıyor. Bekleyin ve yeniden deneyin.';

  @override
  String get steamQrExpired =>
      'O giriş QR\'ının süresi doldu. Diğer aygıtta yenileyin ve yeniden tarayın.';

  @override
  String get steamSessionExpiredSms =>
      'Steam oturumunun süresi doldu. Yeniden giriş yapın, ardından SMS kodunu bitirin.';

  @override
  String get steamSessionExpiredQr =>
      'Steam oturumunun süresi doldu. Yeniden giriş yapın, ardından QR kodunu tarayın.';

  @override
  String get steamRequestUnfinished => 'Steam o isteği bitiremedi';

  @override
  String get steamAuthRejected => 'Steam doğrulayıcı isteğini reddetti';

  @override
  String get steamCodeMismatch =>
      'Doğrulayıcı kodu eşleşmedi. Yeniden deneyin.';

  @override
  String get steamAllowFailed => 'Steam onaya izin vermedi';

  @override
  String get steamDenyFailed => 'Steam onayı reddedemedi';

  @override
  String get steamSigninRejectedGeneric => 'Steam girişi reddetti';

  @override
  String get steamAddressRejected => 'Steam adresi reddedildi';

  @override
  String get steamRedirectRejected => 'Steam isteğin dışına yönlendirdi';

  @override
  String get steamNativeOnly =>
      'Steam kaydı, onaylar ve QR ile giriş telefon ve masaüstü uygulamalarında çalışır';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Steam\'in yanıtı çok büyüktü';

  @override
  String get steamUnreachableGeneric => 'Steam\'e ulaşılamadı';

  @override
  String get steamAccountGone => 'O Steam hesabı artık kasada değil';

  @override
  String get syncErrNotEnabled => 'Eşitleme kapalı';

  @override
  String get syncErrLocked => 'Eşitlemek için kasanın kilidini açın';

  @override
  String get syncErrNoNetwork => 'Ağ yok';

  @override
  String get syncErrNetworkNotAllowed => 'Bu ağa eşitleme için güvenilmiyor';

  @override
  String get syncErrPeerNotFound => 'Diğer aygıt bulunamadı';

  @override
  String get syncErrPeerUnreachable => 'Diğer aygıta ulaşılamadı';

  @override
  String get syncErrAuthFailed => 'Diğer aygıt doğrulanamadı';

  @override
  String get syncErrVersionMismatch =>
      'Diğer aygıt uyumsuz bir sürüm çalıştırıyor';

  @override
  String get syncErrTimeout => 'Eşitleme zaman aşımına uğradı';

  @override
  String get syncErrTooLarge => 'Eşitleme verisi çok büyüktü';

  @override
  String get syncErrMergeNeedsConfirm =>
      'Eşitleme çok sayıda hesabı silmek istiyor';

  @override
  String get syncErrPairingExpired => 'Eşleştirme kodunun süresi doldu';

  @override
  String get syncErrPairingFailed => 'Eşleştirme kodu eşleşmiyor';

  @override
  String get syncErrCancelled => 'Eşitleme iptal edildi';

  @override
  String get syncErrInternal => 'Eşitleme başarısız oldu';

  @override
  String get syncHintNetworkNotAllowed =>
      'Aşağıda bu ağa güvenin ya da güvenilir bir ağa bağlanın';

  @override
  String get syncHintNoNetwork => 'Bir wifi ya da ethernet ağına bağlanın';

  @override
  String get syncPaused => 'Duraklatıldı';

  @override
  String get syncFailed => 'Eşitleme başarısız oldu';

  @override
  String syncLastSync(String time) {
    return 'Son eşitleme: $time';
  }

  @override
  String get syncNoSyncYet => 'Henüz eşitlenmedi';

  @override
  String get comfortAsk => 'Her seferinde sor';

  @override
  String get comfortActive => 'Yalnızca Sigilbox açık ve etkinken';

  @override
  String get comfortUnlocked => 'Kasanın kilidi açıkken';

  @override
  String get comfortAskSub => 'Her kod isteği burada bir onay uyarısı gösterir';

  @override
  String get comfortActiveSub =>
      'Uygulama öndeyken bağlı sitelere otomatik yanıt verilir';

  @override
  String get comfortUnlockedSub =>
      'Bağlı sitelere arka planda bile yanıt verilir. Bunu yalnızca tamamen güvendiğiniz bir tarayıcı için kullanın';

  @override
  String get brAuditCodeServed => 'kod verildi';

  @override
  String get brAuditLinkDenied => 'bağlantı reddedildi';

  @override
  String get brAuditLinked => 'bağlandı';

  @override
  String get brAuditDeniedLocked => 'reddedildi, kasa kilitli';

  @override
  String get brAuditDeniedDeclined => 'reddedildi, geri çevrildi';

  @override
  String get brAuditDeniedInactive => 'reddedildi, etkin değil';

  @override
  String get brAuditDeniedUnlinked => 'reddedildi, site bağlı değil';

  @override
  String get brAuditDeniedRate => 'reddedildi, hız sınırı';

  @override
  String get brAuditDeniedUnsupported => 'reddedildi, desteklenmiyor';

  @override
  String wordNumber(int n) {
    return '$n. kelime';
  }

  @override
  String pairingWith(String name) {
    return '$name ile';
  }

  @override
  String promptAccount(String label) {
    return 'Hesap: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser bu hesabı şuraya bağlamak istiyor:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser şurada kullanılacak geçerli kodu istiyor:';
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
    return '$port bağlantı noktası bu aygıtta kullanılamıyor';
  }

  @override
  String get brLanBindFailed => 'LAN dinleyicisi bu ağa bağlanamadı';

  @override
  String get disguiseSearchEvents => 'Etkinlik ara';

  @override
  String get stfAccountNameLabel => 'Hesap adı';

  @override
  String get synDeviceName => 'Aygıt adı';

  @override
  String get synTrustNetworkAutoSync =>
      'Otomatik eşitleme için bu ağa güvenilsin mi?';

  @override
  String get brTurnOnBridge => 'Tarayıcı köprüsü açılsın mı?';

  @override
  String get brRelayAddress => 'Relay adresi';

  @override
  String get brPairedBrowsers => 'Eşleşmiş tarayıcılar';

  @override
  String get brRecentRequests => 'Son istekler';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Son eşitleme: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# eklendi',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# güncellendi',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# kaldırıldı',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Değişiklik yok';

  @override
  String get synJustNow => 'Az önce';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# dk önce',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# sa önce',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# gün önce',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diğer cihaz # hesabı sildi. Aynı silmeleri burada uygula ya da yok say.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Eşlenmiş cihazlar';

  @override
  String get synAllowedNetworks => 'İzin verilen ağlar';

  @override
  String get synNetworkAlreadyTrusted => 'Bu ağ zaten güvenilir';

  @override
  String get synAutoSyncOnlyTrusted =>
      'Otomatik eşitleme yalnızca güvenilir ağlarda çalışır';

  @override
  String get synOnlyWifiEthernet =>
      'Yalnızca wifi veya ethernette kullanılabilir, hücresel veya VPN\'de asla';

  @override
  String get synNetworkFallback => 'Ağ';

  @override
  String get synCurrentNetwork => 'Geçerli ağ';

  @override
  String get synTrusted => 'Güvenilir';

  @override
  String get synTurnOffHeader => 'Kapat';

  @override
  String get synReady => 'Hazır';

  @override
  String get synLookingForOther => 'Diğer cihaz aranıyor';

  @override
  String get synSyncingState => 'Eşitleniyor';

  @override
  String get synOnTrustedNetwork => 'Güvenilir bir ağda';

  @override
  String get synPairingWorksNoTrust =>
      'Eşleme bu ağda çalışır. Otomatik eşitleme güven ister.';

  @override
  String get synBothDevicesOpen =>
      'İki cihaz da açık, kilitsiz ve aynı ağda olmalı';

  @override
  String get synRemoveTrustedNetworkQ => 'Güvenilir ağ kaldırılsın mı?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'Otomatik eşitleme bu ağda artık çalışmayacak.';

  @override
  String get synForgetAllDevicesQ => 'Tüm cihazlar unutulsun mu?';

  @override
  String get synTurnOffSyncQ => 'Eşitleme kapatılsın mı?';

  @override
  String get synEveryPairingRemoved =>
      'Tüm eşlemeler kaldırılır. Cihazların yeniden eşlenmesi gerekir.';

  @override
  String get synSyncStopsPairingsKept =>
      'Eşitleme durur. Eşlemeler bir sonraki sefere saklanır.';

  @override
  String get synForgetAll => 'Tümünü unut';

  @override
  String get synTurnOffAction => 'Kapat';

  @override
  String get synWordsDoNotMatch =>
      'Bu kelimeler hiçbir eşleme koduyla uyuşmuyor';

  @override
  String get synEnterAllSixWords =>
      'Altı kelimenin tümünü boşluklarla ayırarak gir';

  @override
  String get synShowPairingCode => 'Eşleme kodunu göster';

  @override
  String get synEnterPairingCode => 'Eşleme kodunu gir';

  @override
  String get synOrTypeSixWords =>
      'Ya da altı kelimeyi boşluklarla ayırarak yaz';

  @override
  String get synHostPortExample => 'host:port, örneğin 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return '$seconds sn içinde sona erer. Kod bir kez çalışır.';
  }

  @override
  String get brTurnOnBody =>
      'Eşlenmiş bir tarayıcı uzantısı, bir siteye bağladığın hesapların kodlarını bu uygulamadan isteyebilir. Yalnızca bağlı bir sitenin kodu uygulamadan çıkar, eşlediğin bir tarayıcıya, şifreli bir kanal içinde gider. Başka hiçbir şey paylaşılmaz.';

  @override
  String brWhenMayGetCodes(String name) {
    return '$name ne zaman kod alabilir?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return '$name unutulsun mu?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'Tarayıcının eşlemesi hemen kaldırılır ve kod istemek için yeniden eşlenmesi gerekir.';

  @override
  String get brBridgeIntroBody =>
      'Sigilbox tarayıcı uzantısı, bir siteye bağladığın bir hesabın geçerli kodunu bu uygulamadan isteyebilir. Yalnızca bağlı bir sitenin kodu uygulamadan çıkar, yalnızca eşlediğin bir tarayıcıya, şifreli bir kanal içinde gider. Sırlar, hesaplar ve siteler asla gönderilmez.';

  @override
  String get brRelaySetAddressFirst =>
      'Kendi barındırdığın bir relay sunucusu üzerinden. Önce adresi ayarla';

  @override
  String brThroughRelayUrl(String url) {
    return '$url üzerinden';
  }

  @override
  String get brNotSet => 'Ayarlanmadı';

  @override
  String brEnterInExtension(int seconds) {
    return 'Bunları uzantıya gir. $seconds sn içinde sona erer. Kod bir kez çalışır.';
  }

  @override
  String get brLinkWebsiteQ => 'Site bağlansın mı?';

  @override
  String get brSendCodeQ => 'Kod gönderilsin mi?';

  @override
  String get brLinkAction => 'Bağla';

  @override
  String get brSendOnce => 'Bir kez gönder';

  @override
  String get brPortHint => '1024 - 65535, varsayılan 47892';

  @override
  String get setNewPin => 'Yeni PIN';

  @override
  String get setRemovePassphraseBody =>
      'Kasa bu cihazda artık parola gerektirmeyecek. Uygulama deposunu açabilen herkes kasayı açabilir.';

  @override
  String get setRemoveHardwareBody =>
      'Donanım anahtarı bu kasayı artık korumayacak. Yalnızca parola gerekecek.';

  @override
  String get setRemoveDuressBody =>
      'Zorlama PIN\'i çalışmayı bırakacak. Bu kasayı silmez.';

  @override
  String get setupPinWeakBody =>
      'Kasa dosyasını kopyalayan biri bir PIN\'i hızla tahmin edebilir. Bir parola ya da donanım anahtarı çok daha güçlüdür.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hesap içe aktarmaya hazır',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Steam\'de oturum aç';

  @override
  String get stfSteamGuardCodeLabel => 'Steam Guard kodu';

  @override
  String get stfWaitingForSteam => 'Steam bekleniyor';

  @override
  String get stfConfirmBySms => 'SMS ile onayla';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard açık';

  @override
  String get stfWebCannotCall =>
      'Tarayıcı Steam\'e ulaşamaz. Steam Guard\'ı kurmak ve onaylara izin vermek için telefon ya da masaüstü uygulamasını kullan. Kasada olan kodlar burada çalışmaya devam eder.';

  @override
  String get stfMoveSteamGuardBody =>
      'Bu, Steam Guard\'ı bu cihaza taşır. Steam bir e-posta kodu, geçerli kimlik doğrulayıcıdan bir kod ya da Steam uygulamasında bir onay isteyebilir. Parola Steam\'e gönderilir ve saklanmaz.';

  @override
  String get stfSignInLoadBody =>
      'Bu hesabın onaylarını yüklemek için oturum aç. Parola Steam\'e gönderilir ve saklanmaz.';

  @override
  String get stfHidePassword => 'Parolayı gizle';

  @override
  String get stfShowPassword => 'Parolayı göster';

  @override
  String get stfEnterEmailCode => 'Steam\'in e-postayla gönderdiği kodu gir.';

  @override
  String get stfEnterAuthCode =>
      'Şu an etkin olan kimlik doğrulayıcının kodunu gir.';

  @override
  String get stfWriteRevocation =>
      'SMS kodunu girmeden önce iptal kodunu not et. Bu cihazı kaybedersen Steam onu kullanır. Kimlik doğrulayıcı zaten kasada kayıtlı.';

  @override
  String get stfSmsCode => 'SMS kodu';

  @override
  String get stfSteamNoCode => 'Steam bir kod döndürmedi';

  @override
  String get stfSetupGone => 'Steam kurulumu artık kasada değil';

  @override
  String get stcCannotConfirmYet =>
      'Bu hesap kod üretebilir ama henüz takas onaylayamaz. Steam Guard\'ı kur ya da identity secret ve device id içeren bir maFile içe aktar.';

  @override
  String get stcConfirmationsForGuard =>
      'Onaylar Steam Guard hesapları içindir.';

  @override
  String get stcSignInOnceConfirmations =>
      'Sigilbox\'ın Steam\'e neyin beklediğini sorabilmesi için bir kez oturum aç. Oturum kasada kalır.';

  @override
  String get stqSignInOnceApprove =>
      'Sigilbox\'ın bu oturum açmayı onaylayabilmesi için bir kez oturum aç.';

  @override
  String get stqSharedSecretMissing => 'Shared secret eksik';

  @override
  String get stqSignInLink => 'Oturum açma bağlantısı';

  @override
  String get stqCanFinish => 'Steam o cihazda oturum açmayı tamamlayabilir.';

  @override
  String get stqDenied => 'Bu oturum açma reddedildi.';

  @override
  String get stqLocationMismatch => 'Oturum açma konumu bu cihazla uyuşmuyor.';

  @override
  String get stqManyAttempts =>
      'Steam bu istekte çok sayıda oturum açma denemesi gördü.';

  @override
  String get stqNetworkNew => 'Bu ağ daha önce oturum açmadı.';

  @override
  String get stqSteamSignIn => 'Steam oturum açma';

  @override
  String get stqSteamClient => 'Steam istemcisi';

  @override
  String get stqMobileApp => 'Mobil uygulama';

  @override
  String get stqUnknownDevice => 'Bilinmeyen cihaz';

  @override
  String get bioUnlockSigilbox => 'Sigilbox kilidini aç';
}
