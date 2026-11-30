import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/alerts.dart';
import 'package:sigilbox/services/auto_backup.dart';
import 'package:sigilbox/services/backup_sink.dart';
import 'package:sigilbox/services/clipboard_guard.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_file.dart';
import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';
import 'package:sigilbox/sync/sync_service.dart';
import 'package:sigilbox/sync/sync_transport_platform.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';

enum Session { loading, setup, locked, duress, unlocked, recover }

enum UnlockResult {
  ok,
  duress,
  failed,
  throttled,
  needsHardware,
  hardwareUnread,
  biometricLockout,
  biometricInvalidated,
}

class VaultController extends ChangeNotifier implements SyncHost {
  VaultController({
    VaultFile? file,
    SecureKeys? keys,
    ClipboardGuard? clipboard,
    LocalAuthentication? auth,
    this.hardwareTimeout = const Duration(seconds: 45),
    this.authTimeout = const Duration(seconds: 60),
    this._backup,
  }) : _file = file ?? openVaultFile(),
       _keys = keys ?? SecureKeys(),
       _clipboard = clipboard ?? ClipboardGuard(),
       _auth = auth ?? LocalAuthentication();

  final VaultFile _file;
  AutoBackup? _backup;
  final SecureKeys _keys;
  final ClipboardGuard _clipboard;
  final LocalAuthentication _auth;
  final Duration hardwareTimeout;
  final Duration authTimeout;

  SharedPreferences? _prefs;
  Uint8List? _dek;
  VaultHeader? _header;
  List<Account> _accounts = [];
  Map<String, int> _tombstones = {};
  SyncConfig _syncConfig = SyncConfig.empty;
  BridgeConfig _bridgeConfig = BridgeConfig.empty;
  bool _appActive = true;
  final Map<String, String> _codes = {};
  Timer? _clock;
  Timer? _confirmTimer;
  bool _disposed = false;
  bool _confirmBusy = false;
  bool _alertsAsked = false;
  bool _alertsGranted = false;
  final _steam = SteamApi();
  final Map<String, Set<String>> _seenConfirms = {};

  Session session = Session.loading;
  AppSettings settings = AppSettings.defaults;
  bool busy = false;
  bool biometricAvailable = false;
  bool saveFailed = false;
  UiMessage? lastError;

  /// Resolves the current app localizations for notification text.
  /// Set from the app root; tests fall back to English.
  AppLocalizations Function()? l10nProvider;

  AppLocalizations get _l10n => l10nProvider?.call() ?? AppLocalizationsEn();
  UiMessage? fileError;
  Uint8List? _pendingWrite;
  final Queue<({Future<bool> Function() run, Completer<bool> done})>
  _writeQueue = Queue();
  bool _writeRunning = false;
  String query = '';
  String groupFilter = '';
  String? revealedId;
  int _fails = 0;
  int _lockUntil = 0;
  DateTime? _pausedAt;
  Map<String, int> confirmCounts = {};

  VaultHeader? get header => _header;
  bool get hasPassphrase => _header?.hasPassphrase ?? false;
  bool get hasHardware => _header?.hardware != null;
  bool get hasDuress => _header?.duress != null;
  String get factor => _header?.factor ?? 'none';
  List<Account> get accounts => List.unmodifiable(_accounts);
  bool get webNeedsPassphrase => kIsWeb;

