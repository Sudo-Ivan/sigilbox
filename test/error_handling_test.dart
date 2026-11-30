import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/error_sink.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/l10n/ui_message.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  Account draft(String name) => normalizeDraft(
    issuer: 'GitHub',
    name: name,
    secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
    kind: OtpKind.totp,
    algorithm: OtpAlgorithm.sha1,
    digits: 6,
    period: 30,
    counter: 0,
    group: '',
    sort: 0,
    note: '',
  );

  group('ErrorSink', () {
    test('keeps only the type and code, never the message', () {
      ErrorSink.clear();
      ErrorSink.record(
        StateError('the secret was hunter2 and the vault key abc'),
        code: 'test',
      );
      final event = ErrorSink.events.single;
      expect(event.type, 'StateError');
      expect(event.code, 'test');
      expect(event.type + event.code, isNot(contains('hunter2')));
    });

    test('keeps at most twenty events', () {
      ErrorSink.clear();
      for (var i = 0; i < 30; i++) {
        ErrorSink.record(ArgumentError(), code: 'e$i');
      }
      expect(ErrorSink.events.length, 20);
      expect(ErrorSink.events.first.code, 'e10');
    });
  });

  group('persistence failure safety', () {
    test('failed write flags saveFailed and retry clears it', () async {
      final file = _FlakyVault();
      final controller = VaultController(file: file, keys: _QuietKeys());
      expect(
        await controller.create(passphrase: '123456', factor: 'pin'),
        isNull,
      );
      file.failWrites = true;
      await controller.saveAccount(draft('one'));
      expect(controller.saveFailed, isTrue);
      expect(controller.accounts.length, 1, reason: 'memory state is kept');
      file.failWrites = false;
      expect(await controller.retrySave(), isTrue);
      expect(controller.saveFailed, isFalse);
    });

    test(
      'lock with a failing write keeps the edits for after unlock',
      () async {
        final file = _FlakyVault();
        final keys = _QuietKeys();
        final controller = VaultController(file: file, keys: keys);
        expect(
          await controller.create(passphrase: '123456', factor: 'pin'),
          isNull,
        );
        await controller.saveAccount(draft('one'));
        file.failWrites = true;
        await controller.saveAccount(draft('one').copyWith(name: 'edited'));
        expect(controller.saveFailed, isTrue);
        await controller.lock();
        expect(controller.session, Session.locked);
        file.failWrites = false;
        final again = await controller.unlock('123456');
        expect(again, UnlockResult.ok);
        for (var i = 0; i < 100; i++) {
          if (!controller.saveFailed &&
              controller.accounts.any((a) => a.name == 'edited')) {
            break;
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        expect(controller.saveFailed, isFalse);
        expect(
          controller.accounts.any((a) => a.name == 'edited'),
          isTrue,
          reason: 'the edit written after unlock survives',
        );
      },
    );

    test('overlapping edits all reach the vault file', () async {
      final file = _MemoryVault();
      final keys = _RecordingKeys();
      final controller = VaultController(file: file, keys: keys);
      expect(await controller.create(), isNull);
      final first = controller.saveAccount(draft('one'));
      final second = controller.saveAccount(draft('two'));
      await Future.wait([first, second]);
      final bytes = await file.read();
      expect(bytes, isNotNull);
      expect(keys.dek, isNotNull);
      final payload = await openWithDek(bytes!, keys.dek!);
      final decoded = jsonDecode(utf8.decode(payload)) as Map;
      final names = [
        for (final item in decoded['accounts'] as List) (item as Map)['name'],
      ];
      expect(names, containsAll(['one', 'two']));
    });

    test('retrySave reruns persist when the read side failed', () async {
      final file = _FlakyVault();
      final controller = VaultController(file: file, keys: _QuietKeys());
      expect(
        await controller.create(passphrase: '123456', factor: 'pin'),
        isNull,
      );
      file.failReads = true;
      await controller.saveAccount(draft('one'));
      expect(controller.saveFailed, isTrue);
      file.failReads = false;
      expect(await controller.retrySave(), isTrue);
      expect(controller.saveFailed, isFalse);
    });
  });

  group('boot failure paths', () {
    test('a throwing vault file lands in recover with guidance', () async {
      final controller = VaultController(
        file: _ThrowingVault(),
        keys: _QuietKeys(),
      );
      await controller.boot();
      expect(controller.session, Session.recover);
      expect(controller.lastError, UiMessage('vaultUnreadableRestore'));
    });

    test('a corrupt payload lands in recover, not a crash', () async {
      // seal a payload that is valid ciphertext but invalid UTF-8 inside
      final dek = randomBytes(32);
      final garbage = Uint8List.fromList([0xff, 0xfe, 0xfd, 0xfc, 0xfb]);
      final sealed = await sealVault(
        dek: dek,
        payload: garbage,
        purpose: 'vault',
      );
      final file = _MemoryVault()..seed(sealed);
      final keys = _HoldingKeys(dek);
      final controller = VaultController(file: file, keys: keys);
      await controller.boot();
      expect(controller.session, Session.recover);
      expect(controller.lastError, UiMessage('vaultUnreadableRestore'));
    });

    test('startFresh clears the broken vault and returns to setup', () async {
      final file = _MemoryVault()..seed(Uint8List.fromList([1, 2, 3]));
      final controller = VaultController(file: file, keys: _QuietKeys());
      await controller.boot();
      expect(controller.session, Session.recover);
      await controller.startFresh();
      expect(controller.session, Session.setup);
      expect(await file.exists(), isFalse);
    });
  });

  group('timeouts', () {
    test('biometric authenticate that hangs times out as failed', () async {
      final file = _MemoryVault();
      final controller = VaultController(
        file: file,
        keys: _QuietKeys(),
        auth: _HangingAuth(),
        authTimeout: const Duration(milliseconds: 100),
      );
      expect(await controller.create(), isNull);
      controller.biometricAvailable = true;
      controller.settings = controller.settings.copyWith(biometric: true);
      final result = await controller.unlockBiometric();
      expect(result, UnlockResult.failed);
    });
  });

  group('import messages', () {
    test('wrong backup password gets a specific message', () async {
      const params = KdfParams(memory: 32, iterations: 1, parallelism: 1);
      final backup = await sealVault(
        dek: randomBytes(32),
        payload: Uint8List.fromList(utf8.encode('{"accounts":[]}')),
        purpose: 'backup',
        passphrase: 'right password',
        factor: 'password',
        params: params,
      );
      await expectLater(
        () => parseImport(backup, password: 'wrong password'),
        throwsA(
          isA<ImportException>().having(
            (e) => e.message.code,
            'code',
            contains('WrongPassword'),
          ),
        ),
      );
    });

    test('oversized files and junk get plain messages', () async {
      await expectLater(
        () => parseImport(Uint8List(maxVaultBytes + 1)),
        throwsA(
          isA<ImportException>().having(
            (e) => e.message.code,
            'code',
            contains('TooLarge'),
          ),
        ),
      );
      await expectLater(
        () => parseImport(Uint8List.fromList(utf8.encode('hello there'))),
        throwsA(isA<ImportException>()),
      );
    });

    test('partially broken link lists import with notes', () async {
      final batch = await parseImport(
        Uint8List.fromList(
          utf8.encode(
            'otpauth://totp/GitHub:a@example.com?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=GitHub\n'
            'otpauth://totp/broken?secret=!!!',
          ),
        ),
      );
      expect(batch.accounts, isNotEmpty);
      expect(batch.notes, isNotEmpty);
    });
  });
}

class _HangingAuth implements LocalAuthentication {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #authenticate) {
      return Future<bool>.delayed(const Duration(days: 1), () => false);
    }
    return Future<bool>.value(false);
  }
}

