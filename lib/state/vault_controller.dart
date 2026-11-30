import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/settings.dart';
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
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';
import 'package:sigilbox/state/biometric_gate.dart';
import 'package:sigilbox/state/code_ticker.dart';
import 'package:sigilbox/state/settings_store.dart';
import 'package:sigilbox/state/steam_confirm_watcher.dart';
import 'package:sigilbox/state/unlock_throttle.dart';
import 'package:sigilbox/state/vault_bridge_host.dart';
import 'package:sigilbox/util/serial_queue.dart';

part 'vault_controller_data.dart';
part 'vault_controller_security.dart';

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
       _gate = BiometricGate(auth: auth, authTimeout: authTimeout);

  final VaultFile _file;
  AutoBackup? _backup;
  final SecureKeys _keys;
  final ClipboardGuard _clipboard;
  final BiometricGate _gate;
  final SettingsStore _settingsStore = SettingsStore();
  final UnlockThrottle _throttle = UnlockThrottle();
  final SerialQueue _writes = SerialQueue();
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
  bool _disposed = false;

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
  String query = '';
  String groupFilter = '';
  String? revealedId;
  DateTime? _pausedAt;

  late final CodeTicker _ticker = CodeTicker(
    accounts: () => _accounts,
    onTick: _notify,
  );

  late final SteamConfirmWatcher _watcher = SteamConfirmWatcher(
    accounts: () => _accounts,
    vaultOpen: () => _vaultOpen,
    sessionUnlocked: () => session == Session.unlocked,
    confirmAlertsEnabled: () => settings.confirmAlerts,
    l10n: () => _l10n,
    saveAccount: (account) async => saveAccount(account),
    notify: _notify,
  );

  Map<String, int> get confirmCounts => _watcher.confirmCounts;

  VaultHeader? get header => _header;
  bool get appActive => _appActive;
  AppLocalizations get l10n => _l10n;
  bool get hasPassphrase => _header?.hasPassphrase ?? false;
  bool get hasHardware => _header?.hardware != null;
  bool get hasDuress => _header?.duress != null;
  String get factor => _header?.factor ?? 'none';
  List<Account> get accounts => List.unmodifiable(_accounts);
  bool get webNeedsPassphrase => kIsWeb;

  int get lockoutSeconds => _throttle.lockoutSeconds;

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

  String? codeFor(String id) => _ticker.codeFor(id);

  int secondsLeft(Account account) {
    if (account.kind == OtpKind.hotp) return account.period;
    return remainingSeconds(_unix(), account.period);
  }

  Future<void> boot() async {
    await _loadSettings();
    await PlatformGuard.setSecure(settings.blockScreenshots);
    await PlatformGuard.setAwake(settings.keepAwake);
    await PlatformGuard.setLauncher(_launcherName(settings.launcher));
    biometricAvailable = await _gate.probe();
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
        await _throttle.resetFails();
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
        await _throttle.resetFails();
        if (settings.duressWipe) await _wipeKeepingDisguise();
        session = Session.duress;
        return UnlockResult.duress;
      }
      await _throttle.registerFail();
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
    final ok = await _gate.authenticate(_l10n.bioUnlockSigilbox);
    if (!ok) return null;
    return await _keys.readBio() ??
        (_header?.hasPassphrase == true ? null : await _keys.readDek());
  }

  bool _visible = true;

  /// Slows the clock, Steam polling and network probes while the app is
  /// hidden, and speeds them up again when it is shown.
  void setVisible(bool visible) {
    _visible = visible;
    _ticker.setVisible(visible);
    _watcher.setVisible(visible);
    _sync?.setBackground(!visible);
    _bridgeBacking?.setBackground(!visible);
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
    _ticker.stop();
    _watcher.stop();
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
    _ticker.recompute(force: true);
    _notify();
    _syncLocalChange();
    return null;
  }

  Future<void> deleteAccount(String id) async {
    _accounts = _accounts.where((account) => account.id != id).toList();
    _tombstones[id] = DateTime.now().millisecondsSinceEpoch;
    _watcher.forget(id);
    await _persist();
    _ticker.recompute();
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
    _ticker.recompute();
    await _persist();
    _notify();
    _syncLocalChange();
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
    if (session == Session.unlocked) _watcher.start();
    _notify();
  }

  @override
  void dispose() {
    unawaited(_bridgeBacking?.dispose());
    unawaited(_sync?.dispose());
    _backup?.dispose();
    _disposed = true;
    _ticker.stop();
    _watcher.stop();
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
    _ticker.start();
    _watcher.start();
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
    if (!_visible) syncService.setBackground(true);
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
    _ticker.recompute(force: true);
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
      host: VaultBridgeHost(this),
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
    if (!_visible) bridgeService.setBackground(true);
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

  Future<bool> _persist() => _writes.enqueue(_persistNow);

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

  Future<bool> retrySave() => _writes.enqueue(_retrySaveNow);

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
      _ticker.recompute(force: true);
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
    _ticker.clear();
    revealedId = null;
    query = '';
  }

  bool get _vaultOpen => !_disposed && session == Session.unlocked;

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
    _throttle.load(prefs);
    settings = _settingsStore.load(prefs);
  }

  Future<void> _saveSettings() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await _settingsStore.save(prefs, settings);
  }

  /// biometric re-check for sensitive actions like sharing a qr.
  Future<bool> confirmBiometric() async {
    if (!settings.biometric || !biometricAvailable) return false;
    return _gate.authenticate(_l10n.bioUnlockSigilbox);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  int _unix() => unixNow();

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