  int get lockoutSeconds {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lockUntil <= now) return 0;
    return ((_lockUntil - now) / 1000).ceil();
  }

  List<String> get groups {
    final values = _accounts
        .map((account) => account.group)
        .where((group) => group.isNotEmpty)
        .toSet()
        .toList();
    values.sort();
    return values;
  }

  List<Account> get visible {
    final needle = query.trim().toLowerCase();
    final list = _accounts.where((account) {
      if (groupFilter == '\u0000fav') {
        if (!account.favorite) return false;
      } else if (groupFilter.isNotEmpty && account.group != groupFilter) {
        return false;
      }
      if (needle.isEmpty) return true;
      return account.issuer.toLowerCase().contains(needle) ||
          account.name.toLowerCase().contains(needle) ||
          account.group.toLowerCase().contains(needle);
    }).toList();
    int favoriteFirst(Account a, Account b, int byField) {
      if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
      return byField;
    }

    switch (settings.sort) {
      case SortMode.name:
        list.sort(
          (a, b) => favoriteFirst(
            a,
            b,
            a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
        );
      case SortMode.manual:
        list.sort((a, b) => favoriteFirst(a, b, a.sort.compareTo(b.sort)));
      case SortMode.issuer:
        list.sort((a, b) {
          final byIssuer = a.issuer.toLowerCase().compareTo(
            b.issuer.toLowerCase(),
          );
          final byField = byIssuer != 0
              ? byIssuer
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
          return favoriteFirst(a, b, byField);
        });
    }
    return list;
  }

  Account? accountById(String id) {
    for (final account in _accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  String? codeFor(String id) => _codes[id];

  int secondsLeft(Account account) {
    if (account.kind == OtpKind.hotp) return account.period;
    return remainingSeconds(_unix(), account.period);
  }

  Future<void> boot() async {
    await _loadSettings();
    await PlatformGuard.setSecure(settings.blockScreenshots);
    await PlatformGuard.setAwake(settings.keepAwake);
    await PlatformGuard.setLauncher(_launcherName(settings.launcher));
    biometricAvailable = await _probeBiometric();
    try {
      if (!await _file.exists()) {
        session = settings.launcher == LauncherStyle.sigil
            ? Session.setup
            : Session.duress;
        _notify();
        return;
      }
      final bytes = await _file.read();
      if (bytes == null) {
        session = Session.recover;
        lastError = UiMessage('vaultFileUnreadable');
        _notify();
        return;
      }
      final parsed = unpackVault(bytes);
      _header = parsed.header;
      if (!parsed.header.hasPassphrase) {
        if (settings.biometric) {
          session = Session.locked;
        } else {
          final dek = await _keys.readDek();
          if (dek == null) {
            session = Session.recover;
            lastError = UiMessage('vaultKeyMissing');
          } else {
            final payload = await openWithDek(bytes, dek);
            await _accept(dek, payload, parsed.header);
            if (parsed.header.version < vaultFormatVersion) {
              await _upgradeFile(parsed.header, dek, payload);
            }
          }
        }
      } else {
        session = Session.locked;
      }
    } on FormatException {
      session = Session.recover;
      lastError = UiMessage('vaultUnreadableRestore');
    } catch (_) {
      session = Session.recover;
      lastError = UiMessage('vaultUnreadableRestore');
    }
    _notify();
  }

  Future<void> startFresh() async {
    try {
      await _file.delete();
    } catch (_) {}
    try {
      await _keys.deleteAll();
    } catch (_) {}
    _header = null;
    lastError = null;
    session = Session.setup;
    _notify();
  }

  Future<UiMessage?> create({
    String? passphrase,
    String factor = 'none',
    List<Account> accounts = const [],
  }) async {
    final trimmed = passphrase?.trim() ?? '';
    if (trimmed.isEmpty && kIsWeb) {
      return UiMessage('passphraseRequiredBrowser');
    }
    if (trimmed.isNotEmpty) {
      final check = _checkPassphrase(trimmed, factor);
      if (check != null) return check;
    }
    busy = true;
    _notify();
    final dek = randomBytes(32);
    final payload = _encodeVault(
      _indexed(accounts),
      const {},
      SyncConfig.empty,
    );
    try {
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        passphrase: trimmed.isEmpty ? null : trimmed,
        factor: trimmed.isEmpty ? 'none' : factor,
      );
      await _file.write(sealed);
      await _accept(
        dek,
        Uint8List.fromList(payload),
        unpackVault(sealed).header,
      );
      return null;
    } catch (_) {
      wipeBytes(dek);
      return UiMessage('vaultCreateFailed');
    } finally {
      wipeBytes(payload);
      busy = false;
      _notify();
    }
  }

  Future<UnlockResult> unlock(
    String passphrase, {
    bool touchHardware = false,
  }) async {
    if (busy) return UnlockResult.failed;
    if (lockoutSeconds > 0) return UnlockResult.throttled;
    busy = true;
    lastError = null;
    _notify();
    try {
      final bytes = await _file.read();
      if (bytes == null || _header == null) {
        session = Session.recover;
        return UnlockResult.failed;
      }
      if (!_header!.hasPassphrase) return UnlockResult.failed;
      Uint8List? mac;
      final hardware = _header!.hardware;
      if (touchHardware && hardware != null) {
        try {
          mac = await PlatformGuard.hardwareHmac(
            hardware.challenge,
            slot: hardware.slot,
          ).timeout(hardwareTimeout);
        } catch (_) {
          return UnlockResult.hardwareUnread;
        }
      }
      final opened = await openWithPassphrase(
        bytes,
        passphrase,
        hardwareMac: mac,
      );
      if (opened is OpenNeedsHardware) return UnlockResult.needsHardware;
      if (opened is OpenOk) {
        await _accept(opened.dek, opened.payload, opened.header);
        await _resetFails();
        if (opened.header.version < vaultFormatVersion) {
          await _upgradeFile(
            opened.header,
            opened.dek,
            opened.payload,
            kek: opened.kek,
          );
        }
        return UnlockResult.ok;
      }
      if (opened is OpenDuress) {
        _header = opened.header;
        await _resetFails();
        if (settings.duressWipe) await _wipeKeepingDisguise();
        session = Session.duress;
        return UnlockResult.duress;
      }
      await _registerFail();
      return lockoutSeconds > 0 ? UnlockResult.throttled : UnlockResult.failed;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<UnlockResult> unlockBiometric() async {
    if (hasHardware) return UnlockResult.failed;
    if (!settings.biometric || !biometricAvailable || busy) {
      return UnlockResult.failed;
    }
    busy = true;
    _notify();
    try {
      Uint8List? dek;
      if (PlatformGuard.supportsKeystoreBiometric) {
        final bio = await PlatformGuard.bioUnlock();
        if (bio.error == BioError.cancelled) return UnlockResult.failed;
        if (bio.error == BioError.lockout) {
          return UnlockResult.biometricLockout;
        }
        if (bio.error == BioError.keyInvalidated) {
          settings = settings.copyWith(biometric: false);
          await _saveSettings();
          await PlatformGuard.bioClear();
          await _keys.deleteBio();
          return UnlockResult.biometricInvalidated;
        }
        dek = bio.dek;
        // vaults enrolled before the keystore binding still have their copy
        // in secure storage. the legacy path prompts once more and the
        // migration in _syncKeys moves them over.
        dek ??= await _legacyBiometricDek();
      } else {
        dek = await _legacyBiometricDek();
      }
      if (dek == null) return UnlockResult.failed;
      final bytes = await _file.read();
      if (bytes == null) return UnlockResult.failed;
      try {
        final payload = await openWithDek(bytes, dek);
        final header = _header ?? unpackVault(bytes).header;
        await _accept(dek, payload, header);
        return UnlockResult.ok;
      } on SecretBoxAuthenticationError {
        wipeBytes(dek);
        await _keys.deleteBio();
        await PlatformGuard.bioClear();
        return UnlockResult.failed;
      }
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<Uint8List?> _legacyBiometricDek() async {
    final ok = await _authenticate();
    if (!ok) return null;
    return await _keys.readBio() ??
        (_header?.hasPassphrase == true ? null : await _keys.readDek());
  }

  void onBackground() {
    _appActive = false;
    _pausedAt = DateTime.now();
    if (_sync != null) unawaited(_sync!.pause());
    if (session == Session.unlocked &&
        settings.autoLockDuration == Duration.zero) {
      lock();
    }
  }

  void onForeground() {
    _appActive = true;
    if (_sync != null) unawaited(_sync!.resume());
    final paused = _pausedAt;
    _pausedAt = null;
    final duration = settings.autoLockDuration;
    if (session != Session.unlocked || duration == null || paused == null) {
      return;
    }
    if (DateTime.now().difference(paused) >= duration) lock();
  }

  Future<void> lock() async {
    if (session != Session.unlocked) return;
    if (!hasPassphrase && !settings.biometric) return;
    if (saveFailed) await retrySave();
    unawaited(_stopBridge());
    unawaited(backup.onLock().whenComplete(backup.stop));
    _stopClock();
    _stopConfirms();
    _clearMemory();
    session = Session.locked;
    _notify();
  }

  Future<UiMessage?> saveAccount(Account account) async {
    final stamped = account.copyWith(
      modified: DateTime.now().millisecondsSinceEpoch,
    );
    final index = _accounts.indexWhere((item) => item.id == account.id);
    if (index < 0) {
      _accounts = [..._accounts, stamped.copyWith(sort: _accounts.length)];
    } else {
      _accounts[index] = stamped;
    }
    await _persist();
    _recompute(force: true);
    _notify();
    _syncLocalChange();
    return null;
  }

  Future<void> deleteAccount(String id) async {
    _accounts = _accounts.where((account) => account.id != id).toList();
    _tombstones[id] = DateTime.now().millisecondsSinceEpoch;
    _seenConfirms.remove(id);
    confirmCounts.remove(id);
    await _persist();
    _recompute();
    _notify();
    _syncLocalChange();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (settings.sort != SortMode.manual ||
        query.isNotEmpty ||
        groupFilter.isNotEmpty) {
      return;
    }
    final item = _accounts.removeAt(oldIndex);
    _accounts.insert(newIndex, item);
    _accounts = [
      for (var i = 0; i < _accounts.length; i++) _accounts[i].copyWith(sort: i),
    ];
    await _persist();
    _notify();
  }

  Future<void> advanceHotp(String id) async {
    final index = _accounts.indexWhere((account) => account.id == id);
    if (index < 0 || _accounts[index].kind != OtpKind.hotp) return;
    _accounts[index] = _accounts[index].copyWith(
      counter: _accounts[index].counter + 1,
      modified: DateTime.now().millisecondsSinceEpoch,
    );
    _recompute();
    await _persist();
    _notify();
    _syncLocalChange();
  }

  Future<void> copyCode(String id) async {
    final code = _codes[id];
    if (code == null) return;
    revealedId = id;
    await _clipboard.copy(code, settings.clipboardDuration);
    _notify();
  }

  Future<void> copyText(String value) async {
    await _clipboard.copy(value, settings.clipboardDuration);
  }

  void reveal(String id) {
    revealedId = revealedId == id ? null : id;
    _notify();
  }

  void setQuery(String value) {
    query = value;
    _notify();
  }

  void setGroup(String value) {
    groupFilter = value;
    _notify();
  }

  Future<ImportBatch> readImport(Uint8List bytes, {String? password}) {
    return parseImport(
      bytes,
      password: password,
      hardwareMacProvider: (challenge, slot) async {
        try {
          final mac = await PlatformGuard.hardwareHmac(
            challenge,
            slot: slot,
          ).timeout(hardwareTimeout);
          return mac;
        } catch (_) {
          return null;
        }
      },
    );
  }

  Future<void> commitImport(
    List<Account> incoming, {
    required bool replace,
  }) async {
    if (replace) {
      _accounts = _indexed(incoming);
    } else {
      final merged = [..._accounts];
      for (final account in incoming) {
        if (merged.any((item) => sameAccountSecret(item, account))) continue;
        merged.add(account.copyWith(sort: merged.length));
      }
      _accounts = merged;
    }
    await _persist();
    _recompute(force: true);
    _notify();
    _syncLocalChange();
  }

  Future<Uint8List?> pickFile({bool imageOnly = false}) async {
    try {
      final files = await FilePicker.pickFiles(
        type: imageOnly ? FileType.image : FileType.any,
      );
      if (files.isEmpty) return null;
      return await files.single.readAsBytes();
    } catch (_) {
      fileError = UiMessage('fileOpenFailed');
      return null;
    }
  }

  Future<bool> saveFile(String fileName, Uint8List bytes) async {
    try {
      final uri = await FilePicker.saveFile(
        dialogTitle: fileName,
        fileName: fileName,
        bytes: bytes,
      );
      return uri != null;
    } catch (_) {
      fileError = UiMessage('fileSaveFailed');
      return false;
    }
  }

  Future<Uint8List> buildBackup(String password) async {
    final payload = _encode(_accounts);
    try {
      return await sealVault(
        dek: randomBytes(32),
        payload: payload,
        purpose: 'backup',
        passphrase: password,
        factor: 'password',
      );
    } finally {
      wipeBytes(payload);
    }
  }

  Uint8List buildSeeds() {
    return Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'kind': 'sigilbox-seeds',
          'version': 1,
          'accounts': _accounts.map((account) => account.toSeedJson()).toList(),
        }),
      ),
    );
  }

  Future<UiMessage?> enrollHardware(String passphrase) async {
    final header = _header;
    final dek = _dek;
    final bytes = await _file.read();
    if (header == null || dek == null || bytes == null) {
      return UiMessage('unlockFirst');
    }
    if (!header.hasPassphrase) return UiMessage('setPinOrPasswordFirst');
    if (!PlatformGuard.supportsHardwareKey) {
      return UiMessage('deviceNoHardwareKey');
    }
    Uint8List? currentMac;
    if (header.hardware != null) {
      try {
        currentMac = await PlatformGuard.hardwareHmac(
          header.hardware!.challenge,
          slot: header.hardware!.slot,
        );
      } catch (_) {
        return UiMessage('touchCurrentHardwareKey');
      }
    }
    final opened = await openWithPassphrase(
      bytes,
      passphrase,
      hardwareMac: currentMac,
    );
    if (opened is! OpenOk) return UiMessage('passphraseMismatch');
    wipeBytes(opened.dek);
    wipeBytes(opened.payload);
    final challenge = randomBytes(64);
    late final Uint8List mac;
    try {
      mac = await PlatformGuard.hardwareHmac(challenge, slot: 2);
    } catch (_) {
      return UiMessage('hardwareKeyNotRead');
    }
    final payload = await openWithDek(bytes, dek);
    try {
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        passphrase: passphrase,
        factor: header.factor,
        params: header.params,
        duress: header.duress,
        padSalt: header.padSalt,
        hardware: HardwareFactor(slot: 2, challenge: challenge),
        hardwareMac: mac,
      );
      await _file.write(sealed);
      _header = unpackVault(sealed).header;
      if (settings.biometric) {
        settings = settings.copyWith(biometric: false);
        await _saveSettings();
      }
      await _keys.deleteBio();
      await PlatformGuard.bioClear();
      _notify();
      return null;
    } finally {
      wipeBytes(payload);
      wipeBytes(mac);
    }
  }

  Future<UiMessage?> clearHardware(String passphrase) async {
    final header = _header;
    final dek = _dek;
    final bytes = await _file.read();
    final hardware = header?.hardware;
    if (header == null || dek == null || bytes == null || hardware == null) {
      return UiMessage('noHardwareEnrolled');
    }
    late final Uint8List mac;
    try {
      mac = await PlatformGuard.hardwareHmac(
        hardware.challenge,
        slot: hardware.slot,
      );
    } catch (_) {
      return UiMessage('hardwareKeyNotRead');
    }
    final opened = await openWithPassphrase(
      bytes,
      passphrase,
      hardwareMac: mac,
    );
    if (opened is! OpenOk) return UiMessage('passphraseMismatch');
    wipeBytes(opened.dek);
    wipeBytes(opened.payload);
    wipeBytes(mac);
    final payload = await openWithDek(bytes, dek);
    try {
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        passphrase: passphrase,
        factor: header.factor,
        params: header.params,
        duress: header.duress,
        padSalt: header.padSalt,
      );
      await _file.write(sealed);
      _header = unpackVault(sealed).header;
      _notify();
      return null;
    } finally {
      wipeBytes(payload);
    }
  }

  Future<bool> confirmPassphrase(String passphrase) async {
    if (_header?.hasPassphrase != true) return passphrase == 'EXPORT';
    final bytes = await _file.read();
    if (bytes == null) return false;
    var opened = await openWithPassphrase(bytes, passphrase);
    if (opened is OpenNeedsHardware) {
      final hardware = opened.header.hardware;
      if (hardware == null) return false;
      try {
        final mac = await PlatformGuard.hardwareHmac(
          hardware.challenge,
          slot: hardware.slot,
        );
        opened = await openWithPassphrase(bytes, passphrase, hardwareMac: mac);
      } catch (_) {
        return false;
      }
    }
    if (opened is OpenOk) {
      wipeBytes(opened.dek);
      wipeBytes(opened.payload);
      return true;
    }
    return false;
  }

  Future<UiMessage?> eraseVault(String confirmation) async {
    unawaited(_stopBridge());
    if (session != Session.unlocked || _dek == null) {
      return UiMessage('unlockFirst');
    }
    final trimmed = confirmation.trim();
    if (hasPassphrase) {
      final ok = await confirmPassphrase(trimmed);
      if (!ok) return UiMessage('passphraseMismatch');
    } else if (trimmed != 'ERASE') {
      return UiMessage('typeEraseConfirm');
    }
    await _file.delete();
    await _keys.deleteAll();
    await PlatformGuard.bioClear();
    backup.stop();
    await backup.configure(const AutoBackupConfig());
    _stopClock();
    _clearMemory();
    _header = null;
    settings = AppSettings.defaults;
    await _saveSettings();
    await _resetFails();
    await PlatformGuard.setSecure(settings.blockScreenshots);
    await PlatformGuard.setAwake(settings.keepAwake);
    await PlatformGuard.setLauncher(_launcherName(settings.launcher));
    session = Session.setup;
    lastError = null;
    _notify();
    return null;
  }

  Future<UiMessage?> changePassphrase(
    String? current,
    String next,
    String factor,
  ) async {
    final header = _header;
    final dek = _dek;
    if (header == null || dek == null) return UiMessage('unlockFirst');
    final check = _checkPassphrase(next, factor);
    if (check != null) return check;
    Uint8List? mac;
    if (header.hardware != null) {
      try {
        mac = await PlatformGuard.hardwareHmac(
          header.hardware!.challenge,
          slot: header.hardware!.slot,
        );
      } catch (_) {
        return UiMessage('hardwareKeyTouch');
      }
      final bytes = await _file.read();
      if (bytes == null) return UiMessage('vaultMissing');
      final opened = await openWithPassphrase(
        bytes,
        current ?? '',
        hardwareMac: mac,
      );
      if (opened is! OpenOk) return UiMessage('currentPassphraseMismatch');
      wipeBytes(opened.dek);
      wipeBytes(opened.payload);
    } else if (header.hasPassphrase) {
      final ok = await confirmPassphrase(current ?? '');
      if (!ok) return UiMessage('currentPassphraseMismatch');
    }
    final payload = _encodeVault(
      _accounts,
      _tombstones,
      _syncConfig,
      _bridgeConfig,
    );
    try {
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        passphrase: next,
        factor: factor,
        duress: header.duress,
        padSalt: header.padSalt,
        params: header.params,
        hardware: header.hardware,
        hardwareMac: mac,
      );
      await _file.write(sealed);
      _header = unpackVault(sealed).header;
      await _syncKeys();
      return null;
    } finally {
      wipeBytes(payload);
      _notify();
    }
  }

  Future<UiMessage?> removePassphrase(String current) async {
    if (kIsWeb) return UiMessage('browserVaultNeedsPassphrase');
    final header = _header;
    final dek = _dek;
    if (header == null || dek == null || !header.hasPassphrase) {
      return UiMessage('noPassphraseSet');
    }
    if (header.hardware != null) return UiMessage('removeHardwareFirst');
    final ok = await confirmPassphrase(current);
    if (!ok) return UiMessage('currentPassphraseMismatch');
    final payload = _encodeVault(
      _accounts,
      _tombstones,
      _syncConfig,
      _bridgeConfig,
    );
    try {
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        duress: header.duress,
        padSalt: header.padSalt,
      );
      await _file.write(sealed);
      _header = unpackVault(sealed).header;
      settings = settings.copyWith(
        biometric: false,
        launcher: LauncherStyle.sigil,
      );
      await _saveSettings();
      await _syncKeys();
      await PlatformGuard.setLauncher('sigil');
      return null;
    } finally {
      wipeBytes(payload);
      _notify();
    }
  }

  Future<UiMessage?> enableDuress(String pin) async {
    final header = _header;
    if (header == null || !header.hasPassphrase) {
      return UiMessage('setVaultPinFirst');
    }
    if (!RegExp(r'^\d{4,12}$').hasMatch(pin)) {
      return UiMessage('duressPinLength');
    }
    final bytes = await _file.read();
    if (bytes == null) return UiMessage('vaultMissing');
    Uint8List? mac;
    if (header.hardware != null) {
      try {
        mac = await PlatformGuard.hardwareHmac(
          header.hardware!.challenge,
          slot: header.hardware!.slot,
        );
      } catch (_) {
        return UiMessage('hardwareKeyTouch');
      }
    }
    final opened = await openWithPassphrase(bytes, pin, hardwareMac: mac);
    if (opened is OpenNeedsHardware) return UiMessage('hardwareKeyTouch');
    if (opened is OpenOk) {
      wipeBytes(opened.dek);
      wipeBytes(opened.payload);
      return UiMessage('duressPinDifferent');
    }
    if (opened is OpenDuress) return UiMessage('duressPinAlreadySet');
    final record = await sealDuress(pin, header.params);
    final updated = header.copy(duress: record);
    await _file.write(replaceHeader(bytes, updated));
    _header = updated;
    _notify();
    return null;
  }

  Future<void> clearDuress() async {
    final header = _header;
    final bytes = await _file.read();
    if (header == null || bytes == null || header.duress == null) return;
    final updated = header.copy(clearDuress: true);
    await _file.write(replaceHeader(bytes, updated));
    _header = updated;
    settings = settings.copyWith(duressWipe: false);
    await _saveSettings();
    _notify();
  }

  Future<UiMessage?> setLauncher(LauncherStyle style) async {
    if (style != LauncherStyle.sigil && !hasPassphrase) {
      return UiMessage('setPinBeforeDisguise');
    }
    if (style == LauncherStyle.calculator && factor == 'password') {
      return UiMessage('calculatorNeedsNumericPin');
    }
    await updateSettings(settings.copyWith(launcher: style));
    return null;
  }

  Future<void> updateSettings(AppSettings next) async {
    final previousBio = settings.biometric;
    settings = next;
    await _saveSettings();
    await PlatformGuard.setSecure(next.blockScreenshots);
    await PlatformGuard.setAwake(next.keepAwake);
    await PlatformGuard.setLauncher(_launcherName(next.launcher));
    if (session == Session.unlocked && previousBio != next.biometric) {
      await _syncKeys();
    }
    if (session == Session.unlocked) _startConfirms();
    _notify();
  }

  @override
  void dispose() {
    unawaited(_bridgeBacking?.dispose());
    unawaited(_sync?.dispose());
    _backup?.dispose();
    _disposed = true;
    _stopClock();
    _stopConfirms();
    _clipboard.dispose();
    _clearMemory();
    super.dispose();
  }

  Future<void> _upgradeFile(
    VaultHeader header,
    Uint8List dek,
    Uint8List payload, {
    Uint8List? kek,
  }) async {
    try {
      final upgraded = await rewrapV2(
        header: header,
        dek: dek,
        payload: payload,
        kek: kek,
      );
      await _file.write(upgraded);
      _header = unpackVault(upgraded).header;
    } catch (_) {
      // best effort: a failed upgrade must not block use of the vault
    }
  }

  Future<void> _accept(
    Uint8List dek,
    Uint8List payload,
    VaultHeader header,
  ) async {
    _dek = dek;
    _header = header;
    final decoded = _decodeVault(payload);
    _accounts = decoded.accounts;
    _tombstones = decoded.tombstones;
    _syncConfig = decoded.sync;
    _bridgeConfig = decoded.bridge;
    wipeBytes(payload);
    session = Session.unlocked;
    if (backup.config.enabled) backup.start();
    await _syncKeys();
    _startClock();
    _startConfirms();
    unawaited(_startSync());
    unawaited(_startBridge());
    if (_pendingWrite != null) unawaited(retrySave());
  }

  @override
  SyncConfig get syncConfig => _syncConfig;

  @override
  bool get isUnlocked => session == Session.unlocked;

  SyncService? _sync;

  SyncService get syncService {
    return _sync ??= SyncService(
      host: this,
      transport: newSyncTransport(),
      probe: newNetworkProbe(),
    );
  }

  SyncService? get syncServiceOrNull => _sync;

  void _syncLocalChange() {
    if (_sync != null && session == Session.unlocked) {
      _sync!.notifyLocalChange();
    }
  }

  Future<void> _startSync() async {
    if (session != Session.unlocked) return;
    if (!_syncConfig.enabled) return;
    await syncService.start();
  }

  @override
  SyncSnapshot snapshotForSync() {
    return SyncSnapshot(
      accounts: List<Account>.unmodifiable(_accounts),
      tombstones: Map<String, int>.unmodifiable(_tombstones),
    );
  }

  @override
  Future<MergeReport> applySyncMerge(
    SyncSnapshot remote, {
    bool force = false,
  }) async {
    final result = mergeSnapshots(
      snapshotForSync(),
      remote,
      DateTime.now().millisecondsSinceEpoch,
    );
    if (result.report.outcome == SyncOutcome.needsConfirm && !force) {
      return result.report;
    }
    _accounts = result.accounts;
    _tombstones = result.tombstones;
    await _persist();
    _recompute(force: true);
    _notify();
    result.report.outcome = SyncOutcome.applied;
    return result.report;
  }

  @override
  Future<void> updateSyncConfig(SyncConfig config) async {
    var next = config;
    if (next.enabled && (next.identity == null || next.deviceId.isEmpty)) {
      final ed = Ed25519();
      final pair = await ed.newKeyPair();
      final priv = await pair.extractPrivateKeyBytes();
      final pub = (await pair.extractPublicKey()).bytes;
      next = next.copyWith(
        deviceId: next.deviceId.isEmpty
            ? randomBytes(8)
                  .map((b) => b.toRadixString(16).padLeft(2, '0'))
                  .join()
            : next.deviceId,
        identity: SyncIdentity(
          priv: base64Encode(priv),
          pub: base64Encode(pub),
        ),
      );
    }
    _syncConfig = next;
    await _persist();
    _notify();
  }

  BridgeService? _bridgeBacking;

  BridgeConfig get bridgeConfig => _bridgeConfig;

  BridgeService get bridgeService {
    return _bridgeBacking ??= BridgeService(
      host: _BridgeHostImpl(this),
      probeFactory: newNetworkProbe,
    );
  }

  BridgeService? get bridgeServiceOrNull => bridgeService;

  Future<void> updateBridgeConfig(BridgeConfig config) async {
    _bridgeConfig = config;
    await _persist();
    _notify();
    if (_bridgeBacking != null) unawaited(_bridgeBacking!.reload());
  }

  Future<void> _startBridge() async {
    if (session != Session.unlocked) return;
    if (!_bridgeConfig.enabled) return;
    await bridgeService.start();
  }

  Future<void> _stopBridge() async {
    if (_bridgeBacking != null) await _bridgeBacking!.stop();
  }

  Future<void> _syncKeys() async {
    final dek = _dek;
    if (dek == null || !_keys.canHoldKey) return;
    var keystoreHolds = false;
    if (PlatformGuard.supportsKeystoreBiometric) {
      if (settings.biometric && !hasHardware) {
        var status = await PlatformGuard.bioStatus();
        if (status != null && !status.hasKey) {
          // first enrollment, or migration of a copy written before the
          // keystore binding existed. the prompt doubles as consent and the
          // legacy copy only goes away after a successful enroll.
          final error = await PlatformGuard.bioEnroll(dek);
          if (error == null) status = await PlatformGuard.bioStatus();
        }
        keystoreHolds = status?.hasKey ?? false;
        if (keystoreHolds) await _keys.deleteBio();
      } else {
        await PlatformGuard.bioClear();
        await _keys.deleteBio();
      }
    } else {
      if (settings.biometric) {
        await _keys.writeBio(dek);
      } else {
        await _keys.deleteBio();
      }
    }
    if (_header?.hasPassphrase != true) {
      if (keystoreHolds) {
        await _keys.deleteDek();
      } else {
        await _keys.writeDek(dek);
      }
    } else {
      await _keys.deleteDek();
    }
  }

  static const saveFailedMessage = UiMessage('saveFailedKeepsMemory');

  Future<bool> _enqueueWrite(Future<bool> Function() run) {
    final done = Completer<bool>();
    _writeQueue.add((run: run, done: done));
    if (!_writeRunning) unawaited(_drainWrites());
    return done.future;
  }

  Future<void> _drainWrites() async {
    if (_writeRunning) return;
    _writeRunning = true;
    while (_writeQueue.isNotEmpty) {
      final item = _writeQueue.removeFirst();
      try {
        item.done.complete(await item.run());
      } catch (error, stack) {
        item.done.completeError(error, stack);
      }
    }
    _writeRunning = false;
  }

  Future<bool> _persist() => _enqueueWrite(_persistNow);

  Future<bool> _persistNow() async {
    final dek = _dek;
    final Uint8List? bytes;
    try {
      bytes = await _file.read();
    } catch (_) {
      return _markSaveFailed();
    }
    if (dek == null || bytes == null) return true;
    final cutoff =
        DateTime.now().millisecondsSinceEpoch -
        const Duration(days: 90).inMilliseconds;
    _tombstones.removeWhere((_, deletedAt) => deletedAt < cutoff);
    final payload = _encodeVault(
      _accounts,
      _tombstones,
      _syncConfig,
      _bridgeConfig,
    );
    final Uint8List sealed;
    try {
      sealed = await resealPayload(bytes, dek, payload);
    } catch (_) {
      wipeBytes(payload);
      return true;
    } finally {
      wipeBytes(payload);
    }
    try {
      await _file.write(sealed);
      _pendingWrite = null;
      if (saveFailed) {
        saveFailed = false;
      }
      backup.noteChanged();
      return true;
    } catch (_) {
      _pendingWrite = sealed;
      return _markSaveFailed();
    }
  }

  bool _markSaveFailed() {
    if (!saveFailed) saveFailed = true;
    _notify();
    return false;
  }

  Future<bool> retrySave() => _enqueueWrite(_retrySaveNow);

  Future<bool> _retrySaveNow() async {
    final pending = _pendingWrite;
    if (pending == null) {
      if (saveFailed && session == Session.unlocked) return _persistNow();
      if (saveFailed) {
        saveFailed = false;
        _notify();
      }
      return true;
    }
    try {
      await _file.write(pending);
    } catch (_) {
      saveFailed = true;
      _notify();
      return false;
    }
    _pendingWrite = null;
    saveFailed = false;
    if (session == Session.unlocked) await _reloadFromFile();
    _notify();
    return true;
  }

  Future<void> _reloadFromFile() async {
    final dek = _dek;
    if (dek == null) return;
    try {
      final bytes = await _file.read();
      if (bytes == null) return;
      final payload = await openWithDek(bytes, dek);
      final decoded = _decodeVault(payload);
      _accounts = decoded.accounts;
      _tombstones = decoded.tombstones;
      _syncConfig = decoded.sync;
      _bridgeConfig = decoded.bridge;
      _recompute(force: true);
    } catch (_) {
      // a failed reload keeps the in-memory state, which retrySave will
      // write again on the next attempt
    }
  }

  Future<void> _wipeKeepingDisguise() async {
    _clearMemory();
    backup.stop();
    await backup.configure(const AutoBackupConfig());
    await PlatformGuard.bioClear();
    await _file.delete();
    await _keys.deleteAll();
    _header = null;
    if (settings.launcher == LauncherStyle.sigil) {
      final disguise = settings.duressScreen == LauncherStyle.sigil
          ? LauncherStyle.calculator
          : settings.duressScreen;
      settings = settings.copyWith(launcher: disguise);
      await _saveSettings();
      await PlatformGuard.setLauncher(_launcherName(disguise));
    }
  }

  void _clearMemory() {
    final sync = _sync;
    if (sync != null) unawaited(sync.stop());
    wipeBytes(_dek);
    _dek = null;
    _accounts = [];
    _tombstones = {};
    _syncConfig = SyncConfig.empty;
    _bridgeConfig = BridgeConfig.empty;
    _codes.clear();
    _codeStep.clear();
    revealedId = null;
    query = '';
  }

  void _startClock() {
    _clock?.cancel();
    _recompute();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      _recompute();
      _notify();
    });
  }

  void _stopClock() {
    _clock?.cancel();
    _clock = null;
  }

  void _startConfirms() {
    _confirmTimer?.cancel();
    if (kIsWeb || session != Session.unlocked || !settings.confirmAlerts) {
      confirmCounts = {};
      _notify();
      return;
    }
    _pollConfirms();
    _confirmTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _pollConfirms();
    });
  }

  void _stopConfirms() {
    _confirmTimer?.cancel();
    _confirmTimer = null;
    confirmCounts = {};
  }

  Future<void> _pollConfirms() async {
    if (_confirmBusy ||
        _disposed ||
        kIsWeb ||
        session != Session.unlocked ||
        !settings.confirmAlerts) {
      return;
    }
    _confirmBusy = true;
    try {
      final counts = <String, int>{};
      final names = <String>[];
      var added = 0;
      for (final account in List<Account>.from(_accounts)) {
        if (!account.canConfirm || account.activationPending) continue;
        final token = account.accessToken ?? '';
        if (token.isEmpty) continue;
        List<SteamConfirmation> items;
        try {
          items = await _fetchConfirms(account);
        } catch (_) {
          final previous = confirmCounts[account.id];
          if (previous != null) counts[account.id] = previous;
          continue;
        }
        if (!_vaultOpen) return;
        counts[account.id] = items.length;
        final ids = items.map((item) => item.id).toSet();
        final prior = _seenConfirms[account.id];
        final fresh = prior == null ? ids.length : ids.difference(prior).length;
        if (fresh > 0) {
          names.add(account.name);
          added += fresh;
        }
        _seenConfirms[account.id] = ids;
      }
      if (!_vaultOpen) return;
      confirmCounts = counts;
      _notify();
      if (added == 0 || !_vaultOpen) return;
      final granted = await _ensureAlerts();
      if (!granted || !_vaultOpen) return;
      final who = names.first.trim().isEmpty ? 'Steam' : names.first.trim();
      final body = added == 1
          ? _l10n.steamConfirmationWaiting(who)
          : _l10n.steamConfirmationsWaiting(added);
      await showAlert(title: _l10n.steamConfirmationTitle, body: body);
    } finally {
      _confirmBusy = false;
    }
  }

  Future<bool> _ensureAlerts() async {
    if (_alertsAsked) return _alertsGranted;
    _alertsAsked = true;
    _alertsGranted = await requestAlerts();
    return _alertsGranted;
  }

  Future<List<SteamConfirmation>> _fetchConfirms(Account account) async {
    final identity = decodeSteamSecret(account.identitySecret!);
    try {
      return await _steam.confirmations(
        steamId: account.steamId!,
        deviceId: account.deviceId!,
        accessToken: account.accessToken!,
        sessionId: account.sessionId ?? newSteamSessionId(),
        identitySecret: identity,
      );
    } on SteamException {
      final refresh = account.refreshToken ?? '';
      if (refresh.isEmpty) rethrow;
      final access = await _steam.refreshAccess(
        refreshToken: refresh,
        steamId: account.steamId!,
      );
      final updated = account.copyWith(
        accessToken: access,
        sessionId: account.sessionId ?? newSteamSessionId(),
      );
      await saveAccount(updated);
      return _steam.confirmations(
        steamId: updated.steamId!,
        deviceId: updated.deviceId!,
        accessToken: access,
        sessionId: updated.sessionId ?? newSteamSessionId(),
        identitySecret: identity,
      );
    }
  }

  bool get _vaultOpen => !_disposed && session == Session.unlocked;

  final Map<String, int> _codeStep = {};

  void _recompute({bool force = false}) {
    final unix = _unix();
    if (!force && _codesCurrent(unix)) return;
    _codeStep
      ..clear()
      ..addEntries(
        _accounts.map(
          (account) => MapEntry(account.id, _codeStepFor(account, unix)),
        ),
      );
    _codes
      ..clear()
      ..addEntries(
        _accounts.map(
          (account) => MapEntry(account.id, _safeCode(account, unix)),
        ),
      );
  }

  String _safeCode(Account account, int unix) {
    try {
      return codeForAccount(account, unixSeconds: unix);
    } catch (_) {
      return '------';
    }
  }

  bool _codesCurrent(int unix) {
    if (_codeStep.length != _accounts.length) return false;
    for (final account in _accounts) {
      if (_codeStep[account.id] != _codeStepFor(account, unix)) return false;
    }
    return true;
  }

  int _codeStepFor(Account account, int unix) {
    if (account.kind == OtpKind.hotp) return account.counter;
    final period = account.period <= 0 ? 30 : account.period;
    return unix ~/ period;
  }

  @visibleForTesting
  set backupOverride(AutoBackup value) => _backup = value;

  AutoBackup get backup {
    return _backup ??= AutoBackup(
      sink: openBackupSink(),
      readVaultBytes: () => _file.read(),
    );
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    await backup.load();
    _fails = prefs.getInt('lock_fails') ?? 0;
    _lockUntil = prefs.getInt('lock_until') ?? 0;
    settings = AppSettings(
      blockScreenshots: prefs.getBool('block_screenshots') ?? true,
      clipboard: _enum(
        ClipboardPolicy.values,
        prefs.getString('clipboard'),
        ClipboardPolicy.s30,
      ),
      hideCodes: prefs.getBool('hide_codes') ?? false,
      biometric: prefs.getBool('biometric') ?? false,
      autoLock: _enum(
        AutoLock.values,
        prefs.getString('auto_lock'),
        AutoLock.m1,
      ),
      launcher: _enum(
        LauncherStyle.values,
        prefs.getString('launcher'),
        LauncherStyle.sigil,
      ),
      duressScreen: _enum(
        LauncherStyle.values,
        prefs.getString('duress_screen'),
        LauncherStyle.calculator,
      ),
      duressWipe: prefs.getBool('duress_wipe') ?? false,
      sort: _enum(SortMode.values, prefs.getString('sort'), SortMode.issuer),
      keepAwake: prefs.getBool('keep_awake') ?? false,
      confirmAlerts: prefs.getBool('confirm_alerts') ?? true,
    );
    if (settings.duressScreen == LauncherStyle.sigil) {
      settings = settings.copyWith(duressScreen: LauncherStyle.calculator);
    }
  }

  Future<void> _saveSettings() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setBool('block_screenshots', settings.blockScreenshots);
    await prefs.setString('clipboard', settings.clipboard.name);
    await prefs.setBool('hide_codes', settings.hideCodes);
    await prefs.setBool('biometric', settings.biometric);
    await prefs.setString('auto_lock', settings.autoLock.name);
    await prefs.setString('launcher', settings.launcher.name);
    await prefs.setString('duress_screen', settings.duressScreen.name);
    await prefs.setBool('duress_wipe', settings.duressWipe);
    await prefs.setString('sort', settings.sort.name);
    await prefs.setBool('keep_awake', settings.keepAwake);
    await prefs.setBool('confirm_alerts', settings.confirmAlerts);
  }

  Future<void> _registerFail() async {
    _fails += 1;
    if (_fails >= 5) {
      final shift = (_fails - 4).clamp(1, 6).toInt();
      _lockUntil = DateTime.now().millisecondsSinceEpoch + (1000 << shift);
    }
    await _prefs?.setInt('lock_fails', _fails);
    await _prefs?.setInt('lock_until', _lockUntil);
  }

  Future<void> _resetFails() async {
    _fails = 0;
    _lockUntil = 0;
    await _prefs?.setInt('lock_fails', 0);
    await _prefs?.setInt('lock_until', 0);
  }

  Future<bool> _probeBiometric() async {
    if (!PlatformGuard.supportsBiometric) return false;
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  /// biometric re-check for sensitive actions like sharing a qr.
  Future<bool> confirmBiometric() async {
    if (!settings.biometric || !biometricAvailable) return false;
    return _authenticate();
  }

  Future<bool> _authenticate() async {
    try {
      return await _auth
          .authenticate(
            localizedReason: 'Unlock Sigilbox',
            options: const AuthenticationOptions(
              biometricOnly: true,
              stickyAuth: true,
            ),
          )
          .timeout(authTimeout);
    } on PlatformException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  int _unix() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  String _launcherName(LauncherStyle style) => switch (style) {
    LauncherStyle.sigil => 'sigil',
    LauncherStyle.calculator => 'calculator',
    LauncherStyle.calendar => 'calendar',
  };
}

UiMessage? _checkPassphrase(String value, String factor) {
  if (factor == 'pin') {
    if (!RegExp(r'^\d{6,12}$').hasMatch(value)) {
      return UiMessage('pinLength');
    }
    return null;
  }
  if (value.length < 8 || value.length > 128) {
    return UiMessage('passwordLengthError');
  }
  return null;
}

List<Account> _indexed(List<Account> accounts) {
  return [
    for (var i = 0; i < accounts.length; i++) accounts[i].copyWith(sort: i),
  ];
}

Uint8List _encode(List<Account> accounts) {
  return Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'accounts': accounts.map((account) => account.toJson()).toList(),
      }),
    ),
  );
}

