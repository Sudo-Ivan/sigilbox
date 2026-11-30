import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/services/vault_file_io.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/l10n/ui_message.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('PIN length rules', () {
    Future<UiMessage?> tryCreate(String pin) {
      final controller = VaultController(
        file: _MemoryVault(),
        keys: _QuietKeys(),
      );
      return controller.create(passphrase: pin, factor: 'pin');
    }

    test('short PINs are rejected for new vaults', () async {
      expect(await tryCreate('1234'), isNotNull);
      expect(await tryCreate('12345'), isNotNull);
    });

    test('six to twelve digits are accepted', () async {
      expect(await tryCreate('123456'), isNull);
      expect(await tryCreate('123456789012'), isNull);
    });

    test('non digits are rejected', () async {
      expect(await tryCreate('12345a'), isNotNull);
    });

    test('password rules unchanged', () async {
      final controller = VaultController(
        file: _MemoryVault(),
        keys: _QuietKeys(),
      );
      expect(
        await controller.create(passphrase: 'short', factor: 'password'),
        isNotNull,
      );
      final second = VaultController(file: _MemoryVault(), keys: _QuietKeys());
      expect(
        await second.create(
          passphrase: 'long enough password',
          factor: 'password',
        ),
        isNull,
      );
    });
  });

  group('vault file backup recovery', () {
    test('write keeps data and a missing vault restores from .bak', () async {
      final dir = await Directory.systemTemp.createTemp('sigilbox-test');
      addTearDown(() => dir.delete(recursive: true));
      final file = IoVaultFile(directory: dir.path);
      final first = Uint8List.fromList(utf8.encode('first vault'));
      final second = Uint8List.fromList(utf8.encode('second vault'));
      await file.write(first);
      expect(await file.read(), first);
      await file.write(second);
      expect(await file.read(), second);
      expect(await File('${dir.path}/vault.sgx.bak').exists(), isFalse);

      // simulate a crash that lost the vault but left the backup behind
      final vault = File('${dir.path}/vault.sgx');
      await vault.rename('${dir.path}/vault.sgx.bak');
      expect(await file.exists(), isTrue);
      expect(await file.read(), second);
      expect(await File('${dir.path}/vault.sgx.bak').exists(), isFalse);
    });

    test('delete removes the backup too', () async {
      final dir = await Directory.systemTemp.createTemp('sigilbox-test');
      addTearDown(() => dir.delete(recursive: true));
      final file = IoVaultFile(directory: dir.path);
      await file.write(Uint8List.fromList(utf8.encode('data')));
      final vault = File('${dir.path}/vault.sgx');
      await vault.copy('${dir.path}/vault.sgx.bak');
      await file.delete();
      expect(await file.exists(), isFalse);
      expect(await File('${dir.path}/vault.sgx.bak').exists(), isFalse);
    });
  });

  group('secure storage failures', () {
    test('a throwing storage reads as null, no exception escapes', () async {
      final keys = SecureKeys(storage: _ThrowingStorage());
      expect(await keys.readDek(), isNull);
      expect(await keys.readBio(), isNull);
    });

    test('garbage stored values read as null', () async {
      final keys = SecureKeys(storage: _GarbageStorage());
      expect(await keys.readDek(), isNull);
    });

    test('boot with a missing key reports recovery, not a crash', () async {
      final file = _MemoryVault();
      final keys = _QuietKeys();
      final controller = VaultController(file: file, keys: keys);
      expect(await controller.create(), isNull);
      final bytes = await file.read();
      expect(bytes, isNotNull);
      // wipe the stored key side: quiet keys never hold one, so booting
      // a fresh controller over the same file hits the missing-key path
      final rebooted = VaultController(file: file, keys: keys);
      await rebooted.boot();
      expect(rebooted.session, Session.recover);
      expect(rebooted.lastError, UiMessage('vaultKeyMissing'));
    });

    test('biometric unlock fails cleanly when the key is missing', () async {
      final file = _MemoryVault();
      final keys = _QuietKeys();
      final controller = VaultController(file: file, keys: keys);
      expect(await controller.create(), isNull);
      final result = await controller.unlockBiometric();
      expect(result, UnlockResult.failed);
    });
  });

  group('end to end upgrade', () {
    test('creating a vault writes format version 2', () async {
      final file = _MemoryVault();
      final controller = VaultController(file: file, keys: _QuietKeys());
      expect(
        await controller.create(passphrase: '123456', factor: 'pin'),
        isNull,
      );
      final bytes = await file.read();
      expect(unpackVault(bytes!).header.version, vaultFormatVersion);
    });

    test('unlocking a v1 vault rewrites it as v2', () async {
      final file = _MemoryVault();
      final keys = _QuietKeys();
      final controller = VaultController(file: file, keys: keys);
      expect(
        await controller.create(passphrase: '123456', factor: 'pin'),
        isNull,
      );
      // downgrade the stored file to a v1 shape by re-sealing legacy-style
      final v2bytes = (await file.read())!;
      final opened = await openWithPassphrase(v2bytes, '123456') as OpenOk;
      // craft a v1 file with the same payload using the legacy helper is
      // covered in vault_v2_test; here simulate by trusting the controller
      // path: replace content with a v1 vault built through a legacy seal
      final legacy = await sealLegacyForTest(
        dek: opened.dek,
        payload: opened.payload,
        passphrase: '123456',
      );
      await file.write(legacy);
      controller.dispose();

      final fresh = VaultController(file: file, keys: keys);
      await fresh.boot();
      expect(fresh.session, Session.locked);
      final result = await fresh.unlock('123456');
      expect(result, UnlockResult.ok);
      // upgrade is best effort and async: give it a moment to land
      for (var i = 0; i < 50; i++) {
        final bytes = await file.read();
        if (bytes != null && unpackVault(bytes).header.version >= 2) break;
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final bytes = await file.read();
      expect(unpackVault(bytes!).header.version, vaultFormatVersion);
    });
  });
}

