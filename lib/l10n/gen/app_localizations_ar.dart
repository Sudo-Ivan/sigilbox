// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get password => 'كلمة المرور';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get close => 'إغلاق';

  @override
  String get done => 'تم';

  @override
  String get unlock => 'فتح';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'أدخل عبارة المرور';

  @override
  String get useBiometrics => 'استخدام البصمة';

  @override
  String get useBiometricsUnlock => 'استخدم البصمة للفتح';

  @override
  String get biometricsLockedOut =>
      'البصمة مقفلة. استخدم عبارة المرور أو أعد المحاولة لاحقًا';

  @override
  String get biometricsFailed => 'لم تفتح البصمة الخزنة';

  @override
  String get hardwareKeyRequired => 'مفتاح الجهاز مطلوب';

  @override
  String get hardwareKeyNotRead => 'تعذر قراءة مفتاح الجهاز';

  @override
  String get hardwareKeyTouch => 'المس مفتاح الجهاز';

  @override
  String get enterPasswordThenKey => 'أدخل كلمة المرور ثم المس مفتاح الجهاز';

  @override
  String get enterPinThenKey => 'أدخل PIN ثم المس مفتاح الجهاز';

  @override
  String get deviceCannotReadKey => 'هذا الجهاز لا يستطيع قراءة مفتاح الجهاز';

  @override
  String get hardwareKeyTransportHint =>
      'USB على Linux وAndroid. NFC على Android وiOS.';

  @override
  String get passphraseMismatch => 'عبارة المرور غير متطابقة';

  @override
  String get pinPadHint => 'أدخل PIN';

  @override
  String get setupWelcomeTitle => 'الخزنة مختومة';

  @override
  String get setupChooseLock => 'اختر قفلًا';

  @override
  String get setupSetLock => 'تعيين قفل';

  @override
  String get setupChoosePin => 'اختر PIN';

  @override
  String get setupEnterPinAgain => 'أدخل PIN مرة أخرى';

  @override
  String get setupConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get setupCreateVault => 'إنشاء الخزنة';

  @override
  String get setupPinsMismatch => 'رمزا PIN غير متطابقين';

  @override
  String get setupPasswordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get setupPinLength => 'يجب أن يكون PIN من 6 إلى 12 رقمًا';

  @override
  String get setupAddAccount => 'أضف حسابًا بالطريقة التي تريدها';

  @override
  String get setupCodesStayHere => 'الرموز تبقى هنا';

  @override
  String get setupImportBackup => 'استيراد نسخة احتياطية أو تصدير';

  @override
  String get setupSkipForNow => 'تخطي الآن';

  @override
  String get setupStartAgain => 'البدء من جديد';

  @override
  String get importAccountsTitle => 'استيراد الحسابات';

  @override
  String get importAccountsBody =>
      'أضفها إلى الخزنة أو استبدل كل الحسابات المحفوظة.';

  @override
  String get importFinished => 'اكتمل الاستيراد.';

  @override
  String get importFileUnreadable => 'تعذر قراءة ذلك الملف';

  @override
  String get backupPassword => 'كلمة مرور النسخة الاحتياطية';

  @override
  String get chooseFile => 'اختيار ملف';

  @override
  String get continueButton => 'متابعة';

  @override
  String get replace => 'استبدال';

  @override
  String get supportedFormats => 'الصيغ المدعومة';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استُورد # حساب.',
      many: 'استُورد # حسابًا.',
      few: 'استُوردت # حسابات.',
      two: 'استُورد حسابان.',
      one: 'استُورد حساب واحد.',
      zero: 'لم تُستورد حسابات.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تُخطي # سجل.',
      many: 'تُخطي # سجلًا.',
      few: 'تُخطيت # سجلات.',
      two: 'تُخطي سجلان.',
      one: 'تُخطي سجل واحد.',
      zero: 'لم تُتخطَّ سجلات.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'مسح QR';

  @override
  String get cameraUnavailable =>
      'الكاميرا غير متاحة. الصق الرابط بدلًا من ذلك.';

  @override
  String get shareQrTitle => 'مشاركة كـ QR';

  @override
  String get shareQrWarning =>
      'أي شخص يمسح هذا يمكنه توليد رموزك. أظهره فقط لجهاز تملكه.';

  @override
  String get accountGone => 'ذلك الحساب لم يعد موجودًا';

  @override
  String get vaultOpenError => 'تعذر فتح الخزنة';

  @override
  String get startFreshTitle => 'البدء من الصفر؟';

  @override
  String get startFresh => 'البدء من الصفر';

  @override
  String get startFreshDelete => 'حذف والبدء من الصفر';

  @override
  String get startFreshFromBackup => 'البدء من نسخة احتياطية';

  @override
  String get addAccountTitle => 'إضافة حساب';

  @override
  String get addScanQr => 'مسح QR';

  @override
  String get addScanQrHint => 'وجه الكاميرا نحو رمز إعداد';

  @override
  String get addManual => 'إدخال يدوي';

  @override
  String get addManualHint => 'اكتب السر والتفاصيل بنفسك';

  @override
  String get addImportFile => 'استيراد ملف';

  @override
  String get addImportFileHint => 'أحضر حسابات من تطبيق آخر';

  @override
  String get addImportImage => 'استيراد صورة QR';

  @override
  String get addImportImageHint => 'اقرأ رموز الإعداد من لقطة شاشة أو صورة';

  @override
  String get addPasteLink => 'لصق رابط';

  @override
  String get addPasteLinkHint => 'استخدم رابط otpauth من الحافظة';

  @override
  String get addSteam => 'إعداد Steam Guard';

  @override
  String get addSteamHint => 'انقل مُصادق Steam إلى هنا';

  @override
  String get vaultBrokenBody =>
      'يُحذف ملف الخزنة التالف إلى الأبد. ما كان فيه فقط لا يمكن استرداده.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'يُغلق خلال # ثانية',
      many: 'يُغلق خلال # ثانية',
      few: 'يُغلق خلال # ثوانٍ',
      two: 'يُغلق خلال ثانيتين',
      one: 'يُغلق خلال ثانية واحدة',
      zero: 'يُغلق خلال # ثانية',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'رابط otpauth';

  @override
  String get biometricInvalidated =>
      'تغيرت البصمة على هذا الجهاز. افتح بعبارة المرور ثم أعد تفعيل الفتح بالبصمة';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'أعد المحاولة خلال # ثانية',
      many: 'أعد المحاولة خلال # ثانية',
      few: 'أعد المحاولة خلال # ثوانٍ',
      two: 'أعد المحاولة خلال ثانيتين',
      one: 'أعد المحاولة خلال ثانية واحدة',
      zero: 'أعد المحاولة خلال # ثانية',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'صل المفتاح بجهاز Linux أو Android، أو قربه من هاتف Android أو iOS.';

  @override
  String get importPickFileBody =>
      'اختر ملفًا مُصدرًا من تطبيق آخر. الملفات المشفرة تطلب كلمة مرور نسختها. نُسخ خزنة Sigilbox ونسخها الاحتياطية تُفتح بعبارة المرور التي كانت سارية عند كتابتها.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'أدخل كلمة مرور النسخة الاحتياطية لـ $app';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# حساب',
      many: '# حسابًا',
      few: '# حسابات',
      two: 'حسابان',
      one: 'حساب واحد',
      zero: 'لا حسابات',
    );
    return '$_temp0';
  }

  @override
  String get add => 'إضافة';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اكتمل الاستيراد. تُخطي # سجل.',
      many: 'اكتمل الاستيراد. تُخطي # سجلًا.',
      few: 'اكتمل الاستيراد. تُخطيت # سجلات.',
      two: 'اكتمل الاستيراد. تُخطي سجلان.',
      one: 'اكتمل الاستيراد. تُخطي سجل واحد.',
      zero: 'اكتمل الاستيراد. لم تُتخطَّ سجلات.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'اللغة';

  @override
  String get systemDefault => 'لغة النظام';

  @override
  String get setupPinExplain =>
      'رمز PIN من 6 إلى 12 رقمًا. كلمة المرور 8 أحرف على الأقل. يمكنك تخطي هذا على هاتف أو حاسوب. خزنة المتصفح تحتاج دائمًا عبارة مرور.';

  @override
  String get setupRestoreExplain =>
      'استورد نسخة احتياطية أو ملف seed ثم اختر قفلًا جديدًا. لم يعد على هذا الجهاز خزنة مقروءة.';

  @override
  String get setupAddExplain =>
      'امسح رمز QR أو الصق رابط otpauth أو اكتب سرًا أو استورد نسخة احتياطية أو سجل Steam Guard في تطبيق الهاتف أو الحاسوب.';

  @override
  String get setupVaultExplain =>
      'الأسرار في خزنة AES-256-GCM. رمز PIN أو كلمة المرور يلف المفتاح بـ Argon2id، ويمكن اشتراط YubiKey أيضًا. يحظر Android لقطات الشاشة ويمكن أن تمحو الرموز المنسوخة نفسها.';

  @override
  String get setupWelcomeBody =>
      'يولد Sigilbox رموز TOTP وHOTP وSteam Guard على هذا الجهاز. الرموز تبقى هنا. تسجيل Steam والتأكيدات وتسجيل الدخول بـ QR تتصل بـ Steam فقط عندما تبدأها أنت.';

  @override
  String get vaultEmptyTitle => 'لا حسابات بعد';

  @override
  String get vaultEmptyBody => 'أضف حساب TOTP أو HOTP أو Steam Guard.';

  @override
  String get vaultNoMatch => 'لا نتائج';

  @override
  String get vaultNoMatchHint => 'جرب بحثًا أو مجموعة أخرى.';

  @override
  String get vaultAllAccounts => 'كل الحسابات';

  @override
  String get vaultFavorites => 'المفضلة';

  @override
  String get vaultGroups => 'المجموعات';

  @override
  String get search => 'بحث';

  @override
  String get searchShortcut => 'بحث (Ctrl+F)';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get settings => 'الإعدادات';

  @override
  String get sync => 'مزامنة';

  @override
  String get import => 'استيراد';

  @override
  String get lock => 'قفل';

  @override
  String get lockShortcut => 'قفل (Ctrl+L)';

  @override
  String get addAccountShortcut => 'إضافة حساب (Ctrl+N)';

  @override
  String get lockNeedsPin => 'يتوفر القفل بعد تعيين PIN';

  @override
  String get moreActions => 'إجراءات أخرى';

  @override
  String get edit => 'تحرير';

  @override
  String get shareAccount => 'مشاركة هذا الحساب';

  @override
  String get showQrCode => 'إظهار رمز QR';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountBody => 'هذا يزيل السر من الخزنة.';

  @override
  String get shareQrBody =>
      'رمز QR يحمل سر الحساب. أي شخص يمسحه يمكنه توليد رموزك.';

  @override
  String get pinToTop => 'تثبيت في الأعلى';

  @override
  String get unpin => 'إلغاء التثبيت';

  @override
  String get nextCode => 'الرمز التالي';

  @override
  String get confirmations => 'التأكيدات';

  @override
  String get approveSignIn => 'الموافقة على دخول';

  @override
  String get finishSteamSetup => 'إنهاء إعداد Steam';

  @override
  String get signInWithQr => 'الدخول بـ QR';

  @override
  String get linkedWebsites => 'المواقع المرتبطة';

  @override
  String get confirmPassphrase => 'تأكيد عبارة المرور';

  @override
  String get passphrase => 'عبارة المرور';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String backupFailing(String error) {
    return 'النسخ الاحتياطية التلقائية تفشل. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'يمكن لمتصفح مرتبط أن يطلب رمز هذا الحساب على:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'تنتهي صلاحية الرمز خلال # ثانية',
      many: 'تنتهي صلاحية الرمز خلال # ثانية',
      few: 'تنتهي صلاحية الرمز خلال # ثوانٍ',
      two: 'تنتهي صلاحية الرمز خلال ثانيتين',
      one: 'تنتهي صلاحية الرمز خلال ثانية واحدة',
      zero: 'تنتهي صلاحية الرمز خلال # ثانية',
    );
    return '$_temp0';
  }

  @override
  String get on => 'مفعّل';

  @override
  String get off => 'معطّل';

  @override
  String get chooseIcon => 'اختيار أيقونة';

  @override
  String get searchIcons => 'بحث في الأيقونات';

  @override
  String get iconAuto => 'تلقائي';

  @override
  String get iconLetter => 'حرف';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ثانية',
      many: '# ثانية',
      few: '# ثوانٍ',
      two: 'ثانيتان',
      one: 'ثانية واحدة',
      zero: '# ثانية',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# دقيقة',
      many: '# دقيقة',
      few: '# دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '# دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'فورًا';

  @override
  String get autoLockNever => 'أبدًا';

  @override
  String get sortIssuer => 'الجهة المصدرة';

  @override
  String get sortAccountName => 'اسم الحساب';

  @override
  String get sortManual => 'يدوي';

  @override
  String get launcherCalculator => 'الآلة الحاسبة';

  @override
  String get launcherCalendar => 'التقويم';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get secDisplay => 'الشاشة';

  @override
  String get secSecurity => 'الأمان';

  @override
  String get secBackup => 'النسخ الاحتياطي والاستيراد';

  @override
  String get secSync => 'المزامنة';

  @override
  String get secBrowser => 'إضافة المتصفح';

  @override
  String get secAbout => 'حول';

  @override
  String get appearanceTile => 'المظهر';

  @override
  String get appearanceSubtitle => 'السمة واللون والخطوط والأحجام';

  @override
  String get sortTile => 'الترتيب';

  @override
  String get hideCodesTile => 'إخفاء الرموز حتى اللمس';

  @override
  String get keepAwakeTile => 'إبقاء الشاشة مضاءة';

  @override
  String get vaultPassphrase => 'عبارة مرور الخزنة';

  @override
  String get passphraseType => 'نوع عبارة المرور';

  @override
  String get changePassphrase => 'تغيير عبارة المرور';

  @override
  String get removePassphrase => 'إزالة عبارة المرور';

  @override
  String get passphraseUpdated => 'حدثت عبارة المرور';

  @override
  String get passphraseRemoved => 'أزيلت عبارة المرور';

  @override
  String get currentPassphrase => 'عبارة المرور الحالية';

  @override
  String get newPassword => 'كلمة مرور جديدة';

  @override
  String get atLeast8 => '8 أحرف على الأقل';

  @override
  String get pinDigits => 'من 4 إلى 12 رقمًا';

  @override
  String get pinWeakWarning =>
      'يمكن تخمين PIN بسرعة ممن ينسخ ملف الخزنة. كلمة المرور أو مفتاح الجهاز أقوى بكثير.';

  @override
  String get passwordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get entriesMismatch => 'الإدخالات غير متطابقة';

  @override
  String get confirmMismatch => 'التأكيد غير متطابق';

  @override
  String get repeat => 'تكرار';

  @override
  String get current => 'الحالي';

  @override
  String get autoLockTile => 'القفل التلقائي';

  @override
  String get biometricUnlock => 'الفتح بالبصمة';

  @override
  String get biometricSubtitle =>
      'يفتح ببصمة الإصبع أو الوجه. المفتاح يبقى في Android Keystore';

  @override
  String get biometricStoreKey => 'يخزن مفتاح الخزنة في تخزين آمن';

  @override
  String get biometricHardwareConflict => 'عطل مفتاح الجهاز قبل استخدام البصمة';

  @override
  String get noBiometrics => 'لا بصمة على هذا الجهاز';

  @override
  String get hardwareKeyEnroll => 'تسجيل مفتاح جهاز';

  @override
  String get hardwareKeyEnrolled => 'سُجل مفتاح الجهاز';

  @override
  String get hardwareKeyRemoved => 'أزيل مفتاح الجهاز';

  @override
  String get hardwareKeyRemove => 'إزالة مفتاح الجهاز';

  @override
  String get hardwareKeyReplace => 'استبدال مفتاح الجهاز';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 في الفتحة 2 عبر USB أو NFC بالإضافة إلى PIN أو كلمة المرور';

  @override
  String get hardwareKeyTransport =>
      'USB على Linux وAndroid. NFC على Android وiOS';

  @override
  String get blockScreenshots => 'حظر لقطات الشاشة';

  @override
  String get blockScreenshotsAndroid => 'يحظر Android لقطات الشاشة وتسجيلها';

  @override
  String get blockScreenshotsOther =>
      'Android فقط. المنصات الأخرى تغطي الرموز في مبدل التطبيقات';

  @override
  String get clipboardTile => 'مسح الحافظة';

  @override
  String get clipboardSection => 'الحافظة';

  @override
  String get duressPin => 'PIN الإكراه';

  @override
  String get duressPinSet => 'تعيين PIN الإكراه';

  @override
  String get duressPinChange => 'تغيير PIN الإكراه';

  @override
  String get duressPinRemove => 'إزالة PIN الإكراه';

  @override
  String get duressPinSaved => 'حُفظ PIN الإكراه';

  @override
  String get duressPinWipes => 'PIN الإكراه يمحو الخزنة';

  @override
  String get duressScreen => 'شاشة الإكراه';

  @override
  String get duressKeepDisguise =>
      'التمويه يبقى كما هو. استعد فقط من نسخة احتياطية';

  @override
  String get disguiseTile => 'التمويه';

  @override
  String get disguiseSubtitle => 'يفتح التمويه ولا يعرض الرموز';

  @override
  String get launcherIcon => 'أيقونة التطبيق';

  @override
  String launcherAppliedNote(String label) {
    return '$label. قد تستغرق الشاشة الرئيسية لحظة للتحديث';
  }

  @override
  String get needsPinFirst => 'عين PIN أو كلمة مرور أولًا';

  @override
  String get lockTile => 'القفل';

  @override
  String get processSandbox => 'عزل العمليات';

  @override
  String get autoBackups => 'النسخ الاحتياطية التلقائية';

  @override
  String get backupCopyNote => 'نُسخ من الخزنة المشفرة محمية بعبارة مرورك';

  @override
  String get backupNoPassphraseNote =>
      'النسخ الاحتياطية تنسخ الخزنة المشفرة فلا تُقرأ إلا بعبارة مرور. هذه الخزنة بلا عبارة مرور.';

  @override
  String get backupNeedFolder =>
      'النسخ التلقائية تحتاج مجلدًا يستطيع التطبيق الكتابة فيه. استخدم التصدير على هذه المنصة.';

  @override
  String get backupNow => 'نسخ احتياطي الآن';

  @override
  String get backupSaved => 'حُفظت النسخة الاحتياطية';

  @override
  String get backupVerified => 'كُتبت النسخة الاحتياطية وتحقق منها';

  @override
  String get backupFolderHint =>
      'اختر مجلدًا في المستندات أو التنزيلات أو سطح المكتب بسبب العزل';

  @override
  String get folderBad => 'تعذر استخدام ذلك المجلد';

  @override
  String get folderTile => 'المجلد';

  @override
  String get frequencyTile => 'التكرار';

  @override
  String get freqAfterChange => 'بعد كل تغيير';

  @override
  String get freqDaily => 'يوميًا';

  @override
  String get freqWeekly => 'أسبوعيًا';

  @override
  String get backupsToKeep => 'نسخ محفوظة';

  @override
  String get lastBackup => 'آخر نسخة';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name، $size';
  }

  @override
  String get noBackupYet => 'لم تُكتب نسخة بعد';

  @override
  String get notChosen => 'لم يُختر';

  @override
  String get exportEncrypted => 'تصدير نسخة مشفرة';

  @override
  String get exportSeed => 'تصدير ملف seed';

  @override
  String get seedSavedNote => 'حُفظ ملف seed. غير مشفر';

  @override
  String get exportCancelled => 'أُلغي التصدير';

  @override
  String get confirmExportTitle => 'تأكيد التصدير';

  @override
  String get confirmEraseTitle => 'تأكيد الحذف';

  @override
  String get confirmWipeTitle => 'تأكيد المسح الكامل';

  @override
  String get typeExport => 'اكتب EXPORT';

  @override
  String get typeErase => 'اكتب ERASE';

  @override
  String get typeWipe => 'اكتب WIPE';

  @override
  String get wipeNotEnabled => 'المسح الكامل لم يكن مفعلًا';

  @override
  String get notEncryptedConfirm => 'غير مشفر. أكد قبل الحفظ';

  @override
  String get eraseVault => 'حذف الخزنة';

  @override
  String get eraseVaultSubtitle => 'يحذف كل الحسابات ويعرض الإعداد من جديد';

  @override
  String get eraseConfirmBody =>
      'هذا يحذف كل الحسابات على هذا الجهاز. النسخ التي حفظتها لا تُحذف. لا يمكن التراجع.';

  @override
  String get erase => 'حذف';

  @override
  String get importTile => 'استيراد';

  @override
  String get syncOff => 'معطلة. اربط الأجهزة على شبكتك المحلية';

  @override
  String get syncOn => 'مفعلة. الأجهزة ترتبط على شبكتك المحلية';

  @override
  String get bridgeTile => 'جسر المتصفح';

  @override
  String get bridgeOff => 'معطل. اسمح لمتصفح مرتبط بطلب الرموز';

  @override
  String get bridgeOn =>
      'مفعّل. المتصفحات المرتبطة يمكنها طلب رموز المواقع المرتبطة';

  @override
  String get steamAlerts => 'تنبيهات تأكيدات Steam';

  @override
  String get steamAlertsSubtitle =>
      'ينبه ما دامت الخزنة مفتوحة. تتوقف الفحوص عند القفل.';

  @override
  String get needsAttention => 'يحتاج انتباهك';

  @override
  String get checking => 'جارٍ الفحص';

  @override
  String get livePreviewNote => 'معاينة حية تطبق في كل مكان';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version. Apache License 2.0. الرموز تُولد على الجهاز.';
  }

  @override
  String get noneSet => 'لا شيء معين';

  @override
  String get notAvailableBrowser => 'غير متاح في المتصفح';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# بايت',
      many: '# بايت',
      few: '# بايت',
      two: 'بايتان',
      one: 'بايت واحد',
      zero: '# بايت',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size ك.ب';
  }

  @override
  String get enrollHardwareKeyTitle => 'تسجيل مفتاح جهاز';

  @override
  String get whileAppOpen => 'بينما Sigilbox مفتوح';

  @override
  String get themeSigilDark => 'Sigil داكنة';

  @override
  String get themeAmoled => 'أسود AMOLED';

  @override
  String get themePaperLight => 'ورقي فاتح';

  @override
  String get themeDusk => 'غسق';

  @override
  String get themeContrast => 'تباين عالٍ';

  @override
  String get themeSystem => 'النظام';

  @override
  String get accentCopper => 'نحاسي';

  @override
  String get accentAmber => 'كهرماني';

  @override
  String get accentRose => 'وردي';

  @override
  String get accentViolet => 'بنفسجي';

  @override
  String get accentIndigo => 'نيلي';

  @override
  String get accentAzure => 'سماوي';

  @override
  String get accentTeal => 'أخضر مزرق';

  @override
  String get accentGreen => 'أخضر';

  @override
  String get accentLime => 'ليموني';

  @override
  String get accentGraphite => 'غرافيتي';

  @override
  String get accentCustom => 'مخصص';

  @override
  String get fontSameAsInterface => 'مثل الواجهة';

  @override
  String get densityCompact => 'مضغوطة';

  @override
  String get densityComfortable => 'مريحة';

  @override
  String get densitySpacious => 'واسعة';

  @override
  String get sizeSmall => 'صغير';

  @override
  String get sizeMedium => 'متوسط';

  @override
  String get sizeLarge => 'كبير';

  @override
  String get sizeXlarge => 'كبير جدًا';

  @override
  String get cornerSharp => 'حادة';

  @override
  String get cornerRounded => 'مستديرة';

  @override
  String get cornerRound => 'دائرية';

  @override
  String get motionSystem => 'النظام';

  @override
  String get motionReduce => 'تقليل';

  @override
  String get motionFull => 'كاملة';

  @override
  String get appearancePreview => 'معاينة';

  @override
  String get appearancePreviewNote =>
      'رموزك وإعداداتك تستخدم هذه الألوان والخطوط في كل مكان بما فيها شاشة القفل.';

  @override
  String get accentAdjusted => 'عُدل لتحسين القراءة';

  @override
  String get themeSection => 'السمة';

  @override
  String get accentSection => 'اللون المميز';

  @override
  String get interfaceFont => 'خط الواجهة';

  @override
  String get codeFontTile => 'خط الرموز';

  @override
  String textSize(int percent) {
    return 'حجم النص $percent٪';
  }

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get densityTile => 'الكثافة';

  @override
  String get codeSizeTile => 'حجم الرمز';

  @override
  String get cornersTile => 'الزوايا';

  @override
  String get motionTile => 'الحركات';

  @override
  String get countdownRings => 'حلقات العد التنازلي';

  @override
  String get resetAppearance => 'إعادة تعيين المظهر';

  @override
  String get resetAppearanceBody =>
      'السمة واللون والخطوط والأحجام والكثافة تعود إلى الافتراضيات.';

  @override
  String themeSwatchSemantics(String name) {
    return 'سمة $name';
  }

  @override
  String get formAccount => 'الحساب';

  @override
  String get formAddWebsite => 'إضافة موقع';

  @override
  String get formAlgorithm => 'الخوارزمية';

  @override
  String get formAlreadyListed => 'موجود في القائمة';

  @override
  String get formMaxWebsites => '5 مواقع كحد أقصى لكل حساب';

  @override
  String get formCounter => 'العداد';

  @override
  String get formDeviceId => 'معرف الجهاز';

  @override
  String get formDigits => 'الأرقام';

  @override
  String get formEditTitle => 'تحرير الحساب';

  @override
  String get formGroup => 'المجموعة';

  @override
  String get formWebsitesHint =>
      'أسماء النطاقات التي يمكن لمتصفح مرتبط استخدامها مثل example.com';

  @override
  String get formIdentitySecret => 'سر الهوية';

  @override
  String get formIssuer => 'الجهة المصدرة';

  @override
  String get formDeviceIdHint => 'يبدو مثل android: متبوعًا بـ UUID';

  @override
  String get formIconHint => 'يُختار بالاسم أو اختر حرفًا';

  @override
  String get formNeededForConfirmations => 'مطلوب للتأكيدات';

  @override
  String get formNote => 'ملاحظة';

  @override
  String get formPeriod => 'الفترة';

  @override
  String get formRevocationCode => 'رمز الإلغاء';

  @override
  String get formSecret => 'السر';

  @override
  String get formSharedSecret => 'السر المشترك';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'هذا ليس اسم نطاق صالحًا';

  @override
  String get formType => 'النوع';

  @override
  String get formWebsites => 'المواقع';

  @override
  String formAutoService(String service) {
    return 'تلقائي، $service';
  }

  @override
  String get formAutoLetter => 'تلقائي، حرف';

  @override
  String get iconLetterShort => 'حرف';

  @override
  String get hexColor => 'لون ست عشري';

  @override
  String get hexColorHint => 'استخدم ستة أرقام ست عشرية مثل d7a15e';

  @override
  String get useThisColor => 'استخدام هذا اللون';

  @override
  String get lightness => 'الإضاءة';

  @override
  String accentSemantics(String label) {
    return 'لون مميز $label';
  }

  @override
  String get vaultFileUnreadable => 'تعذر قراءة ملف الخزنة';

  @override
  String get passphraseRequiredBrowser => 'عبارة المرور مطلوبة في المتصفح';

  @override
  String get vaultCreateFailed => 'تعذر إنشاء الخزنة';

  @override
  String get fileOpenFailed => 'تعذر فتح ذلك الملف';

  @override
  String get fileSaveFailed => 'تعذر حفظ الملف';

  @override
  String get unlockFirst => 'افتح الخزنة أولًا';

  @override
  String get setPinOrPasswordFirst => 'عين PIN أو كلمة مرور أولًا';

  @override
  String get deviceNoHardwareKey =>
      'هذا الجهاز لا يستطيع التواصل مع مفتاح جهاز';

  @override
  String get touchCurrentHardwareKey => 'المس مفتاح الجهاز الحالي';

  @override
  String get noHardwareEnrolled => 'لا مفتاح جهاز مسجل';

  @override
  String get typeEraseConfirm => 'اكتب ERASE للتأكيد';

  @override
  String get vaultMissing => 'الخزنة مفقودة';

  @override
  String get currentPassphraseMismatch => 'عبارة المرور الحالية غير متطابقة';

  @override
  String get browserVaultNeedsPassphrase => 'خزنة المتصفح تحتاج عبارة مرور';

  @override
  String get noPassphraseSet => 'لا عبارة مرور معينة';

  @override
  String get removeHardwareFirst => 'أزل مفتاح الجهاز أولًا';

  @override
  String get setVaultPinFirst => 'عين PIN الخزنة أولًا';

  @override
  String get duressPinLength => 'يجب أن يكون PIN الإكراه من 4 إلى 12 رقمًا';

  @override
  String get duressPinDifferent => 'اختر PIN مختلفًا عن PIN الخزنة';

  @override
  String get duressPinAlreadySet => 'PIN الإكراه هذا معين بالفعل';

  @override
  String get setPinBeforeDisguise => 'عين PIN قبل تمويه التطبيق';

  @override
  String get calculatorNeedsNumericPin =>
      'تمويه الآلة الحاسبة يحتاج PIN رقميًا';

  @override
  String get passwordLengthError =>
      'يجب أن تكون كلمة المرور من 8 إلى 128 حرفًا';

  @override
  String get saveFailedKeepsMemory =>
      'تعذر حفظ تغييراتك. تبقى في الذاكرة حتى يمكن كتابة الخزنة. أعد المحاولة أو صدر نسخة احتياطية.';

  @override
  String get steamConfirmationTitle => 'تأكيد Steam';

  @override
  String get browserApprovalAlert => 'متصفح مرتبط يطلب الموافقة';

  @override
  String steamConfirmationWaiting(String who) {
    return 'تأكيد ينتظر لـ $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# تأكيد Steam ينتظر.',
      many: '# تأكيد Steam ينتظر.',
      few: '# تأكيدات Steam تنتظر.',
      two: 'تأكيدا Steam ينتظران.',
      one: 'تأكيد Steam واحد ينتظر.',
      zero: 'لا تأكيدات Steam تنتظر.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'مفتاح الخزنة مفقود. استورد نسخة احتياطية لاستعادته';

  @override
  String get vaultUnreadableRestore =>
      'تعذر قراءة ملف الخزنة. استورد نسخة احتياطية لاستعادته.';

  @override
  String get backupErrorFolderMissing => 'مجلد النسخ مفقود';

  @override
  String get backupErrorPermission => 'فقد التطبيق إذن الكتابة في مجلد النسخ';

  @override
  String get backupErrorVerify => 'تعذر التحقق من النسخة بعد الكتابة';

  @override
  String get backupErrorWrite => 'تعذر كتابة النسخة الاحتياطية';

  @override
  String get importTooMany => 'ذلك الملف فيه حسابات كثيرة جدًا';

  @override
  String get importUnreadable => 'تعذر قراءة ذلك الملف';

  @override
  String get importFileTooLarge => 'ذلك الملف كبير جدًا';

  @override
  String get importNeedsHardwareKey =>
      'تلك النسخة تحتاج مفتاح الجهاز الذي كُتبت به';

  @override
  String get importWrongPassword => 'كلمة المرور تلك لم تفتح النسخة';

  @override
  String get importFileEmpty => 'ذلك الملف فارغ';

  @override
  String get importImageTooLarge => 'تلك الصورة كبيرة جدًا';

  @override
  String get importNoQr => 'لم يُعثر على رمز QR في تلك الصورة';

  @override
  String get importQrNotAccount => 'رمز QR ذلك ليس رابط حساب';

  @override
  String get importBackupNoAccounts => 'النسخة الاحتياطية بلا حسابات';

  @override
  String get importFormatUnsupported => 'صيغة الملف تلك غير مدعومة';

  @override
  String get importNoLinks => 'لم يُعثر على روابط حسابات';

  @override
  String get importNoAccounts => 'لم يُعثر على حسابات';

  @override
  String get importMigrationNoData => 'رابط الترحيل لم يحمل بيانات';

  @override
  String get importNotOtpauth => 'الرابط ليس رابط otpauth';

  @override
  String get importNoSecret => 'الرابط بلا سر';

  @override
  String get importMigrationNoAccounts => 'رابط الترحيل لم يحمل حسابات';

  @override
  String get importMigrationNoSecret => 'سجل الترحيل لم يحمل سرًا';

  @override
  String get importAegisIncomplete => 'ملف Aegis ذلك ناقص';

  @override
  String get importAegisNoSlot => 'ملف Aegis ذلك بلا خانة كلمة مرور';

  @override
  String get importAegisUnsupported =>
      'ملف Aegis ذلك يستخدم معاملات غير مدعومة';

  @override
  String get importAegisNoAccounts => 'ملف Aegis ذلك بلا حسابات';

  @override
  String get importTwofasIncomplete => 'ملف 2FAS ذلك ناقص';

  @override
  String get importTwofasNoAccounts => 'ملف 2FAS ذلك بلا حسابات';

  @override
  String get importBitwardenLocked =>
      'تصدير Bitwarden هذا مرتبط بحسابه. صدر ملفًا محميًا بكلمة مرور بدلًا من ذلك';

  @override
  String get importBitwardenUnsupported =>
      'ملف Bitwarden ذلك يستخدم معاملات غير مدعومة';

  @override
  String get importBitwardenUnknownKdf =>
      'ملف Bitwarden ذلك يستخدم اشتقاق مفتاح مجهولًا';

  @override
  String get importBitwardenIncomplete => 'ملف Bitwarden ذلك ناقص';

  @override
  String get importBitwardenNoCodes => 'ملف Bitwarden ذلك بلا حسابات برموز';

  @override
  String get importBitwardenEncType =>
      'ملف Bitwarden ذلك يستخدم نوع تشفير غير مدعوم';

  @override
  String get importTruncated => 'ذلك الملف مقطوع';

  @override
  String get importProtonNoAccounts => 'نسخة Proton تلك بلا حسابات';

  @override
  String get importProtonIncomplete => 'نسخة Proton تلك ناقصة';

  @override
  String get importProtonVersion => 'إصدار نسخة Proton ذاك غير مدعوم';

  @override
  String get importLinkSkipped => 'تُخطي رابط تعذرت قراءته';

  @override
  String get importFmtSigilbox => 'نسخ Sigilbox الاحتياطية وملفات seed';

  @override
  String get importFmtAegis => 'Aegis صريح ومشفر';

  @override
  String get importFmtAndotp => 'andOTP صريح ومشفر';

  @override
  String get importFmtTwofas => '2FAS صريح ومشفر';

  @override
  String get importFmtStratum => 'Stratum (Authenticator Pro) صريح ومشفر';

  @override
  String get importFmtProton => 'Proton Authenticator صريح ومشفر';

  @override
  String get importFmtBitwarden => 'Bitwarden JSON صريح ومحمي بكلمة مرور';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'روابط ترحيل Google Authenticator';

  @override
  String get importFmtSteam => 'ملفات maFiles لـ Steam';

  @override
  String get importFmtOtpauth =>
      'روابط otpauth وقوائم نصية صريحة (ente Auth وWinAuth وغيرها)';

  @override
  String get importFmtQr => 'صور رموز QR (لقطات وصور رموز الإعداد)';

  @override
  String get stfIfSteamAskedYouTo =>
      'إذا طلب Steam الموافقة على هذا الدخول فوافق في تطبيق Steam. ينتظر Sigilbox هنا حتى يرد Steam.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'أصبح Steam Guard في Sigilbox. المصادق السابق سيتوقف عن توليد الرموز. احتفظ برمز الإلغاء في مكان آخر.';

  @override
  String get stfRevocationCode => 'رمز الإلغاء';

  @override
  String get stfRevocationCodeCopied => 'نُسخ رمز الإلغاء';

  @override
  String get stcConfirmations => 'التأكيدات';

  @override
  String get stcSteamStillNeedsTheSms =>
      'ما زال Steam يحتاج رمز SMS قبل إتمام هذا المصادق. رمز الإلغاء على شاشة الإعداد.';

  @override
  String get stcFinishSetup => 'إنهاء الإعداد';

  @override
  String get stcSetUpSteamGuard => 'إعداد Steam Guard';

  @override
  String get stcSignIn => 'تسجيل الدخول';

  @override
  String get stcSignInAgain => 'تسجيل الدخول مجددًا';

  @override
  String get stcAllow => 'سماح';

  @override
  String get stcDeny => 'رفض';

  @override
  String get stcThatAccountIsNoLonger => 'ذلك الحساب لم يعد في الخزنة';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'المتصفح لا يستطيع الوصول إلى Steam. افتح Sigilbox على هاتف أو حاسوب للسماح بالتأكيدات أو رفضها. الرموز تستمر في العمل هنا.';

  @override
  String get stcNothingIsWaiting => 'لا شيء ينتظر.';

  @override
  String get stcRefresh => 'تحديث';

  @override
  String get stqApproveASignIn => 'الموافقة على دخول';

  @override
  String get stqScanQr => 'مسح QR';

  @override
  String get stqLookUpSignIn => 'البحث عن دخول';

  @override
  String get stqApproveAnother => 'الموافقة على آخر';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'المتصفح لا يستطيع الوصول إلى Steam. افتح Sigilbox على هاتف أو حاسوب للموافقة على دخول بـ QR. الرموز تستمر في العمل هنا.';

  @override
  String get stqThisNetworkHasSignedIn => 'هذه الشبكة سجلت الدخول من قبل.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'اسمح أو ارفض ما ينتظره Steam لـ $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'امسح رمز QR الذي يعرضه Steam على الجهاز الآخر. هذا يسجل دخول $account هناك. تحقق من المكان قبل السماح.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'سجل الدخول مرة واحدة حتى يستطيع Sigilbox الموافقة على دخول QR لـ $account. كلمة المرور تُرسل إلى Steam ولا تُحفظ.';
  }

  @override
  String get synScanTheQrCode => 'امسح رمز QR';

  @override
  String get synPair => 'ربط';

  @override
  String get synSyncNow => 'مزامنة الآن';

  @override
  String get synNameForExampleHome => 'اسم مثل المنزل';

  @override
  String get synPairedTheFirstSyncIs => 'تم الربط. المزامنة الأولى جارية.';

  @override
  String get synApply => 'تطبيق';

  @override
  String get synNoPairedDevicesYet => 'لا أجهزة مرتبطة بعد';

  @override
  String get synTurnsOffSyncAndRemoves => 'يعطل المزامنة ويزيل كل الروابط';

  @override
  String get synNumbersMatch => 'الأرقام متطابقة';

  @override
  String get synShownToDevicesYouPair => 'يظهر للأجهزة التي تربطها';

  @override
  String get synItWillNeedToPair =>
      'سيحتاج إلى إعادة الربط قبل أن يتمكن من المزامنة.';

  @override
  String get synForgetDevice => 'نسيان الجهاز؟';

  @override
  String get synSyncCopiesYourWholeVault =>
      'المزامنة تنسخ خزنتك كاملة بما فيها رموز دخول Steam إلى الأجهزة التي تربطها. مشفرة طرفًا لطرف على شبكتك المحلية. لا خوادم ولا سحابة. تعمل فقط بينما التطبيق مفتوح والخزنة مفتوحة.';

  @override
  String get synAutoSync => 'المزامنة التلقائية';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'خزنتك كاملة بما فيها رموز دخول Steam ستذهب إلى الأجهزة التي تربطها. مشفرة طرفًا لطرف على شبكتك المحلية. لا خوادم ولا سحابة.';

  @override
  String get synSyncIsNotAvailableIn =>
      'المزامنة غير متاحة في المتصفح. استخدم تطبيق Android أو Linux أو الحاسوب.';

  @override
  String get synDoesThisNumberMatchOn => 'هل يتطابق هذا الرقم على الجهازين؟';

  @override
  String get synSync => 'المزامنة';

  @override
  String get synWhileAPairedDeviceIs => 'بينما جهاز مرتبط متاح';

  @override
  String get synRemove => 'إزالة';

  @override
  String get synShowCodeOnThisDevice => 'إظهار الرمز على هذا الجهاز';

  @override
  String get synTurnOnSync => 'تفعيل المزامنة؟';

  @override
  String get synIgnore => 'تجاهل';

  @override
  String get synConnectByAddress => 'اتصال بالعنوان';

  @override
  String get synTurnOffSync => 'تعطيل المزامنة';

  @override
  String get synShowACodeOrEnter => 'أظهر رمزًا أو أدخله';

  @override
  String get synTrustThisNetwork => 'الوثوق بهذه الشبكة';

  @override
  String get synForgetAllDevices => 'نسيان كل الأجهزة';

  @override
  String get synApplyDeletions => 'تطبيق الحذوفات؟';

  @override
  String get synNameOrLeaveEmptyTo => 'اسم أو اتركه فارغًا للتخطي';

  @override
  String get synEnterACode => 'أدخل رمزًا';

  @override
  String get synForget => 'نسيان';

  @override
  String get synTurnOn => 'تفعيل';

  @override
  String get synPairADevice => 'ربط جهاز';

  @override
  String get synPairedDevicesAreKept => 'الأجهزة المرتبطة محفوظة';

  @override
  String get brsForget => 'نسيان';

  @override
  String get brsDoesThisNumberMatchIn =>
      'هل يتطابق هذا الرقم مع ما في الإضافة؟';

  @override
  String get brsPairedTheBrowserCanNow =>
      'تم الربط. المتصفح يمكنه الآن طلب الرموز.';

  @override
  String get brsSixWordsOrAQr => 'ست كلمات أو رمز QR صالحة مرة واحدة';

  @override
  String get brsRelayAddress => 'عنوان المرحل';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'متصفحات هذا الجهاز تصل إلى التطبيق على 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'يرسل الرمز الحالي فقط داخل القناة المشفرة. السر لا يغادر الخزنة أبدًا.';

  @override
  String get brsPort => 'المنفذ';

  @override
  String get brsThisHostNameIsShown =>
      'يُعرض اسم النطاق هذا كـ punycode لأنه يحوي أحرفًا قد تحاكي أحرفًا أخرى. تحقق بعناية.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'جسر المتصفح يحتاج خادمًا محليًا لا تستطيع نسخة الويب تشغيله. استخدم تطبيق الحاسوب أو الهاتف.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'لا شيء بعد. تظهر الطلبات هنا أثناء عمل التطبيق.';

  @override
  String get brsBrowserBridge => 'جسر المتصفح';

  @override
  String get brsLocal => 'محلي';

  @override
  String get brsNoBrowsersPairedYet => 'لا متصفحات مرتبطة بعد';

  @override
  String get brsDecline => 'رفض';

  @override
  String get brsRelay => 'مرحل';

  @override
  String get brsPairingDidNotFinishTry => 'لم يكتمل الربط. أعد المحاولة.';

  @override
  String get brsBrowserExtension => 'إضافة المتصفح';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'المتصفحات على شبكات المزامنة الموثوقة يمكنها الوصول إلى التطبيق. أبدًا عبر بيانات الهاتف أو VPN';

  @override
  String get brsPairABrowser => 'ربط متصفح';

  @override
  String get brsTrustedNetworks => 'الشبكات الموثوقة';

  @override
  String get synTurnOnSyncAction => 'تفعيل المزامنة';

  @override
  String get steamAccountInvalid => 'اسم الحساب غير صالح';

  @override
  String get steamPasswordInvalid => 'كلمة المرور غير صالحة';

  @override
  String get steamGuardCodeInvalid => 'رمز Steam Guard غير صالح';

  @override
  String get steamDeviceIdInvalid => 'معرف الجهاز غير صالح';

  @override
  String get steamSmsCodeInvalid => 'رمز SMS غير صالح';

  @override
  String get steamSmsRejected => 'رمز SMS ذاك لم يُقبل';

  @override
  String get steamActivateFailed => 'لم يفعل Steam المصادق';

  @override
  String get steamTimeMissing => 'لم يُرجع Steam الوقت';

  @override
  String get steamQrNotSignin => 'رمز QR ذاك ليس دخول Steam.';

  @override
  String get steamSigninRejected => 'لم يقبل Steam ذلك الدخول.';

  @override
  String get steamConfirmationInvalid => 'التأكيد غير صالح';

  @override
  String get steamSigninNotStarted => 'الدخول لم يبدأ';

  @override
  String get steamSharedSecretMissing => 'السر المشترك مفقود';

  @override
  String get steamIdInvalid => 'Steam ID غير صالح';

  @override
  String get steamIdentitySecretMissing => 'سر الهوية مفقود';

  @override
  String get steamTimeInvalid => 'الوقت غير صالح';

  @override
  String get steamSessionMissing => 'جلسة Steam مفقودة';

  @override
  String get steamKeyRejected => 'رفض Steam مفتاح الدخول';

  @override
  String get steamPasswordTooLong => 'كلمة المرور طويلة جدًا';

  @override
  String get steamEncryptionFailed => 'فشل تشفير كلمة المرور';

  @override
  String get steamRefreshFailed => 'لم يجدد Steam الجلسة';

  @override
  String get steamQrRejected => 'رفض Steam رمز QR ذاك.';

  @override
  String get steamResponseRejected => 'رُفض رد Steam';

  @override
  String get steamAuthResponseRejected => 'رُفض رد مصادق Steam';

  @override
  String get steamSigninAgain => 'سجل الدخول مجددًا لتحميل التأكيدات.';

  @override
  String get steamSigninUnfinished => 'لم يكمل Steam الدخول';

  @override
  String get steamUnreachable => 'تعذر الوصول إلى Steam';

  @override
  String steamRequestRejected(String detail) {
    return 'رفض Steam الطلب ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'لدى Steam مصادق على هذا الحساب بالفعل. أزله أو أكمل رمز SMS الخاص به وأعد المحاولة.';

  @override
  String get steamAskedAgain => 'طلب Steam رمز مصادق آخر. أعد محاولة رمز SMS.';

  @override
  String get steamDidNotAdd =>
      'لم يضف Steam المصادق. أزل القديم أو أكمل رمز SMS الخاص به وأعد المحاولة.';

  @override
  String get steamSigninUnfinishedApprove =>
      'لم يكمل Steam الدخول. وافق في تطبيق Steam أو أعد المحاولة.';

  @override
  String get steamNoConfirmations =>
      'لم يُرجع Steam تأكيدات. سجل الدخول مجددًا.';

  @override
  String get steamRateLimitSetup =>
      'يقيد Steam إعداد المصادق. انتظر وأعد المحاولة.';

  @override
  String get steamRateLimitApproval =>
      'يقيد Steam الموافقة على الدخول. انتظر وأعد المحاولة.';

  @override
  String get steamQrExpired =>
      'انتهت صلاحية رمز QR ذاك. حدثه على الجهاز الآخر وامسحه مجددًا.';

  @override
  String get steamSessionExpiredSms =>
      'انتهت جلسة Steam. سجل الدخول مجددًا ثم أكمل رمز SMS.';

  @override
  String get steamSessionExpiredQr =>
      'انتهت جلسة Steam. سجل الدخول مجددًا ثم امسح رمز QR.';

  @override
  String get steamRequestUnfinished => 'لم يستطع Steam إتمام ذلك الطلب';

  @override
  String get steamAuthRejected => 'رفض Steam طلب المصادق';

  @override
  String get steamCodeMismatch => 'رمز المصادق لم يتطابق. أعد المحاولة.';

  @override
  String get steamAllowFailed => 'لم يستطع Steam السماح بالتأكيد';

  @override
  String get steamDenyFailed => 'لم يستطع Steam رفض التأكيد';

  @override
  String get steamSigninRejectedGeneric => 'رفض Steam الدخول';

  @override
  String get steamAddressRejected => 'رُفض عنوان Steam';

  @override
  String get steamRedirectRejected => 'وجه Steam خارج الطلب';

  @override
  String get steamNativeOnly =>
      'تسجيل Steam والتأكيدات والدخول بـ QR تعمل في تطبيقات الهاتف والحاسوب';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'رد Steam كان كبيرًا جدًا';

  @override
  String get steamUnreachableGeneric => 'تعذر الوصول إلى Steam';

  @override
  String get steamAccountGone => 'حساب Steam ذاك لم يعد في الخزنة';

  @override
  String get syncErrNotEnabled => 'المزامنة معطلة';

  @override
  String get syncErrLocked => 'افتح الخزنة للمزامنة';

  @override
  String get syncErrNoNetwork => 'لا شبكة متاحة';

  @override
  String get syncErrNetworkNotAllowed => 'هذه الشبكة غير موثوقة للمزامنة';

  @override
  String get syncErrPeerNotFound => 'لم يُعثر على الجهاز الآخر';

  @override
  String get syncErrPeerUnreachable => 'تعذر الوصول إلى الجهاز الآخر';

  @override
  String get syncErrAuthFailed => 'تعذر التحقق من الجهاز الآخر';

  @override
  String get syncErrVersionMismatch => 'الجهاز الآخر يشغل إصدارًا غير متوافق';

  @override
  String get syncErrTimeout => 'انتهت مهلة المزامنة';

  @override
  String get syncErrTooLarge => 'بيانات المزامنة كبيرة جدًا';

  @override
  String get syncErrMergeNeedsConfirm => 'المزامنة تريد حذف حسابات كثيرة';

  @override
  String get syncErrPairingExpired => 'انتهت صلاحية رمز الربط';

  @override
  String get syncErrPairingFailed => 'رمز الربط غير متطابق';

  @override
  String get syncErrCancelled => 'ألغيت المزامنة';

  @override
  String get syncErrInternal => 'فشلت المزامنة';

  @override
  String get syncHintNetworkNotAllowed =>
      'وثق بهذه الشبكة أدناه أو اتصل بشبكة موثوقة';

  @override
  String get syncHintNoNetwork => 'اتصل بشبكة wifi أو ethernet';

  @override
  String get syncPaused => 'متوقفة مؤقتًا';

  @override
  String get syncFailed => 'فشلت المزامنة';

  @override
  String syncLastSync(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get syncNoSyncYet => 'لم تتم المزامنة بعد';

  @override
  String get comfortAsk => 'السؤال كل مرة';

  @override
  String get comfortActive => 'فقط بينما Sigilbox مفتوح ونشط';

  @override
  String get comfortUnlocked => 'ما دامت الخزنة مفتوحة';

  @override
  String get comfortAskSub => 'كل طلب رمز يعرض مطالبة موافقة هنا';

  @override
  String get comfortActiveSub =>
      'المواقع المرتبطة تُجاب تلقائيًا بينما التطبيق في المقدمة';

  @override
  String get comfortUnlockedSub =>
      'المواقع المرتبطة تُجاب حتى في الخلفية. استخدم هذا فقط لمتصفح تثق به تمامًا';

  @override
  String get brAuditCodeServed => 'قُدم رمز';

  @override
  String get brAuditLinkDenied => 'رُفض الربط';

  @override
  String get brAuditLinked => 'مربوط';

  @override
  String get brAuditDeniedLocked => 'مرفوض، الخزنة مقفلة';

  @override
  String get brAuditDeniedDeclined => 'مرفوض، رُفض';

  @override
  String get brAuditDeniedInactive => 'مرفوض، غير نشط';

  @override
  String get brAuditDeniedUnlinked => 'مرفوض، موقع غير مرتبط';

  @override
  String get brAuditDeniedRate => 'مرفوض، حد المعدل';

  @override
  String get brAuditDeniedUnsupported => 'مرفوض، غير مدعوم';

  @override
  String wordNumber(int n) {
    return 'الكلمة $n';
  }

  @override
  String pairingWith(String name) {
    return 'مع $name';
  }

  @override
  String promptAccount(String label) {
    return 'الحساب: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser يريد ربط هذا الحساب بـ:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser يطلب الرمز الحالي لاستخدامه على:';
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
    return 'المنفذ $port غير متاح على هذا الجهاز';
  }

  @override
  String get brLanBindFailed => 'تعذر ربط مستمع LAN على هذه الشبكة';

  @override
  String get disguiseSearchEvents => 'البحث في الأحداث';

  @override
  String get stfAccountNameLabel => 'اسم الحساب';

  @override
  String get synDeviceName => 'اسم الجهاز';

  @override
  String get synTrustNetworkAutoSync =>
      'الوثوق بهذه الشبكة للمزامنة التلقائية؟';

  @override
  String get brTurnOnBridge => 'تفعيل جسر المتصفح؟';

  @override
  String get brRelayAddress => 'عنوان المرحل';

  @override
  String get brPairedBrowsers => 'المتصفحات المرتبطة';

  @override
  String get brRecentRequests => 'الطلبات الأخيرة';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'آخر مزامنة: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أضيف #',
      many: 'أضيف #',
      few: 'أضيف #',
      two: 'أضيف اثنان',
      one: 'أضيف واحد',
      zero: 'لا إضافات',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حدّث #',
      many: 'حدّث #',
      few: 'حدّث #',
      two: 'حدّث اثنان',
      one: 'حدّث واحد',
      zero: 'لا تحديثات',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حذف #',
      many: 'حذف #',
      few: 'حذف #',
      two: 'حذف اثنان',
      one: 'حذف واحد',
      zero: 'لا حذف',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'لا تغييرات';

  @override
  String get synJustNow => 'الآن';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل # د',
      many: 'قبل # د',
      few: 'قبل # د',
      two: 'قبل # د',
      one: 'قبل # د',
      zero: 'قبل # د',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل # س',
      many: 'قبل # س',
      few: 'قبل # س',
      two: 'قبل # س',
      one: 'قبل # س',
      zero: 'قبل # س',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل # ي',
      many: 'قبل # ي',
      few: 'قبل # ي',
      two: 'قبل # ي',
      one: 'قبل # ي',
      zero: 'قبل # ي',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'الجهاز الآخر حذف # حسابا. طبّق عمليات الحذف نفسها هنا أو تجاهلها.',
      many: 'الجهاز الآخر حذف # حسابا. طبّق عمليات الحذف نفسها هنا أو تجاهلها.',
      few: 'الجهاز الآخر حذف # حسابات. طبّق عمليات الحذف نفسها هنا أو تجاهلها.',
      two: 'الجهاز الآخر حذف حسابين. طبّق عمليات الحذف نفسها هنا أو تجاهلها.',
      one: 'الجهاز الآخر حذف حسابا واحدا. طبّق عمليات الحذف نفسها هنا أو تجاهلها.',
      zero: 'الجهاز الآخر حذف # حسابا. طبّق عمليات الحذف نفسها هنا أو تجاهلها.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'الأجهزة المقترنة';

  @override
  String get synAllowedNetworks => 'الشبكات المسموح بها';

  @override
  String get synNetworkAlreadyTrusted => 'هذه الشبكة موثوقة بالفعل';

  @override
  String get synAutoSyncOnlyTrusted =>
      'المزامنة التلقائية تعمل في الشبكات الموثوقة فقط';

  @override
  String get synOnlyWifiEthernet =>
      'متاح عبر wifi أو ethernet فقط، وليس عبر الشبكة الخلوية أو VPN أبدا';

  @override
  String get synNetworkFallback => 'شبكة';

  @override
  String get synCurrentNetwork => 'الشبكة الحالية';

  @override
  String get synTrusted => 'موثوقة';

  @override
  String get synTurnOffHeader => 'إيقاف';

  @override
  String get synReady => 'جاهز';

  @override
  String get synLookingForOther => 'يجري البحث عن الجهاز الآخر';

  @override
  String get synSyncingState => 'تجري المزامنة';

  @override
  String get synOnTrustedNetwork => 'على شبكة موثوقة';

  @override
  String get synPairingWorksNoTrust =>
      'الاقتران يعمل على هذه الشبكة. المزامنة التلقائية تحتاج إلى الثقة.';

  @override
  String get synBothDevicesOpen =>
      'يجب أن يكون الجهازان مفتوحين ومفتوحي القفل وعلى الشبكة نفسها';

  @override
  String get synRemoveTrustedNetworkQ => 'إزالة الشبكة الموثوقة؟';

  @override
  String get synAutoSyncNoLongerRuns =>
      'لن تعمل المزامنة التلقائية على هذه الشبكة بعد الآن.';

  @override
  String get synForgetAllDevicesQ => 'نسيان كل الأجهزة؟';

  @override
  String get synTurnOffSyncQ => 'إيقاف المزامنة؟';

  @override
  String get synEveryPairingRemoved =>
      'تزال كل الاقترانات. ستحتاج الأجهزة إلى الاقتران من جديد.';

  @override
  String get synSyncStopsPairingsKept =>
      'تتوقف المزامنة. تحفظ الاقترانات للمرة القادمة.';

  @override
  String get synForgetAll => 'نسيان الكل';

  @override
  String get synTurnOffAction => 'إيقاف';

  @override
  String get synWordsDoNotMatch => 'هذه الكلمات لا تطابق أي رمز اقتران';

  @override
  String get synEnterAllSixWords => 'أدخل الكلمات الست كلها مفصولة بمسافات';

  @override
  String get synShowPairingCode => 'إظهار رمز الاقتران';

  @override
  String get synEnterPairingCode => 'إدخال رمز الاقتران';

  @override
  String get synOrTypeSixWords => 'أو اكتب الكلمات الست مفصولة بمسافات';

  @override
  String get synHostPortExample => 'host:port مثل 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'تنتهي الصلاحية بعد $seconds ث. الرمز يعمل مرة واحدة.';
  }

  @override
  String get brTurnOnBody =>
      'يمكن لإضافة متصفح مقترنة أن تطلب من هذا التطبيق رموز الحسابات التي تربطها بموقع. لا يغادر التطبيق إلا رمز موقع مربوط، إلى متصفح اقترنت به، داخل قناة مشفرة. لا يشارك أي شيء آخر.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'متى يمكن لـ $name الحصول على الرموز؟';
  }

  @override
  String brForgetBrowserQ(String name) {
    return 'نسيان $name؟';
  }

  @override
  String get brBrowserUnpairedBody =>
      'يلغى اقتران المتصفح فورا ويجب إعادة اقترانه لطلب الرموز.';

  @override
  String get brBridgeIntroBody =>
      'يمكن لإضافة Sigilbox للمتصفح أن تطلب من هذا التطبيق الرمز الحالي لحساب ربطته بموقع. لا يغادر التطبيق إلا رمز موقع مربوط، وإلى متصفح اقترنت به فقط، داخل قناة مشفرة. لا ترسل الأسرار والحسابات والمواقع أبدا.';

  @override
  String get brRelaySetAddressFirst =>
      'عبر خادم relay تستضيفه بنفسك. عيّن العنوان أولا';

  @override
  String brThroughRelayUrl(String url) {
    return 'عبر $url';
  }

  @override
  String get brNotSet => 'غير معين';

  @override
  String brEnterInExtension(int seconds) {
    return 'أدخلها في الإضافة. تنتهي الصلاحية بعد $seconds ث. الرمز يعمل مرة واحدة.';
  }

  @override
  String get brLinkWebsiteQ => 'ربط موقع؟';

  @override
  String get brSendCodeQ => 'إرسال رمز؟';

  @override
  String get brLinkAction => 'ربط';

  @override
  String get brSendOnce => 'إرسال مرة واحدة';

  @override
  String get brPortHint => 'من 1024 إلى 65535، الافتراضي 47892';

  @override
  String get setNewPin => 'PIN جديد';

  @override
  String get setRemovePassphraseBody =>
      'لن تحتاج الخزنة إلى عبارة مرور على هذا الجهاز بعد الآن. كل من يستطيع فتح مخزن التطبيق قد يستطيع فتح الخزنة.';

  @override
  String get setRemoveHardwareBody =>
      'لن يحمي مفتاح الأجهزة هذه الخزنة بعد الآن. ستكون عبارة المرور وحدها مطلوبة.';

  @override
  String get setRemoveDuressBody =>
      'سيتوقف PIN الإكراه عن العمل. هذا لا يحذف الخزنة.';

  @override
  String get setupPinWeakBody =>
      'كل من ينسخ ملف الخزنة يستطيع تخمين PIN بسرعة. كلمة المرور أو مفتاح الأجهزة أقوى بكثير.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# حسابا جاهزا للاستيراد',
      many: '# حسابا جاهزا للاستيراد',
      few: '# حسابات جاهزة للاستيراد',
      two: 'حسابان جاهزان للاستيراد',
      one: 'حساب واحد جاهز للاستيراد',
      zero: 'لا حسابات جاهزة للاستيراد',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'تسجيل الدخول إلى Steam';

  @override
  String get stfSteamGuardCodeLabel => 'رمز Steam Guard';

  @override
  String get stfWaitingForSteam => 'في انتظار Steam';

  @override
  String get stfConfirmBySms => 'التأكيد عبر SMS';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard مفعل';

  @override
  String get stfWebCannotCall =>
      'المتصفح لا يستطيع الاتصال بـ Steam. استخدم تطبيق الهاتف أو سطح المكتب لتفعيل Steam Guard والسماح بالتأكيدات. الرموز الموجودة في الخزنة تستمر في العمل هنا.';

  @override
  String get stfMoveSteamGuardBody =>
      'هذا ينقل Steam Guard إلى هذا الجهاز. قد يطلب Steam رمزا من البريد أو رمزا من المصادق الحالي أو موافقة في تطبيق Steam. ترسل كلمة المرور إلى Steam ولا تخزن.';

  @override
  String get stfSignInLoadBody =>
      'سجل الدخول لتحميل تأكيدات هذا الحساب. ترسل كلمة المرور إلى Steam ولا تخزن.';

  @override
  String get stfHidePassword => 'إخفاء كلمة المرور';

  @override
  String get stfShowPassword => 'إظهار كلمة المرور';

  @override
  String get stfEnterEmailCode => 'أدخل الرمز الذي أرسله Steam إليك بالبريد.';

  @override
  String get stfEnterAuthCode => 'أدخل الرمز من المصادق النشط الآن.';

  @override
  String get stfWriteRevocation =>
      'دوّن رمز الإلغاء قبل إدخال رمز SMS. يستخدمه Steam إذا فقدت هذا الجهاز. المصادق محفوظ في الخزنة بالفعل.';

  @override
  String get stfSmsCode => 'رمز SMS';

  @override
  String get stfSteamNoCode => 'لم يرجع Steam أي رمز';

  @override
  String get stfSetupGone => 'إعداد Steam لم يعد في الخزنة';

  @override
  String get stcCannotConfirmYet =>
      'هذا الحساب يستطيع توليد الرموز لكنه لا يستطيع تأكيد المبادلات بعد. فعّل Steam Guard أو استورد maFile يتضمن identity secret و device id.';

  @override
  String get stcConfirmationsForGuard => 'التأكيدات مخصصة لحسابات Steam Guard.';

  @override
  String get stcSignInOnceConfirmations =>
      'سجل الدخول مرة واحدة ليتمكن Sigilbox من سؤال Steam عما هو معلق. تبقى الجلسة في الخزنة.';

  @override
  String get stqSignInOnceApprove =>
      'سجل الدخول مرة واحدة ليتمكن Sigilbox من الموافقة على تسجيل الدخول هذا.';

  @override
  String get stqSharedSecretMissing => 'shared secret مفقود';

  @override
  String get stqSignInLink => 'رابط تسجيل الدخول';

  @override
  String get stqCanFinish => 'يمكن لـ Steam إتمام تسجيل الدخول على ذلك الجهاز.';

  @override
  String get stqDenied => 'رفض تسجيل الدخول هذا.';

  @override
  String get stqLocationMismatch => 'موقع تسجيل الدخول لا يطابق هذا الجهاز.';

  @override
  String get stqManyAttempts =>
      'رأى Steam محاولات تسجيل دخول كثيرة على هذا الطلب.';

  @override
  String get stqNetworkNew => 'هذه الشبكة لم تسجل الدخول من قبل.';

  @override
  String get stqSteamSignIn => 'تسجيل الدخول إلى Steam';

  @override
  String get stqSteamClient => 'عميل Steam';

  @override
  String get stqMobileApp => 'تطبيق الجوال';

  @override
  String get stqUnknownDevice => 'جهاز غير معروف';

  @override
  String get bioUnlockSigilbox => 'فتح قفل Sigilbox';
}