Uint8List _encodeVault(
  List<Account> accounts,
  Map<String, int> tombstones,
  SyncConfig sync, [
  BridgeConfig bridge = BridgeConfig.empty,
]) {
  return Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'accounts': accounts.map((account) => account.toJson()).toList(),
        if (tombstones.isNotEmpty) 'tombstones': tombstones,
        if (sync.enabled || sync.identity != null) 'sync': sync.toJson(),
        if (bridge.enabled || bridge.hasIdentity) 'bridge': bridge.toJson(),
      }),
    ),
  );
}

({
  List<Account> accounts,
  Map<String, int> tombstones,
  SyncConfig sync,
  BridgeConfig bridge,
})
_decodeVault(Uint8List payload) {
  final decoded = jsonDecode(utf8.decode(payload));
  if (decoded is! Map || decoded['accounts'] is! List) {
    return (
      accounts: <Account>[],
      tombstones: <String, int>{},
      sync: SyncConfig.empty,
      bridge: BridgeConfig.empty,
    );
  }
  final tombstones = <String, int>{};
  final rawTombstones = decoded['tombstones'];
  if (rawTombstones is Map) {
    for (final entry in rawTombstones.entries) {
      final value = entry.value;
      if (value is int && value >= 0) {
        tombstones[entry.key.toString()] = value;
      } else if (value is num && value.isFinite && value >= 0) {
        tombstones[entry.key.toString()] = value.toInt();
      }
    }
  }
  return (
    accounts: [
      for (final item in decoded['accounts'] as List)
        if (item is Map) Account.fromJson(Map<String, Object?>.from(item)),
    ],
    tombstones: tombstones,
    sync: SyncConfig.fromJson(decoded['sync']),
    bridge: BridgeConfig.fromJson(decoded['bridge']),
  );
}

