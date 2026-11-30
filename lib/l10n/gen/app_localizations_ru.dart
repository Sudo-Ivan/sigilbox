// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Sigilbox';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get back => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get password => 'Пароль';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано';

  @override
  String get close => 'Закрыть';

  @override
  String get done => 'Готово';

  @override
  String get unlock => 'Разблокировать';

  @override
  String get unlockTitle => 'Sigilbox';

  @override
  String get enterPassphrase => 'Введите парольную фразу';

  @override
  String get useBiometrics => 'Использовать биометрию';

  @override
  String get useBiometricsUnlock => 'Разблокируйте биометрией';

  @override
  String get biometricsLockedOut =>
      'Биометрия заблокирована. Используйте парольную фразу или повторите позже';

  @override
  String get biometricsFailed => 'Биометрия не разблокировала хранилище';

  @override
  String get hardwareKeyRequired => 'Требуется аппаратный ключ';

  @override
  String get hardwareKeyNotRead => 'Аппаратный ключ не прочитан';

  @override
  String get hardwareKeyTouch => 'Коснитесь аппаратного ключа';

  @override
  String get enterPasswordThenKey =>
      'Введите пароль, затем коснитесь аппаратного ключа';

  @override
  String get enterPinThenKey =>
      'Введите PIN, затем коснитесь аппаратного ключа';

  @override
  String get deviceCannotReadKey =>
      'Это устройство не может читать аппаратный ключ';

  @override
  String get hardwareKeyTransportHint =>
      'USB в Linux и Android. NFC в Android и iOS.';

  @override
  String get passphraseMismatch => 'Парольная фраза не совпадает';

  @override
  String get pinPadHint => 'Введите PIN';

  @override
  String get setupWelcomeTitle => 'Хранилище запечатано';

  @override
  String get setupChooseLock => 'Выберите блокировку';

  @override
  String get setupSetLock => 'Установить блокировку';

  @override
  String get setupChoosePin => 'Выберите PIN';

  @override
  String get setupEnterPinAgain => 'Введите PIN ещё раз';

  @override
  String get setupConfirmPassword => 'Подтвердите пароль';

  @override
  String get setupCreateVault => 'Создать хранилище';

  @override
  String get setupPinsMismatch => 'PIN-коды не совпадают';

  @override
  String get setupPasswordsMismatch => 'Пароли не совпадают';

  @override
  String get setupPinLength => 'PIN должен содержать от 6 до 12 цифр';

  @override
  String get setupAddAccount => 'Добавьте аккаунт как удобно';

  @override
  String get setupCodesStayHere => 'Коды остаются здесь';

  @override
  String get setupImportBackup => 'Импортировать резервную копию или экспорт';

  @override
  String get setupSkipForNow => 'Пропустить';

  @override
  String get setupStartAgain => 'Начать заново';

  @override
  String get importAccountsTitle => 'Импорт аккаунтов';

  @override
  String get importAccountsBody =>
      'Добавьте их в хранилище или замените все уже сохранённые аккаунты.';

  @override
  String get importFinished => 'Импорт завершён.';

  @override
  String get importFileUnreadable => 'Не удалось прочитать этот файл';

  @override
  String get backupPassword => 'Пароль резервной копии';

  @override
  String get chooseFile => 'Выбрать файл';

  @override
  String get continueButton => 'Продолжить';

  @override
  String get replace => 'Заменить';

  @override
  String get supportedFormats => 'Поддерживаемые форматы';

  @override
  String importSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано # аккаунта.',
      many: 'Импортировано # аккаунтов.',
      few: 'Импортировано # аккаунта.',
      one: 'Импортирован # аккаунт.',
    );
    return '$_temp0';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено # записи.',
      many: 'Пропущено # записей.',
      few: 'Пропущено # записи.',
      one: 'Пропущена # запись.',
    );
    return '$_temp0';
  }

  @override
  String get scanQrTitle => 'Сканировать QR';

  @override
  String get cameraUnavailable =>
      'Камера недоступна. Вставьте ссылку вместо этого.';

  @override
  String get shareQrTitle => 'Поделиться как QR';

  @override
  String get shareQrWarning =>
      'Любой, кто отсканирует это, сможет генерировать ваши коды. Показывайте только своему устройству.';

  @override
  String get accountGone => 'Этого аккаунта больше нет';

  @override
  String get vaultOpenError => 'Не удалось открыть хранилище';

  @override
  String get startFreshTitle => 'Начать с нуля?';

  @override
  String get startFresh => 'Начать с нуля';

  @override
  String get startFreshDelete => 'Удалить и начать с нуля';

  @override
  String get startFreshFromBackup => 'Начать заново из резервной копии';

  @override
  String get addAccountTitle => 'Добавить аккаунт';

  @override
  String get addScanQr => 'Сканировать QR';

  @override
  String get addScanQrHint => 'Наведите камеру на код настройки';

  @override
  String get addManual => 'Ввести вручную';

  @override
  String get addManualHint => 'Введите секрет и данные самостоятельно';

  @override
  String get addImportFile => 'Импортировать файл';

  @override
  String get addImportFileHint => 'Перенесите аккаунты из другого приложения';

  @override
  String get addImportImage => 'Импортировать QR-изображение';

  @override
  String get addImportImageHint =>
      'Прочитайте коды настройки из скриншота или фото';

  @override
  String get addPasteLink => 'Вставить ссылку';

  @override
  String get addPasteLinkHint => 'Используйте ссылку otpauth из буфера обмена';

  @override
  String get addSteam => 'Настроить Steam Guard';

  @override
  String get addSteamHint => 'Перенесите аутентификатор Steam сюда';

  @override
  String get vaultBrokenBody =>
      'Повреждённый файл хранилища удаляется навсегда. То, что было только в нём, восстановить нельзя.';

  @override
  String shareQrClosesIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Закроется через # секунды',
      many: 'Закроется через # секунд',
      few: 'Закроется через # секунды',
      one: 'Закроется через # секунду',
    );
    return '$_temp0';
  }

  @override
  String get promptLinkLabel => 'ссылка otpauth';

  @override
  String get biometricInvalidated =>
      'Биометрия на этом устройстве изменилась. Разблокируйте парольной фразой, затем снова включите биометрическую разблокировку';

  @override
  String tryAgainInSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Повторите через # секунды',
      many: 'Повторите через # секунд',
      few: 'Повторите через # секунды',
      one: 'Повторите через # секунду',
    );
    return '$_temp0';
  }

  @override
  String get hardwareKeyPlugIn =>
      'Подключите ключ к устройству Linux или Android либо поднесите к телефону Android или iOS.';

  @override
  String get importPickFileBody =>
      'Выберите файл, экспортированный из другого приложения. Зашифрованные файлы запросят пароль резервной копии. Копии и резервные копии хранилища Sigilbox открываются парольной фразой, действовавшей при их записи.';

  @override
  String enterBackupPasswordFor(String app) {
    return 'Введите пароль резервной копии $app';
  }

  @override
  String accountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# аккаунта',
      many: '# аккаунтов',
      few: '# аккаунта',
      one: '# аккаунт',
    );
    return '$_temp0';
  }

  @override
  String get add => 'Добавить';

  @override
  String importFinishedWithSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импорт завершён. Пропущено # записи.',
      many: 'Импорт завершён. Пропущено # записей.',
      few: 'Импорт завершён. Пропущено # записи.',
      one: 'Импорт завершён. Пропущена # запись.',
    );
    return '$_temp0';
  }

  @override
  String get language => 'Язык';

  @override
  String get systemDefault => 'Язык системы';

  @override
  String get setupPinExplain =>
      'PIN содержит от 6 до 12 цифр. Пароль — не менее 8 символов. На телефоне или компьютере это можно пропустить. Браузерное хранилище всегда требует парольную фразу.';

  @override
  String get setupRestoreExplain =>
      'Импортируйте резервную копию или файл seed, затем выберите новую блокировку. На этом устройстве больше нет читаемого хранилища.';

  @override
  String get setupAddExplain =>
      'Отсканируйте QR-код, вставьте ссылку otpauth, введите секрет, импортируйте резервную копию или зарегистрируйте Steam Guard в приложении для телефона или компьютера.';

  @override
  String get setupVaultExplain =>
      'Секреты хранятся в хранилище AES-256-GCM. PIN или пароль оборачивает ключ с помощью Argon2id, также можно потребовать YubiKey. Android блокирует скриншоты, а скопированные коды могут стираться сами.';

  @override
  String get setupWelcomeBody =>
      'Sigilbox генерирует коды TOTP, HOTP и Steam Guard на этом устройстве. Коды остаются здесь. Регистрация Steam, подтверждения и вход по QR обращаются к Steam только когда вы это запускаете.';

  @override
  String get vaultEmptyTitle => 'Пока нет аккаунтов';

  @override
  String get vaultEmptyBody => 'Добавьте аккаунт TOTP, HOTP или Steam Guard.';

  @override
  String get vaultNoMatch => 'Ничего не найдено';

  @override
  String get vaultNoMatchHint => 'Попробуйте другой поиск или группу.';

  @override
  String get vaultAllAccounts => 'Все аккаунты';

  @override
  String get vaultFavorites => 'Избранное';

  @override
  String get vaultGroups => 'Группы';

  @override
  String get search => 'Поиск';

  @override
  String get searchShortcut => 'Поиск (Ctrl+F)';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get settings => 'Настройки';

  @override
  String get sync => 'Синхронизация';

  @override
  String get import => 'Импорт';

  @override
  String get lock => 'Блокировка';

  @override
  String get lockShortcut => 'Заблокировать (Ctrl+L)';

  @override
  String get addAccountShortcut => 'Добавить аккаунт (Ctrl+N)';

  @override
  String get lockNeedsPin => 'Блокировка доступна после установки PIN';

  @override
  String get moreActions => 'Ещё';

  @override
  String get edit => 'Изменить';

  @override
  String get shareAccount => 'Поделиться аккаунтом';

  @override
  String get showQrCode => 'Показать QR-код';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountBody => 'Это удалит секрет из хранилища.';

  @override
  String get shareQrBody =>
      'QR-код содержит секрет аккаунта. Любой, кто его отсканирует, сможет генерировать ваши коды.';

  @override
  String get pinToTop => 'Закрепить';

  @override
  String get unpin => 'Открепить';

  @override
  String get nextCode => 'Следующий код';

  @override
  String get confirmations => 'Подтверждения';

  @override
  String get approveSignIn => 'Одобрить вход';

  @override
  String get finishSteamSetup => 'Завершить настройку Steam';

  @override
  String get signInWithQr => 'Войти по QR';

  @override
  String get linkedWebsites => 'Связанные сайты';

  @override
  String get confirmPassphrase => 'Подтвердите парольную фразу';

  @override
  String get passphrase => 'Парольная фраза';

  @override
  String get retry => 'Повторить';

  @override
  String backupFailing(String error) {
    return 'Автоматические резервные копии не создаются. $error';
  }

  @override
  String browserDomainsBody(String domains) {
    return 'Связанный браузер может запрашивать код этого аккаунта на:  $domains';
  }

  @override
  String codeExpiresIn(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'код истекает через # секунды',
      many: 'код истекает через # секунд',
      few: 'код истекает через # секунды',
      one: 'код истекает через # секунду',
    );
    return '$_temp0';
  }

  @override
  String get on => 'Вкл';

  @override
  String get off => 'Выкл';

  @override
  String get chooseIcon => 'Выбрать значок';

  @override
  String get searchIcons => 'Поиск значков';

  @override
  String get iconAuto => 'Авто';

  @override
  String get iconLetter => 'Буква';

  @override
  String semanticsOptionCard(String title, String line) {
    return '$title. $line';
  }

  @override
  String durationSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# секунды',
      many: '# секунд',
      few: '# секунды',
      one: '# секунда',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# минуты',
      many: '# минут',
      few: '# минуты',
      one: '# минута',
    );
    return '$_temp0';
  }

  @override
  String get autoLockImmediately => 'Сразу';

  @override
  String get autoLockNever => 'Никогда';

  @override
  String get sortIssuer => 'Издатель';

  @override
  String get sortAccountName => 'Имя аккаунта';

  @override
  String get sortManual => 'Вручную';

  @override
  String get launcherCalculator => 'Калькулятор';

  @override
  String get launcherCalendar => 'Календарь';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get secDisplay => 'Экран';

  @override
  String get secSecurity => 'Безопасность';

  @override
  String get secBackup => 'Резервное копирование и импорт';

  @override
  String get secSync => 'Синхронизация';

  @override
  String get secBrowser => 'Расширение браузера';

  @override
  String get secAbout => 'О программе';

  @override
  String get appearanceTile => 'Внешний вид';

  @override
  String get appearanceSubtitle => 'Тема, акцент, шрифты и размеры';

  @override
  String get sortTile => 'Сортировка';

  @override
  String get hideCodesTile => 'Скрывать коды до нажатия';

  @override
  String get keepAwakeTile => 'Не гасить экран';

  @override
  String get vaultPassphrase => 'Парольная фраза хранилища';

  @override
  String get passphraseType => 'Тип парольной фразы';

  @override
  String get changePassphrase => 'Изменить парольную фразу';

  @override
  String get removePassphrase => 'Удалить парольную фразу';

  @override
  String get passphraseUpdated => 'Парольная фраза обновлена';

  @override
  String get passphraseRemoved => 'Парольная фраза удалена';

  @override
  String get currentPassphrase => 'Текущая парольная фраза';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get atLeast8 => 'Не менее 8 символов';

  @override
  String get pinDigits => 'От 4 до 12 цифр';

  @override
  String get pinWeakWarning =>
      'PIN может быстро угадать любой, кто скопирует файл хранилища. Пароль или аппаратный ключ намного надёжнее.';

  @override
  String get passwordsMismatch => 'Пароли не совпадают';

  @override
  String get entriesMismatch => 'Введённые данные не совпадают';

  @override
  String get confirmMismatch => 'Подтверждение не совпадает';

  @override
  String get repeat => 'Повторите';

  @override
  String get current => 'Текущий';

  @override
  String get autoLockTile => 'Автоблокировка';

  @override
  String get biometricUnlock => 'Биометрическая разблокировка';

  @override
  String get biometricSubtitle =>
      'Разблокировка по отпечатку или лицу. Ключ остаётся в Android Keystore';

  @override
  String get biometricStoreKey =>
      'Хранит ключ хранилища в защищённом хранилище';

  @override
  String get biometricHardwareConflict =>
      'Отключите аппаратный ключ перед использованием биометрии';

  @override
  String get noBiometrics => 'На этом устройстве нет биометрии';

  @override
  String get hardwareKeyEnroll => 'Зарегистрировать аппаратный ключ';

  @override
  String get hardwareKeyEnrolled => 'Аппаратный ключ зарегистрирован';

  @override
  String get hardwareKeyRemoved => 'Аппаратный ключ удалён';

  @override
  String get hardwareKeyRemove => 'Удалить аппаратный ключ';

  @override
  String get hardwareKeyReplace => 'Заменить аппаратный ключ';

  @override
  String get hardwareKeySubtitle =>
      'YubiKey HMAC-SHA1 в слоте 2, по USB или NFC, в дополнение к PIN или паролю';

  @override
  String get hardwareKeyTransport =>
      'USB в Linux и Android. NFC в Android и iOS';

  @override
  String get blockScreenshots => 'Блокировать скриншоты';

  @override
  String get blockScreenshotsAndroid =>
      'Android блокирует скриншоты и запись экрана';

  @override
  String get blockScreenshotsOther =>
      'Только Android. Другие платформы скрывают коды в переключателе приложений';

  @override
  String get clipboardTile => 'Очищать буфер обмена';

  @override
  String get clipboardSection => 'Буфер обмена';

  @override
  String get duressPin => 'PIN принуждения';

  @override
  String get duressPinSet => 'Установить PIN принуждения';

  @override
  String get duressPinChange => 'Изменить PIN принуждения';

  @override
  String get duressPinRemove => 'Удалить PIN принуждения';

  @override
  String get duressPinSaved => 'PIN принуждения сохранён';

  @override
  String get duressPinWipes => 'PIN принуждения стирает хранилище';

  @override
  String get duressScreen => 'Экран принуждения';

  @override
  String get duressKeepDisguise =>
      'Маскировка остаётся. Восстанавливайте только из резервной копии';

  @override
  String get disguiseTile => 'Маскировка';

  @override
  String get disguiseSubtitle => 'Открывает маскировку и не показывает коды';

  @override
  String get launcherIcon => 'Значок приложения';

  @override
  String launcherAppliedNote(String label) {
    return '$label. Главный экран может обновиться не сразу';
  }

  @override
  String get needsPinFirst => 'Сначала установите PIN или пароль';

  @override
  String get lockTile => 'Блокировка';

  @override
  String get processSandbox => 'Изоляция процессов';

  @override
  String get autoBackups => 'Автоматические копии';

  @override
  String get backupCopyNote =>
      'Копии зашифрованного хранилища, защищённые вашей парольной фразой';

  @override
  String get backupNoPassphraseNote =>
      'Резервные копии копируют зашифрованное хранилище, поэтому их можно прочитать только с парольной фразой. У этого хранилища её нет.';

  @override
  String get backupNeedFolder =>
      'Автоматическим копиям нужна папка, в которую приложение может писать. На этой платформе используйте экспорт.';

  @override
  String get backupNow => 'Создать копию сейчас';

  @override
  String get backupSaved => 'Резервная копия сохранена';

  @override
  String get backupVerified => 'Резервная копия записана и проверена';

  @override
  String get backupFolderHint =>
      'Из-за изоляции выберите папку в «Документах», «Загрузках» или на рабочем столе';

  @override
  String get folderBad => 'Не удалось использовать эту папку';

  @override
  String get folderTile => 'Папка';

  @override
  String get frequencyTile => 'Частота';

  @override
  String get freqAfterChange => 'После каждого изменения';

  @override
  String get freqDaily => 'Ежедневно';

  @override
  String get freqWeekly => 'Еженедельно';

  @override
  String get backupsToKeep => 'Хранить копий';

  @override
  String get lastBackup => 'Последняя копия';

  @override
  String lastBackupNamed(String name, String size) {
    return '$name, $size';
  }

  @override
  String get noBackupYet => 'Копий пока не записано';

  @override
  String get notChosen => 'Не выбрано';

  @override
  String get exportEncrypted => 'Экспортировать зашифрованную копию';

  @override
  String get exportSeed => 'Экспортировать файл seed';

  @override
  String get seedSavedNote => 'Файл seed сохранён. Он не зашифрован';

  @override
  String get exportCancelled => 'Экспорт отменён';

  @override
  String get confirmExportTitle => 'Подтвердите экспорт';

  @override
  String get confirmEraseTitle => 'Подтвердите удаление';

  @override
  String get confirmWipeTitle => 'Подтвердите уничтожение';

  @override
  String get typeExport => 'Введите EXPORT';

  @override
  String get typeErase => 'Введите ERASE';

  @override
  String get typeWipe => 'Введите WIPE';

  @override
  String get wipeNotEnabled => 'Уничтожение не было включено';

  @override
  String get notEncryptedConfirm =>
      'Не зашифровано. Подтвердите перед сохранением';

  @override
  String get eraseVault => 'Удалить хранилище';

  @override
  String get eraseVaultSubtitle =>
      'Удаляет все аккаунты и снова показывает настройку';

  @override
  String get eraseConfirmBody =>
      'Это удалит все аккаунты на этом устройстве. Уже сохранённые копии не удаляются. Отменить нельзя.';

  @override
  String get erase => 'Удалить';

  @override
  String get importTile => 'Импорт';

  @override
  String get syncOff => 'Выкл. Свяжите устройства в локальной сети';

  @override
  String get syncOn => 'Вкл. Устройства связываются в вашей локальной сети';

  @override
  String get bridgeTile => 'Мост браузера';

  @override
  String get bridgeOff =>
      'Выкл. Разрешите связанному браузеру запрашивать коды';

  @override
  String get bridgeOn =>
      'Вкл. Связанные браузеры могут запрашивать коды для связанных сайтов';

  @override
  String get steamAlerts => 'Оповещения о подтверждениях Steam';

  @override
  String get steamAlertsSubtitle =>
      'Оповещает, пока хранилище разблокировано. Проверки прекращаются при блокировке.';

  @override
  String get needsAttention => 'Требует внимания';

  @override
  String get checking => 'Проверка';

  @override
  String get livePreviewNote => 'Живой предпросмотр, применяется везде';

  @override
  String aboutVersion(String version) {
    return 'Версия $version. Apache License 2.0. Коды генерируются на устройстве.';
  }

  @override
  String get noneSet => 'Не задано';

  @override
  String get notAvailableBrowser => 'Недоступно в браузере';

  @override
  String sizeBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# байта',
      many: '# байт',
      few: '# байта',
      one: '# байт',
    );
    return '$_temp0';
  }

  @override
  String sizeKilobytes(String size) {
    return '$size КБ';
  }

  @override
  String get enrollHardwareKeyTitle => 'Регистрация аппаратного ключа';

  @override
  String get whileAppOpen => 'Пока Sigilbox открыт';

  @override
  String get themeSigilDark => 'Sigil тёмная';

  @override
  String get themeAmoled => 'Чёрная AMOLED';

  @override
  String get themePaperLight => 'Бумажная светлая';

  @override
  String get themeDusk => 'Сумерки';

  @override
  String get themeContrast => 'Высокий контраст';

  @override
  String get themeSystem => 'Системная';

  @override
  String get accentCopper => 'Медь';

  @override
  String get accentAmber => 'Янтарь';

  @override
  String get accentRose => 'Роза';

  @override
  String get accentViolet => 'Фиалка';

  @override
  String get accentIndigo => 'Индиго';

  @override
  String get accentAzure => 'Лазурь';

  @override
  String get accentTeal => 'Бирюза';

  @override
  String get accentGreen => 'Зелёный';

  @override
  String get accentLime => 'Лайм';

  @override
  String get accentGraphite => 'Графит';

  @override
  String get accentCustom => 'Свой';

  @override
  String get fontSameAsInterface => 'Как в интерфейсе';

  @override
  String get densityCompact => 'Компактная';

  @override
  String get densityComfortable => 'Удобная';

  @override
  String get densitySpacious => 'Просторная';

  @override
  String get sizeSmall => 'Маленький';

  @override
  String get sizeMedium => 'Средний';

  @override
  String get sizeLarge => 'Большой';

  @override
  String get sizeXlarge => 'Очень большой';

  @override
  String get cornerSharp => 'Острые';

  @override
  String get cornerRounded => 'Скруглённые';

  @override
  String get cornerRound => 'Круглые';

  @override
  String get motionSystem => 'Системные';

  @override
  String get motionReduce => 'Уменьшить';

  @override
  String get motionFull => 'Полные';

  @override
  String get appearancePreview => 'Предпросмотр';

  @override
  String get appearancePreviewNote =>
      'Ваши коды и настройки используют эти цвета и шрифты везде, включая экран блокировки.';

  @override
  String get accentAdjusted => 'Скорректировано для читаемости';

  @override
  String get themeSection => 'Тема';

  @override
  String get accentSection => 'Акцент';

  @override
  String get interfaceFont => 'Шрифт интерфейса';

  @override
  String get codeFontTile => 'Шрифт кодов';

  @override
  String textSize(int percent) {
    return 'Размер текста $percent%';
  }

  @override
  String get reset => 'Сбросить';

  @override
  String get densityTile => 'Плотность';

  @override
  String get codeSizeTile => 'Размер кода';

  @override
  String get cornersTile => 'Углы';

  @override
  String get motionTile => 'Анимации';

  @override
  String get countdownRings => 'Кольца отсчёта';

  @override
  String get resetAppearance => 'Сбросить внешний вид';

  @override
  String get resetAppearanceBody =>
      'Тема, акцент, шрифты, размеры и плотность вернутся к значениям по умолчанию.';

  @override
  String themeSwatchSemantics(String name) {
    return 'Тема $name';
  }

  @override
  String get formAccount => 'Аккаунт';

  @override
  String get formAddWebsite => 'Добавить сайт';

  @override
  String get formAlgorithm => 'Алгоритм';

  @override
  String get formAlreadyListed => 'Уже в списке';

  @override
  String get formMaxWebsites => 'Не более 5 сайтов на аккаунт';

  @override
  String get formCounter => 'Счётчик';

  @override
  String get formDeviceId => 'ID устройства';

  @override
  String get formDigits => 'Цифры';

  @override
  String get formEditTitle => 'Изменить аккаунт';

  @override
  String get formGroup => 'Группа';

  @override
  String get formWebsitesHint =>
      'Имена хостов, которые может использовать связанный браузер, например example.com';

  @override
  String get formIdentitySecret => 'Секрет идентификации';

  @override
  String get formIssuer => 'Издатель';

  @override
  String get formDeviceIdHint => 'Выглядит как android: с последующим UUID';

  @override
  String get formIconHint => 'Выбирается по имени, или выберите букву';

  @override
  String get formNeededForConfirmations => 'Нужно для подтверждений';

  @override
  String get formNote => 'Заметка';

  @override
  String get formPeriod => 'Период';

  @override
  String get formRevocationCode => 'Код отзыва';

  @override
  String get formSecret => 'Секрет';

  @override
  String get formSharedSecret => 'Общий секрет';

  @override
  String get formSteamId => 'Steam ID';

  @override
  String get formInvalidHost => 'Это недопустимое имя хоста';

  @override
  String get formType => 'Тип';

  @override
  String get formWebsites => 'Сайты';

  @override
  String formAutoService(String service) {
    return 'Авто, $service';
  }

  @override
  String get formAutoLetter => 'Авто, буква';

  @override
  String get iconLetterShort => 'Буква';

  @override
  String get hexColor => 'Цвет в hex';

  @override
  String get hexColorHint => 'Используйте шесть hex-цифр, например d7a15e';

  @override
  String get useThisColor => 'Использовать этот цвет';

  @override
  String get lightness => 'Светлота';

  @override
  String accentSemantics(String label) {
    return 'Акцент $label';
  }

  @override
  String get vaultFileUnreadable => 'Не удалось прочитать файл хранилища';

  @override
  String get passphraseRequiredBrowser =>
      'В браузере требуется парольная фраза';

  @override
  String get vaultCreateFailed => 'Не удалось создать хранилище';

  @override
  String get fileOpenFailed => 'Не удалось открыть этот файл';

  @override
  String get fileSaveFailed => 'Не удалось сохранить файл';

  @override
  String get unlockFirst => 'Сначала разблокируйте хранилище';

  @override
  String get setPinOrPasswordFirst => 'Сначала установите PIN или пароль';

  @override
  String get deviceNoHardwareKey =>
      'Это устройство не может работать с аппаратным ключом';

  @override
  String get touchCurrentHardwareKey => 'Коснитесь текущего аппаратного ключа';

  @override
  String get noHardwareEnrolled => 'Аппаратный ключ не зарегистрирован';

  @override
  String get typeEraseConfirm => 'Введите ERASE для подтверждения';

  @override
  String get vaultMissing => 'Хранилище отсутствует';

  @override
  String get currentPassphraseMismatch =>
      'Текущая парольная фраза не совпадает';

  @override
  String get browserVaultNeedsPassphrase =>
      'Браузерному хранилищу нужна парольная фраза';

  @override
  String get noPassphraseSet => 'Парольная фраза не установлена';

  @override
  String get removeHardwareFirst => 'Сначала удалите аппаратный ключ';

  @override
  String get setVaultPinFirst => 'Сначала установите PIN хранилища';

  @override
  String get duressPinLength =>
      'PIN принуждения должен содержать от 4 до 12 цифр';

  @override
  String get duressPinDifferent => 'Выберите PIN, отличный от PIN хранилища';

  @override
  String get duressPinAlreadySet => 'Этот PIN принуждения уже установлен';

  @override
  String get setPinBeforeDisguise =>
      'Установите PIN перед маскировкой приложения';

  @override
  String get calculatorNeedsNumericPin =>
      'Маскировка под калькулятор требует цифровой PIN';

  @override
  String get passwordLengthError =>
      'Пароль должен содержать от 8 до 128 символов';

  @override
  String get saveFailedKeepsMemory =>
      'Не удалось сохранить изменения. Они остаются в памяти, пока хранилище нельзя записать. Повторите или экспортируйте резервную копию.';

  @override
  String get steamConfirmationTitle => 'Подтверждение Steam';

  @override
  String get browserApprovalAlert => 'Связанный браузер запрашивает одобрение';

  @override
  String steamConfirmationWaiting(String who) {
    return 'Подтверждение ожидает для $who.';
  }

  @override
  String steamConfirmationsWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# подтверждения Steam ожидают.',
      many: '# подтверждений Steam ожидают.',
      few: '# подтверждения Steam ожидают.',
      one: '# подтверждение Steam ожидает.',
    );
    return '$_temp0';
  }

  @override
  String get vaultKeyMissing =>
      'Ключ хранилища отсутствует. Импортируйте резервную копию для восстановления';

  @override
  String get vaultUnreadableRestore =>
      'Не удалось прочитать файл хранилища. Импортируйте резервную копию для восстановления.';

  @override
  String get backupErrorFolderMissing => 'Папка резервных копий отсутствует';

  @override
  String get backupErrorPermission =>
      'Приложение потеряло разрешение на запись в папку копий';

  @override
  String get backupErrorVerify =>
      'Не удалось проверить резервную копию после записи';

  @override
  String get backupErrorWrite => 'Не удалось записать резервную копию';

  @override
  String get importTooMany => 'В этом файле слишком много аккаунтов';

  @override
  String get importUnreadable => 'Не удалось прочитать этот файл';

  @override
  String get importFileTooLarge => 'Этот файл слишком большой';

  @override
  String get importNeedsHardwareKey =>
      'Эта копия требует аппаратный ключ, с которым была записана';

  @override
  String get importWrongPassword => 'Этот пароль не открыл резервную копию';

  @override
  String get importFileEmpty => 'Этот файл пуст';

  @override
  String get importImageTooLarge => 'Это изображение слишком большое';

  @override
  String get importNoQr => 'На этом изображении не найден QR-код';

  @override
  String get importQrNotAccount => 'Этот QR-код не является ссылкой аккаунта';

  @override
  String get importBackupNoAccounts => 'В резервной копии нет аккаунтов';

  @override
  String get importFormatUnsupported => 'Этот формат файла не поддерживается';

  @override
  String get importNoLinks => 'Ссылки аккаунтов не найдены';

  @override
  String get importNoAccounts => 'Аккаунты не найдены';

  @override
  String get importMigrationNoData => 'В ссылке миграции нет данных';

  @override
  String get importNotOtpauth => 'Эта ссылка не является ссылкой otpauth';

  @override
  String get importNoSecret => 'В ссылке нет секрета';

  @override
  String get importMigrationNoAccounts => 'В ссылке миграции нет аккаунтов';

  @override
  String get importMigrationNoSecret => 'В записи миграции нет секрета';

  @override
  String get importAegisIncomplete => 'Этот файл Aegis неполный';

  @override
  String get importAegisNoSlot => 'В этом файле Aegis нет слота пароля';

  @override
  String get importAegisUnsupported =>
      'Этот файл Aegis использует неподдерживаемые параметры';

  @override
  String get importAegisNoAccounts => 'В этом файле Aegis нет аккаунтов';

  @override
  String get importTwofasIncomplete => 'Этот файл 2FAS неполный';

  @override
  String get importTwofasNoAccounts => 'В этом файле 2FAS нет аккаунтов';

  @override
  String get importBitwardenLocked =>
      'Этот экспорт Bitwarden привязан к своему аккаунту. Вместо этого экспортируйте файл с паролем';

  @override
  String get importBitwardenUnsupported =>
      'Этот файл Bitwarden использует неподдерживаемые параметры';

  @override
  String get importBitwardenUnknownKdf =>
      'Этот файл Bitwarden использует неизвестное вычисление ключа';

  @override
  String get importBitwardenIncomplete => 'Этот файл Bitwarden неполный';

  @override
  String get importBitwardenNoCodes =>
      'В этом файле Bitwarden нет аккаунтов с кодами';

  @override
  String get importBitwardenEncType =>
      'Этот файл Bitwarden использует неподдерживаемый тип шифрования';

  @override
  String get importTruncated => 'Этот файл обрезан';

  @override
  String get importProtonNoAccounts => 'В этой копии Proton нет аккаунтов';

  @override
  String get importProtonIncomplete => 'Эта копия Proton неполная';

  @override
  String get importProtonVersion => 'Эта версия копии Proton не поддерживается';

  @override
  String get importLinkSkipped =>
      'Пропущена ссылка, которую не удалось прочитать';

  @override
  String get importFmtSigilbox => 'Резервные копии и файлы seed Sigilbox';

  @override
  String get importFmtAegis => 'Aegis, открытый и зашифрованный';

  @override
  String get importFmtAndotp => 'andOTP, открытый и зашифрованный';

  @override
  String get importFmtTwofas => '2FAS, открытый и зашифрованный';

  @override
  String get importFmtStratum =>
      'Stratum (Authenticator Pro), открытый и зашифрованный';

  @override
  String get importFmtProton =>
      'Proton Authenticator, открытый и зашифрованный';

  @override
  String get importFmtBitwarden => 'Bitwarden JSON, открытый и с паролем';

  @override
  String get importFmtFreeotp => 'FreeOTP+ JSON';

  @override
  String get importFmtRaivo => 'Raivo JSON';

  @override
  String get importFmtGoogle => 'Ссылки миграции Google Authenticator';

  @override
  String get importFmtSteam => 'maFiles Steam';

  @override
  String get importFmtOtpauth =>
      'Ссылки otpauth и списки в простом тексте (ente Auth, WinAuth и другие)';

  @override
  String get importFmtQr =>
      'Изображения QR-кодов (скриншоты и фото кодов настройки)';

  @override
  String get stfIfSteamAskedYouTo =>
      'Если Steam попросил одобрить этот вход, одобрите в приложении Steam. Sigilbox ждёт здесь, пока Steam ответит.';

  @override
  String get stfSteamGuardNowLivesIn =>
      'Steam Guard теперь в Sigilbox. Прежний аутентификатор перестанет генерировать коды. Храните код отзыва в другом месте.';

  @override
  String get stfRevocationCode => 'Код отзыва';

  @override
  String get stfRevocationCodeCopied => 'Код отзыва скопирован';

  @override
  String get stcConfirmations => 'Подтверждения';

  @override
  String get stcSteamStillNeedsTheSms =>
      'Steam по-прежнему нужен SMS-код для завершения этого аутентификатора. Код отзыва на экране настройки.';

  @override
  String get stcFinishSetup => 'Завершить настройку';

  @override
  String get stcSetUpSteamGuard => 'Настроить Steam Guard';

  @override
  String get stcSignIn => 'Войти';

  @override
  String get stcSignInAgain => 'Войти снова';

  @override
  String get stcAllow => 'Разрешить';

  @override
  String get stcDeny => 'Отклонить';

  @override
  String get stcThatAccountIsNoLonger =>
      'Этого аккаунта больше нет в хранилище';

  @override
  String get stcTheBrowserCannotCallSteam =>
      'Браузер не может связаться со Steam. Откройте Sigilbox на телефоне или компьютере, чтобы разрешить или отклонить подтверждения. Коды продолжают работать здесь.';

  @override
  String get stcNothingIsWaiting => 'Ничего не ожидает.';

  @override
  String get stcRefresh => 'Обновить';

  @override
  String get stqApproveASignIn => 'Одобрить вход';

  @override
  String get stqScanQr => 'Сканировать QR';

  @override
  String get stqLookUpSignIn => 'Найти вход';

  @override
  String get stqApproveAnother => 'Одобрить другой';

  @override
  String get stqTheBrowserCannotCallSteam =>
      'Браузер не может связаться со Steam. Откройте Sigilbox на телефоне или компьютере, чтобы одобрить вход по QR. Коды продолжают работать здесь.';

  @override
  String get stqThisNetworkHasSignedIn => 'С этой сети уже входили раньше.';

  @override
  String stcAllowOrDenyFor(String account) {
    return 'Разрешите или отклоните то, что Steam ожидает для $account.';
  }

  @override
  String stqScanQrHint(String account) {
    return 'Отсканируйте QR-код, который Steam показывает на другом устройстве. Это выполнит вход $account там. Проверьте место перед разрешением.';
  }

  @override
  String stqSignInOnceHint(String account) {
    return 'Войдите один раз, чтобы Sigilbox мог одобрять вход по QR для $account. Пароль отправляется в Steam и не сохраняется.';
  }

  @override
  String get synScanTheQrCode => 'Отсканируйте QR-код';

  @override
  String get synPair => 'Связать';

  @override
  String get synSyncNow => 'Синхронизировать';

  @override
  String get synNameForExampleHome => 'Имя, например Дом';

  @override
  String get synPairedTheFirstSyncIs => 'Связано. Первая синхронизация идёт.';

  @override
  String get synApply => 'Применить';

  @override
  String get synNoPairedDevicesYet => 'Связанных устройств пока нет';

  @override
  String get synTurnsOffSyncAndRemoves =>
      'Отключает синхронизацию и удаляет все связи';

  @override
  String get synNumbersMatch => 'Числа совпадают';

  @override
  String get synShownToDevicesYouPair =>
      'Показывается устройствам, которые вы связываете';

  @override
  String get synItWillNeedToPair =>
      'Его нужно будет связать заново перед синхронизацией.';

  @override
  String get synForgetDevice => 'Забыть устройство?';

  @override
  String get synSyncCopiesYourWholeVault =>
      'Синхронизация копирует всё ваше хранилище, включая токены входа Steam, на связанные устройства. Сквозное шифрование в вашей локальной сети. Без серверов и облака. Работает только пока приложение открыто и хранилище разблокировано.';

  @override
  String get synAutoSync => 'Автосинхронизация';

  @override
  String get synYourWholeVaultIncludingSteam =>
      'Всё ваше хранилище, включая токены входа Steam, отправится на связанные устройства. Сквозное шифрование в локальной сети. Без серверов и облака.';

  @override
  String get synSyncIsNotAvailableIn =>
      'Синхронизация недоступна в браузере. Используйте приложение для Android, Linux или компьютера.';

  @override
  String get synDoesThisNumberMatchOn =>
      'Это число совпадает на обоих устройствах?';

  @override
  String get synSync => 'Синхронизация';

  @override
  String get synWhileAPairedDeviceIs => 'Пока связанное устройство доступно';

  @override
  String get synRemove => 'Удалить';

  @override
  String get synShowCodeOnThisDevice => 'Показать код на этом устройстве';

  @override
  String get synTurnOnSync => 'Включить синхронизацию?';

  @override
  String get synIgnore => 'Игнорировать';

  @override
  String get synConnectByAddress => 'Подключиться по адресу';

  @override
  String get synTurnOffSync => 'Отключить синхронизацию';

  @override
  String get synShowACodeOrEnter => 'Покажите код или введите его';

  @override
  String get synTrustThisNetwork => 'Доверять этой сети';

  @override
  String get synForgetAllDevices => 'Забыть все устройства';

  @override
  String get synApplyDeletions => 'Применить удаления?';

  @override
  String get synNameOrLeaveEmptyTo => 'Имя, или оставьте пустым';

  @override
  String get synEnterACode => 'Введите код';

  @override
  String get synForget => 'Забыть';

  @override
  String get synTurnOn => 'Включить';

  @override
  String get synPairADevice => 'Связать устройство';

  @override
  String get synPairedDevicesAreKept => 'Связанные устройства сохраняются';

  @override
  String get brsForget => 'Забыть';

  @override
  String get brsDoesThisNumberMatchIn =>
      'Это число совпадает с числом в расширении?';

  @override
  String get brsPairedTheBrowserCanNow =>
      'Связано. Браузер теперь может запрашивать коды.';

  @override
  String get brsSixWordsOrAQr =>
      'Шесть слов или QR-код, действительны один раз';

  @override
  String get brsRelayAddress => 'Адрес ретранслятора';

  @override
  String get brsBrowsersOnThisDeviceReach =>
      'Браузеры на этом устройстве подключаются к приложению через 127.0.0.1';

  @override
  String get brsOnlyTheCurrentCodeIs =>
      'Отправляется только текущий код, внутри зашифрованного канала. Секрет никогда не покидает хранилище.';

  @override
  String get brsPort => 'Порт';

  @override
  String get brsThisHostNameIsShown =>
      'Это имя хоста показано как punycode, потому что оно содержит символы, похожие на другие буквы. Проверяйте внимательно.';

  @override
  String get brsTheBrowserBridgeNeedsA =>
      'Мосту браузера нужен локальный сервер, который веб-версия не может запустить. Используйте приложение для компьютера или телефона.';

  @override
  String get brsNothingYetRequestsShowHere =>
      'Пока ничего. Запросы появляются здесь, пока приложение работает.';

  @override
  String get brsBrowserBridge => 'Мост браузера';

  @override
  String get brsLocal => 'Локальный';

  @override
  String get brsNoBrowsersPairedYet => 'Связанных браузеров пока нет';

  @override
  String get brsDecline => 'Отклонить';

  @override
  String get brsRelay => 'Ретранслятор';

  @override
  String get brsPairingDidNotFinishTry =>
      'Связывание не завершилось. Повторите.';

  @override
  String get brsBrowserExtension => 'Расширение браузера';

  @override
  String get brsBrowsersOnYourTrustedSync =>
      'Браузеры в ваших доверенных сетях синхронизации могут подключаться к приложению. Никогда через мобильные данные или VPN';

  @override
  String get brsPairABrowser => 'Связать браузер';

  @override
  String get brsTrustedNetworks => 'Доверенные сети';

  @override
  String get synTurnOnSyncAction => 'Включить синхронизацию';

  @override
  String get steamAccountInvalid => 'Имя аккаунта недопустимо';

  @override
  String get steamPasswordInvalid => 'Пароль недопустим';

  @override
  String get steamGuardCodeInvalid => 'Код Steam Guard недопустим';

  @override
  String get steamDeviceIdInvalid => 'ID устройства недопустим';

  @override
  String get steamSmsCodeInvalid => 'SMS-код недопустим';

  @override
  String get steamSmsRejected => 'Этот SMS-код не принят';

  @override
  String get steamActivateFailed => 'Steam не активировал аутентификатор';

  @override
  String get steamTimeMissing => 'Steam не вернул время';

  @override
  String get steamQrNotSignin => 'Этот QR-код не является входом Steam.';

  @override
  String get steamSigninRejected => 'Steam не принял этот вход.';

  @override
  String get steamConfirmationInvalid => 'Подтверждение недопустимо';

  @override
  String get steamSigninNotStarted => 'Вход не начался';

  @override
  String get steamSharedSecretMissing => 'Общий секрет отсутствует';

  @override
  String get steamIdInvalid => 'Steam ID недопустим';

  @override
  String get steamIdentitySecretMissing => 'Секрет идентификации отсутствует';

  @override
  String get steamTimeInvalid => 'Время недопустимо';

  @override
  String get steamSessionMissing => 'Сессия Steam отсутствует';

  @override
  String get steamKeyRejected => 'Steam отклонил ключ входа';

  @override
  String get steamPasswordTooLong => 'Пароль слишком длинный';

  @override
  String get steamEncryptionFailed => 'Шифрование пароля не удалось';

  @override
  String get steamRefreshFailed => 'Steam не обновил сессию';

  @override
  String get steamQrRejected => 'Steam отклонил этот QR входа.';

  @override
  String get steamResponseRejected => 'Ответ Steam отклонён';

  @override
  String get steamAuthResponseRejected =>
      'Ответ аутентификатора Steam отклонён';

  @override
  String get steamSigninAgain =>
      'Войдите снова, чтобы загрузить подтверждения.';

  @override
  String get steamSigninUnfinished => 'Steam не завершил вход';

  @override
  String get steamUnreachable => 'Не удалось связаться со Steam';

  @override
  String steamRequestRejected(String detail) {
    return 'Steam отклонил запрос ($detail)';
  }

  @override
  String get steamAlreadyHasAuth =>
      'У этого аккаунта уже есть аутентификатор Steam. Удалите его или завершите его SMS-код и повторите.';

  @override
  String get steamAskedAgain =>
      'Steam снова запросил код аутентификатора. Повторите SMS-код.';

  @override
  String get steamDidNotAdd =>
      'Steam не добавил аутентификатор. Удалите старый или завершите его SMS-код и повторите.';

  @override
  String get steamSigninUnfinishedApprove =>
      'Steam не завершил вход. Одобрите в приложении Steam или повторите.';

  @override
  String get steamNoConfirmations =>
      'Steam не вернул подтверждения. Войдите снова.';

  @override
  String get steamRateLimitSetup =>
      'Steam ограничивает настройку аутентификатора. Подождите и повторите.';

  @override
  String get steamRateLimitApproval =>
      'Steam ограничивает одобрение входов. Подождите и повторите.';

  @override
  String get steamQrExpired =>
      'QR входа истёк. Обновите его на другом устройстве и отсканируйте снова.';

  @override
  String get steamSessionExpiredSms =>
      'Сессия Steam истекла. Войдите снова, затем завершите SMS-код.';

  @override
  String get steamSessionExpiredQr =>
      'Сессия Steam истекла. Войдите снова, затем отсканируйте QR-код.';

  @override
  String get steamRequestUnfinished => 'Steam не смог завершить этот запрос';

  @override
  String get steamAuthRejected => 'Steam отклонил запрос аутентификатора';

  @override
  String get steamCodeMismatch => 'Код аутентификатора не совпал. Повторите.';

  @override
  String get steamAllowFailed => 'Steam не смог разрешить подтверждение';

  @override
  String get steamDenyFailed => 'Steam не смог отклонить подтверждение';

  @override
  String get steamSigninRejectedGeneric => 'Steam отклонил вход';

  @override
  String get steamAddressRejected => 'Адрес Steam отклонён';

  @override
  String get steamRedirectRejected => 'Steam перенаправил за пределы запроса';

  @override
  String get steamNativeOnly =>
      'Регистрация Steam, подтверждения и вход по QR работают в приложениях для телефона и компьютера';

  @override
  String steamServerMessage(String detail) {
    return '$detail';
  }

  @override
  String get steamResponseTooLarge => 'Ответ Steam слишком большой';

  @override
  String get steamUnreachableGeneric => 'Не удалось связаться со Steam';

  @override
  String get steamAccountGone => 'Этого аккаунта Steam больше нет в хранилище';

  @override
  String get syncErrNotEnabled => 'Синхронизация выключена';

  @override
  String get syncErrLocked => 'Разблокируйте хранилище для синхронизации';

  @override
  String get syncErrNoNetwork => 'Нет доступной сети';

  @override
  String get syncErrNetworkNotAllowed =>
      'Эта сеть не доверена для синхронизации';

  @override
  String get syncErrPeerNotFound => 'Другое устройство не найдено';

  @override
  String get syncErrPeerUnreachable =>
      'Не удалось подключиться к другому устройству';

  @override
  String get syncErrAuthFailed => 'Не удалось проверить другое устройство';

  @override
  String get syncErrVersionMismatch =>
      'На другом устройстве несовместимая версия';

  @override
  String get syncErrTimeout => 'Время синхронизации истекло';

  @override
  String get syncErrTooLarge => 'Данные синхронизации слишком большие';

  @override
  String get syncErrMergeNeedsConfirm =>
      'Синхронизация хочет удалить много аккаунтов';

  @override
  String get syncErrPairingExpired => 'Код связывания истёк';

  @override
  String get syncErrPairingFailed => 'Код связывания не совпадает';

  @override
  String get syncErrCancelled => 'Синхронизация отменена';

  @override
  String get syncErrInternal => 'Синхронизация не удалась';

  @override
  String get syncHintNetworkNotAllowed =>
      'Доверьте эту сеть ниже или подключитесь к доверенной';

  @override
  String get syncHintNoNetwork => 'Подключитесь к сети wifi или ethernet';

  @override
  String get syncPaused => 'Приостановлено';

  @override
  String get syncFailed => 'Синхронизация не удалась';

  @override
  String syncLastSync(String time) {
    return 'Последняя синхронизация: $time';
  }

  @override
  String get syncNoSyncYet => 'Ещё не синхронизировано';

  @override
  String get comfortAsk => 'Спрашивать каждый раз';

  @override
  String get comfortActive => 'Только пока Sigilbox открыт и активен';

  @override
  String get comfortUnlocked => 'Пока хранилище разблокировано';

  @override
  String get comfortAskSub =>
      'Каждый запрос кода показывает здесь запрос одобрения';

  @override
  String get comfortActiveSub =>
      'Связанным сайтам отвечают автоматически, пока приложение на переднем плане';

  @override
  String get comfortUnlockedSub =>
      'Связанным сайтам отвечают даже в фоне. Используйте только для браузера, которому полностью доверяете';

  @override
  String get brAuditCodeServed => 'код выдан';

  @override
  String get brAuditLinkDenied => 'связь отклонена';

  @override
  String get brAuditLinked => 'связано';

  @override
  String get brAuditDeniedLocked => 'отклонено, хранилище заблокировано';

  @override
  String get brAuditDeniedDeclined => 'отклонено, отказано';

  @override
  String get brAuditDeniedInactive => 'отклонено, неактивно';

  @override
  String get brAuditDeniedUnlinked => 'отклонено, сайт не связан';

  @override
  String get brAuditDeniedRate => 'отклонено, ограничение частоты';

  @override
  String get brAuditDeniedUnsupported => 'отклонено, не поддерживается';

  @override
  String wordNumber(int n) {
    return 'слово $n';
  }

  @override
  String pairingWith(String name) {
    return 'с $name';
  }

  @override
  String promptAccount(String label) {
    return 'Аккаунт: $label';
  }

  @override
  String brWantsLink(String browser) {
    return '$browser хочет связать этот аккаунт с:';
  }

  @override
  String brAsksCode(String browser) {
    return '$browser запрашивает текущий код для использования на:';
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
    return 'Порт $port недоступен на этом устройстве';
  }

  @override
  String get brLanBindFailed => 'LAN-слушатель не смог привязаться в этой сети';

  @override
  String get disguiseSearchEvents => 'Поиск событий';

  @override
  String get stfAccountNameLabel => 'Имя аккаунта';

  @override
  String get synDeviceName => 'Имя устройства';

  @override
  String get synTrustNetworkAutoSync =>
      'Доверять этой сети для автосинхронизации?';

  @override
  String get brTurnOnBridge => 'Включить мост браузера?';

  @override
  String get brRelayAddress => 'Адрес ретранслятора';

  @override
  String get brPairedBrowsers => 'Связанные браузеры';

  @override
  String get brRecentRequests => 'Недавние запросы';

  @override
  String syncLastSyncFull(String time, String details) {
    return 'Последняя синхронизация: $time$details';
  }

  @override
  String synMergeAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'добавлено: #',
      many: 'добавлено: #',
      few: 'добавлено: #',
      one: 'добавлен: #',
    );
    return '$_temp0';
  }

  @override
  String synMergeUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'обновлено: #',
      many: 'обновлено: #',
      few: 'обновлено: #',
      one: 'обновлён: #',
    );
    return '$_temp0';
  }

  @override
  String synMergeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'удалено: #',
      many: 'удалено: #',
      few: 'удалено: #',
      one: 'удалён: #',
    );
    return '$_temp0';
  }

  @override
  String get synNoChanges => 'Нет изменений';

  @override
  String get synJustNow => 'Только что';

  @override
  String synMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# мин назад',
      many: '# мин назад',
      few: '# мин назад',
      one: '# мин назад',
    );
    return '$_temp0';
  }

  @override
  String synHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ч назад',
      many: '# ч назад',
      few: '# ч назад',
      one: '# ч назад',
    );
    return '$_temp0';
  }

  @override
  String synDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# дн назад',
      many: '# дн назад',
      few: '# дн назад',
      one: '# дн назад',
    );
    return '$_temp0';
  }

  @override
  String synDeletedAccountsApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Другое устройство удалило # аккаунта. Применить те же удаления здесь или проигнорировать их.',
      many: 'Другое устройство удалило # аккаунтов. Применить те же удаления здесь или проигнорировать их.',
      few: 'Другое устройство удалило # аккаунта. Применить те же удаления здесь или проигнорировать их.',
      one: 'Другое устройство удалило # аккаунт. Применить те же удаления здесь или проигнорировать их.',
    );
    return '$_temp0';
  }

  @override
  String get synPairedDevicesHeader => 'Сопряжённые устройства';

  @override
  String get synAllowedNetworks => 'Разрешённые сети';

  @override
  String get synNetworkAlreadyTrusted => 'Эта сеть уже доверенная';

  @override
  String get synAutoSyncOnlyTrusted =>
      'Автосинхронизация работает только в доверенных сетях';

  @override
  String get synOnlyWifiEthernet =>
      'Доступно только в wifi или ethernet, никогда в сотовой сети или VPN';

  @override
  String get synNetworkFallback => 'Сеть';

  @override
  String get synCurrentNetwork => 'Текущая сеть';

  @override
  String get synTrusted => 'Доверенная';

  @override
  String get synTurnOffHeader => 'Выключить';

  @override
  String get synReady => 'Готово';

  @override
  String get synLookingForOther => 'Поиск другого устройства';

  @override
  String get synSyncingState => 'Синхронизация';

  @override
  String get synOnTrustedNetwork => 'В доверенной сети';

  @override
  String get synPairingWorksNoTrust =>
      'Сопряжение работает в этой сети. Автосинхронизации нужно доверие.';

  @override
  String get synBothDevicesOpen =>
      'Оба устройства должны быть открыты, разблокированы и в одной сети';

  @override
  String get synRemoveTrustedNetworkQ => 'Убрать доверенную сеть?';

  @override
  String get synAutoSyncNoLongerRuns =>
      'Автосинхронизация больше не будет работать в этой сети.';

  @override
  String get synForgetAllDevicesQ => 'Забыть все устройства?';

  @override
  String get synTurnOffSyncQ => 'Выключить синхронизацию?';

  @override
  String get synEveryPairingRemoved =>
      'Все сопряжения удаляются. Устройствам нужно будет сопрягаться заново.';

  @override
  String get synSyncStopsPairingsKept =>
      'Синхронизация останавливается. Сопряжения сохраняются на следующий раз.';

  @override
  String get synForgetAll => 'Забыть все';

  @override
  String get synTurnOffAction => 'Выключить';

  @override
  String get synWordsDoNotMatch =>
      'Эти слова не подходят ни к одному коду сопряжения';

  @override
  String get synEnterAllSixWords => 'Введите все шесть слов через пробелы';

  @override
  String get synShowPairingCode => 'Показать код сопряжения';

  @override
  String get synEnterPairingCode => 'Ввести код сопряжения';

  @override
  String get synOrTypeSixWords => 'Или введите шесть слов через пробелы';

  @override
  String get synHostPortExample => 'хост:порт, например 192.168.1.20:48312';

  @override
  String synExpiresInSeconds(int seconds) {
    return 'Истекает через $seconds с. Код работает один раз.';
  }

  @override
  String get brTurnOnBody =>
      'Сопряжённое расширение браузера сможет запрашивать у этого приложения коды аккаунтов, которые вы привяжете к сайту. Приложение отдаёт только код для привязанного сайта, только браузеру, который вы сопрягли, внутри зашифрованного канала. Больше ничего не передаётся.';

  @override
  String brWhenMayGetCodes(String name) {
    return 'Когда $name может получать коды?';
  }

  @override
  String brForgetBrowserQ(String name) {
    return 'Забыть $name?';
  }

  @override
  String get brBrowserUnpairedBody =>
      'Сопряжение браузера снимается сразу, и для запроса кодов его нужно будет сопрячь заново.';

  @override
  String get brBridgeIntroBody =>
      'Расширение Sigilbox для браузера может запрашивать у этого приложения текущий код аккаунта, который вы привязали к сайту. Приложение отдаёт только код для привязанного сайта, только браузеру, который вы сопрягли, внутри зашифрованного канала. Секреты, аккаунты и сайты никогда не отправляются.';

  @override
  String get brRelaySetAddressFirst =>
      'Через relay-сервер, который вы размещаете сами. Сначала задайте адрес';

  @override
  String brThroughRelayUrl(String url) {
    return 'Через $url';
  }

  @override
  String get brNotSet => 'Не задано';

  @override
  String brEnterInExtension(int seconds) {
    return 'Введите их в расширении. Истекает через $seconds с. Код работает один раз.';
  }

  @override
  String get brLinkWebsiteQ => 'Привязать сайт?';

  @override
  String get brSendCodeQ => 'Отправить код?';

  @override
  String get brLinkAction => 'Привязать';

  @override
  String get brSendOnce => 'Отправить один раз';

  @override
  String get brPortHint => 'от 1024 до 65535, по умолчанию 47892';

  @override
  String get setNewPin => 'Новый PIN';

  @override
  String get setRemovePassphraseBody =>
      'Хранилищу больше не будет нужна парольная фраза на этом устройстве. Любой, кто сможет открыть хранилище приложения, сможет открыть и хранилище.';

  @override
  String get setRemoveHardwareBody =>
      'Аппаратный ключ больше не будет защищать это хранилище. Нужна будет только парольная фраза.';

  @override
  String get setRemoveDuressBody =>
      'PIN принуждения перестанет работать. Хранилище не удаляется.';

  @override
  String get setupPinWeakBody =>
      'Любой, кто скопирует файл хранилища, сможет быстро подобрать PIN. Пароль или аппаратный ключ намного надёжнее.';

  @override
  String setupImportReadyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# аккаунта готовы к импорту',
      many: '# аккаунтов готовы к импорту',
      few: '# аккаунта готовы к импорту',
      one: '# аккаунт готов к импорту',
    );
    return '$_temp0';
  }

  @override
  String get stfSignInToSteam => 'Войти в Steam';

  @override
  String get stfSteamGuardCodeLabel => 'Код Steam Guard';

  @override
  String get stfWaitingForSteam => 'Ожидание Steam';

  @override
  String get stfConfirmBySms => 'Подтвердить по SMS';

  @override
  String get stfSteamGuardIsOn => 'Steam Guard включён';

  @override
  String get stfWebCannotCall =>
      'Браузер не может обратиться к Steam. Используйте приложение на телефоне или компьютере, чтобы включить Steam Guard и разрешить подтверждения. Коды, уже лежащие в хранилище, продолжают работать здесь.';

  @override
  String get stfMoveSteamGuardBody =>
      'Steam Guard переносится на это устройство. Steam может запросить код из письма, код из текущего аутентификатора или подтверждение в приложении Steam. Пароль отправляется в Steam и не сохраняется.';

  @override
  String get stfSignInLoadBody =>
      'Войдите, чтобы загрузить подтверждения для этого аккаунта. Пароль отправляется в Steam и не сохраняется.';

  @override
  String get stfHidePassword => 'Скрыть пароль';

  @override
  String get stfShowPassword => 'Показать пароль';

  @override
  String get stfEnterEmailCode =>
      'Введите код, который Steam отправил вам по почте.';

  @override
  String get stfEnterAuthCode =>
      'Введите код из аутентификатора, который активен сейчас.';

  @override
  String get stfWriteRevocation =>
      'Запишите код отзыва до ввода кода из SMS. Он понадобится Steam, если вы потеряете это устройство. Аутентификатор уже сохранён в хранилище.';

  @override
  String get stfSmsCode => 'Код из SMS';

  @override
  String get stfSteamNoCode => 'Steam не вернул код';

  @override
  String get stfSetupGone => 'Настройки Steam больше нет в хранилище';

  @override
  String get stcCannotConfirmYet =>
      'Этот аккаунт умеет создавать коды, но пока не может подтверждать обмены. Включите Steam Guard или импортируйте maFile с identity secret и device id.';

  @override
  String get stcConfirmationsForGuard =>
      'Подтверждения предназначены для аккаунтов Steam Guard.';

  @override
  String get stcSignInOnceConfirmations =>
      'Войдите один раз, чтобы Sigilbox мог спрашивать у Steam, что ожидает. Сессия остаётся в хранилище.';

  @override
  String get stqSignInOnceApprove =>
      'Войдите один раз, чтобы Sigilbox мог подтвердить этот вход.';

  @override
  String get stqSharedSecretMissing => 'Отсутствует shared secret';

  @override
  String get stqSignInLink => 'Ссылка для входа';

  @override
  String get stqCanFinish => 'Steam может завершить вход на том устройстве.';

  @override
  String get stqDenied => 'Этот вход был отклонён.';

  @override
  String get stqLocationMismatch =>
      'Место входа не совпадает с этим устройством.';

  @override
  String get stqManyAttempts =>
      'Steam видел много попыток входа по этому запросу.';

  @override
  String get stqNetworkNew => 'Из этой сети раньше не входили.';

  @override
  String get stqSteamSignIn => 'Вход в Steam';

  @override
  String get stqSteamClient => 'Клиент Steam';

  @override
  String get stqMobileApp => 'Мобильное приложение';

  @override
  String get stqUnknownDevice => 'Неизвестное устройство';

  @override
  String get bioUnlockSigilbox => 'Разблокировать Sigilbox';
}