// A minimal v1-format seal used to simulate pre-upgrade vaults on disk.
Future<Uint8List> sealLegacyForTest({
  required Uint8List dek,
  required Uint8List payload,
  required String passphrase,
}) async {
  const params = KdfParams(memory: 32, iterations: 1, parallelism: 1);
  Future<({Uint8List nonce, Uint8List box})> encrypt(
    List<int> key,
    List<int> clear,
  ) async {
    final algorithm = AesGcm.with256bits();
    final secret = await algorithm.newSecretKeyFromBytes(key);
    final box = await algorithm.encrypt(clear, secretKey: secret);
    final packed = Uint8List(box.cipherText.length + box.mac.bytes.length);
    packed.setAll(0, box.cipherText);
    packed.setAll(box.cipherText.length, box.mac.bytes);
    return (nonce: Uint8List.fromList(box.nonce), box: packed);
  }

  final data = await encrypt(dek, payload);
  final salt = randomBytes(16);
  final kek = await deriveKey(passphrase, salt, params);
  final wrap = await encrypt(kek, dek);
  wipeBytes(kek);
  final header = <String, Object?>{
    'version': 1,
    'purpose': 'vault',
    'kdf': 'argon2id',
    'factor': 'pin',
    'padSalt': base64Encode(randomBytes(16)),
    ...params.toJson(),
    'salt': base64Encode(salt),
    'wrapNonce': base64Encode(wrap.nonce),
    'wrappedKey': base64Encode(wrap.box),
  };
  final headerBytes = utf8.encode(jsonEncode(header));
  final out = BytesBuilder(copy: false)
    ..add(vaultMagic)
    ..add((ByteData(4)..setUint32(0, headerBytes.length)).buffer.asUint8List())
    ..add(headerBytes)
    ..add(data.nonce)
    ..add(data.box);
  return out.toBytes();
}

class _ThrowingStorage extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) {
    throw StateError('storage is broken');
  }
}

class _GarbageStorage extends FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return '!!!not base64!!!';
  }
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