class _BridgeHostImpl implements BridgeHost {
  _BridgeHostImpl(this.controller);
  final VaultController controller;

  @override
  bool get isUnlocked => controller.session == Session.unlocked;

  // Flutter exposes the app lifecycle but not desktop window focus without a
  // platform plugin, so 'active' comfort treats a resumed app as active even
  // if its window is buried behind others. Documented in docs/bridge.md.
  @override
  bool get appActive => controller._appActive;

  @override
  BridgeConfig get bridgeConfig => controller._bridgeConfig;

  @override
  Future<void> updateBridgeConfig(BridgeConfig config) =>
      controller.updateBridgeConfig(config);

  @override
  Account? bridgeAccount(String id) {
    for (final account in controller._accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  @override
  List<Account> accountsForBridge() => List.unmodifiable(controller._accounts);

  @override
  String? bridgeCodeFor(String id) {
    final account = bridgeAccount(id);
    if (account == null) return null;
    try {
      return codeForAccount(
        account,
        unixSeconds: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  int bridgeValidFor(String id) {
    final account = bridgeAccount(id);
    if (account == null || account.kind == OtpKind.hotp) return 0;
    return remainingSeconds(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      account.period,
    );
  }

  @override
  Future<void> advanceBridgeHotp(String id) => controller.advanceHotp(id);

  @override
  Future<void> saveBridgeAccount(Account account) async {
    await controller.saveAccount(account);
  }

  @override
  bool lanNetworkTrusted(String fingerprint) {
    return controller._syncConfig.networks.any((n) => n.fp == fingerprint);
  }

  @override
  void bridgePromptAlert() {
    if (controller._appActive) return;
    unawaited(
      showAlert(title: 'Sigilbox', body: controller._l10n.browserApprovalAlert),
    );
  }
}

T _enum<T extends Enum>(List<T> values, String? raw, T fallback) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return fallback;
}
