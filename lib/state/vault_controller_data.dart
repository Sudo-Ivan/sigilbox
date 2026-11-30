part of 'vault_controller.dart';

extension VaultControllerData on VaultController {
  Future<void> copyCode(String id) async {
    final code = _ticker.codeFor(id);
    if (code == null) return;
    revealedId = id;
    await _clipboard.copy(code, settings.clipboardDuration);
    _notify();
  }

  Future<void> copyText(String value) async {
    await _clipboard.copy(value, settings.clipboardDuration);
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
    _ticker.recompute(force: true);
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
}