class _FlakyVault implements VaultFile {
  Uint8List? _bytes;
  bool failWrites = false;
  bool failReads = false;

  @override
  Future<void> delete() async {
    _bytes = null;
  }

  @override
  Future<bool> exists() async => _bytes != null;

  @override
  Future<Uint8List?> read() async {
    if (failReads) throw StateError('disk gone');
    final bytes = _bytes;
    if (bytes == null) return null;
    return Uint8List.fromList(bytes);
  }

  @override
  Future<void> write(Uint8List bytes) async {
    if (failWrites) throw StateError('disk full');
    _bytes = Uint8List.fromList(bytes);
  }
}

class _ThrowingVault implements VaultFile {
  @override
  Future<void> delete() async {}

  @override
  Future<bool> exists() async => true;

  @override
  Future<Uint8List?> read() async {
    throw StateError('io failure');
  }

  @override
  Future<void> write(Uint8List bytes) async {}
}

class _MemoryVault implements VaultFile {
  Uint8List? _bytes;

  void seed(Uint8List bytes) {
    _bytes = Uint8List.fromList(bytes);
  }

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

class _HoldingKeys extends SecureKeys {
  _HoldingKeys(this._dek) : super(storage: const FlutterSecureStorage());

  final Uint8List _dek;

  @override
  Future<void> deleteAll() async {}

  @override
  Future<void> deleteBio() async {}

  @override
  Future<void> deleteDek() async {}

  @override
  Future<Uint8List?> readBio() async => null;

  @override
  Future<Uint8List?> readDek() async => Uint8List.fromList(_dek);

  @override
  Future<void> writeBio(Uint8List dek) async {}

  @override
  Future<void> writeDek(Uint8List dek) async {}
}

class _RecordingKeys extends SecureKeys {
  _RecordingKeys() : super(storage: const FlutterSecureStorage());

  Uint8List? dek;

  @override
  Future<void> deleteAll() async {
    dek = null;
  }

  @override
  Future<void> deleteBio() async {}

  @override
  Future<void> deleteDek() async {
    dek = null;
  }

  @override
  Future<Uint8List?> readBio() async => null;

  @override
  Future<Uint8List?> readDek() async =>
      dek == null ? null : Uint8List.fromList(dek!);

  @override
  Future<void> writeBio(Uint8List dek) async {}

  @override
  Future<void> writeDek(Uint8List next) async {
    dek = Uint8List.fromList(next);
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
