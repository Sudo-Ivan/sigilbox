import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/l10n/ui_message.dart';

void main() {
  test('erase requires the passphrase and then returns to setup', () async {
    final file = _MemoryVault();
    final controller = VaultController(file: file, keys: _QuietKeys());
    expect(
      await controller.create(passphrase: '246810', factor: 'pin'),
      isNull,
    );
    expect(controller.session, Session.unlocked);
    expect(await file.exists(), isTrue);

    expect(
      await controller.eraseVault('0000'),
      UiMessage('passphraseMismatch'),
    );
    expect(controller.session, Session.unlocked);
    expect(await file.exists(), isTrue);

    expect(await controller.eraseVault('246810'), isNull);
    expect(controller.session, Session.setup);
    expect(controller.settings.launcher, LauncherStyle.sigil);
    expect(await file.exists(), isFalse);
    controller.dispose();
  });

  test('a vault with no passphrase erases only after ERASE', () async {
    final file = _MemoryVault();
    final controller = VaultController(file: file, keys: _QuietKeys());
    expect(await controller.create(), isNull);

    expect(await controller.eraseVault('nope'), UiMessage('typeEraseConfirm'));
    expect(await file.exists(), isTrue);

    expect(await controller.eraseVault('ERASE'), isNull);
    expect(controller.session, Session.setup);
    expect(await file.exists(), isFalse);
    controller.dispose();
  });
}

class _MemoryVault implements VaultFile {
  Uint8List? _bytes;

  @override
  Future<void> delete() async {
    _bytes = null;
  }

  @override
  Future<bool> exists() async => _bytes != null;

  @override
  Future<Uint8List?> read() async {
    final bytes = _bytes;
    if (bytes == null) return null;
    return Uint8List.fromList(bytes);
  }

  @override
  Future<void> write(Uint8List bytes) async {
    _bytes = Uint8List.fromList(bytes);
  }
}

class _QuietKeys extends SecureKeys {
  _QuietKeys() : super(storage: const FlutterSecureStorage());

  @override
  Future<void> deleteAll() async {}

  @override
  Future<void> deleteBio() async {}

  @override
  Future<void> deleteDek() async {}

  @override
  Future<Uint8List?> readBio() async => null;

  @override
  Future<Uint8List?> readDek() async => null;

  @override
  Future<void> writeBio(Uint8List dek) async {}

  @override
  Future<void> writeDek(Uint8List dek) async {}
}
