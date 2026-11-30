part of 'vault_controller.dart';

extension VaultControllerSecurity on VaultController {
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
    _ticker.stop();
    _clearMemory();
    _header = null;
    settings = AppSettings.defaults;
    await _saveSettings();
    await _throttle.resetFails();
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
}
