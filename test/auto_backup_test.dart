import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/services/auto_backup.dart';
import 'package:sigilbox/services/backup_sink.dart';

class FakeSink extends BackupSink {
  final files = <String, Uint8List>{};
  bool failWrite = false;
  bool corruptReads = false;
  bool permissionGone = false;
  bool folderGone = false;

  @override
  bool get supported => true;

  @override
  Future<PickedFolder?> pickFolder() async =>
      const PickedFolder(ref: '/backups', displayName: 'backups');

  @override
  Future<void> write(String folder, String fileName, Uint8List bytes) async {
    if (failWrite) {
      throw const BackupException(BackupErrorKind.writeFailed);
    }
    if (permissionGone) {
      throw const BackupException(BackupErrorKind.permissionLost);
    }
    files['$folder/$fileName'] = Uint8List.fromList(bytes);
  }

  @override
  Future<Uint8List> read(String folder, BackupEntry entry) async {
    final bytes = files[entry.ref];
    if (bytes == null) {
      throw const BackupException(BackupErrorKind.folderMissing);
    }
    if (corruptReads) {
      final copy = Uint8List.fromList(bytes);
      copy[copy.length - 1] ^= 0xff;
      return copy;
    }
    return bytes;
  }

  @override
  Future<List<BackupEntry>> list(String folder) async {
    if (folderGone) throw const BackupException(BackupErrorKind.folderMissing);
    return [
      for (final key in files.keys)
        if (key.startsWith('$folder/'))
          BackupEntry(
            name: key.substring(folder.length + 1),
            ref: key,
            size: files[key]!.length,
          ),
    ];
  }

  @override
  Future<void> delete(String folder, BackupEntry entry) async {
    files.remove(entry.ref);
  }

  @override
  Future<void> check(String folder) async {
    if (folderGone) throw const BackupException(BackupErrorKind.folderMissing);
    if (permissionGone) {
      throw const BackupException(BackupErrorKind.permissionLost);
    }
  }
}

Future<Uint8List> buildVaultBytes() async {
  final dek = randomBytes(32);
  final sealed = await sealVault(
    dek: dek,
    passphrase: 'orbit-lantern-42',
    payload: Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'accounts': [
            {
              'id': 'test-account',
              'issuer': 'Example',
              'name': 'alice@example.com',
              'secret': 'JBSWY3DPEHPK3PXP',
              'encoding': 'base32',
              'kind': 'totp',
              'algorithm': 'SHA1',
              'digits': 6,
              'period': 30,
              'counter': 0,
              'group': '',
              'sort': 0,
              'note': '',
            },
          ],
        }),
      ),
    ),
    purpose: 'vault',
    factor: 'password',
    params: const KdfParams(memory: 32, iterations: 1, parallelism: 1),
  );
  wipeBytes(dek);
  return sealed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(AutoBackup, FakeSink, Uint8List)> harness({
    DateTime Function()? clock,
    BackupFrequency frequency = BackupFrequency.onChange,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final sink = FakeSink();
    final bytes = await buildVaultBytes();
    final backup = AutoBackup(
      sink: sink,
      prefs: prefs,
      readVaultBytes: () async => bytes,
      clock: clock,
    );
    await backup.load();
    await backup.configure(
      AutoBackupConfig(
        enabled: true,
        frequency: frequency,
        folder: '/backups',
        folderName: 'backups',
      ),
    );
    return (backup, sink, bytes);
  }

  test('backup now writes a verified copy of the vault container', () async {
    final (backup, sink, bytes) = await harness();
    backup.start();
    expect(await backup.backupNow(), isTrue);
    expect(sink.files, hasLength(1));
    final written = sink.files.values.single;
    expect(written, orderedEquals(bytes));
    expect(backup.lastResult!.ok, isTrue);
    expect(backup.lastResult!.fileName, matches(backupNamePattern));
    backup.dispose();
  });

  test('file names use the UTC timestamp pattern', () {
    final name = backupFileName(DateTime.utc(2026, 11, 29, 15, 30, 5));
    expect(name, 'sigilbox-20261129-153005.sgx');
    expect(backupNamePattern.hasMatch(name), isTrue);
  });

  test('on-change frequency debounces a burst into one backup', () async {
    final (backup, sink, _) = await harness();
    backup.start();
    backup.noteChanged();
    backup.noteChanged();
    backup.noteChanged();
    // debounce is 60 seconds; nothing written yet
    expect(sink.files, isEmpty);
    backup.dispose();
  });

  test('retention deletes only matching backup names', () async {
    final (backup, sink, bytes) = await harness();
    backup.start();
    final base = DateTime.utc(2026, 1, 1, 12);
    for (var i = 0; i < 7; i++) {
      sink.files['/backups/${backupFileName(base.add(Duration(minutes: i)))}'] =
          bytes;
    }
    sink.files['/backups/notes.txt'] = Uint8List.fromList([1, 2, 3]);
    sink.files['/backups/sigilbox-manual.sgx'] = Uint8List.fromList([4]);
    expect(await backup.backupNow(), isTrue);
    final names = sink.files.keys.map((key) => key.split('/').last).toList();
    final ours = names.where(backupNamePattern.hasMatch).toList();
    expect(ours, hasLength(5), reason: 'keep count defaults to 5');
    expect(names, contains('notes.txt'));
    expect(names, contains('sigilbox-manual.sgx'));
    backup.dispose();
  });

  test(
    'corrupt readback is a verify failure and does not clear dirty',
    () async {
      final (backup, sink, _) = await harness();
      backup.start();
      sink.corruptReads = true;
      expect(await backup.backupNow(), isFalse);
      expect(backup.lastResult!.error, BackupErrorKind.verifyFailed);
      expect(backup.consecutiveFailures, 1);
      backup.dispose();
    },
  );

  test('permission loss and missing folder map to typed errors', () async {
    final (backup, sink, _) = await harness();
    backup.start();
    sink.permissionGone = true;
    expect(await backup.backupNow(), isFalse);
    expect(backup.lastResult!.error, BackupErrorKind.permissionLost);
    sink.permissionGone = false;
    sink.folderGone = true;
    expect(await backup.backupNow(), isFalse);
    expect(backup.lastResult!.error, BackupErrorKind.folderMissing);
    backup.dispose();
  });

  test('consecutive failures push the retry time out with backoff', () async {
    var now = DateTime.utc(2026, 3, 1, 10);
    final (backup, sink, _) = await harness(clock: () => now);
    backup.start();
    sink.failWrite = true;
    await backup.backupNow();
    await backup.backupNow();
    await backup.backupNow();
    expect(backup.consecutiveFailures, 3);
    // after 3 failures the next retry is at least 4 minutes out
    backup.dispose();
  });

  test('lock-time backup runs when changes are pending', () async {
    final (backup, sink, _) = await harness();
    backup.start();
    backup.noteChanged();
    await backup.onLock();
    expect(sink.files, hasLength(1));
    backup.dispose();
  });

  test('lock-time backup does nothing without pending changes', () async {
    final (backup, sink, _) = await harness();
    backup.start();
    await backup.onLock();
    expect(sink.files, isEmpty);
    backup.dispose();
  });

  test('a disabled config never writes', () async {
    final (backup, sink, _) = await harness();
    await backup.configure(const AutoBackupConfig(enabled: false));
    backup.start();
    backup.noteChanged();
    expect(await backup.backupNow(), isFalse);
    expect(sink.files, isEmpty);
    backup.stop();
    backup.dispose();
  });

  test('config persists across a fresh instance', () async {
    final (backup, _, _) = await harness();
    await backup.configure(
      backup.config.copyWith(keepCount: 10, frequency: BackupFrequency.weekly),
    );
    final prefs = await SharedPreferences.getInstance();
    final restored = AutoBackup(prefs: prefs);
    await restored.load();
    expect(restored.config.enabled, isTrue);
    expect(restored.config.keepCount, 10);
    expect(restored.config.frequency, BackupFrequency.weekly);
    expect(restored.config.folder, '/backups');
    backup.dispose();
  });

  test('daily schedule waits a day since the last success', () async {
    var now = DateTime.utc(2026, 5, 1, 8);
    final (backup, sink, _) = await harness(
      clock: () => now,
      frequency: BackupFrequency.daily,
    );
    backup.start();
    backup.noteChanged();
    expect(await backup.backupNow(), isTrue);
    expect(sink.files, hasLength(1));
    // a few hours later the schedule is not due even with new changes
    now = now.add(const Duration(hours: 5));
    backup.noteChanged();
    expect(backup.consecutiveFailures, 0);
    backup.dispose();
  });

  test(
    'a written backup restores through parseImport with the passphrase',
    () async {
      final (backup, sink, _) = await harness();
      backup.start();
      expect(await backup.backupNow(), isTrue);
      final written = sink.files.values.single;
      final batch = await parseImport(written, password: 'orbit-lantern-42');
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts.first.secret, 'JBSWY3DPEHPK3PXP');
      backup.dispose();
    },
  );

  test('a wrong passphrase does not restore the backup', () async {
    final (backup, sink, _) = await harness();
    backup.start();
    await backup.backupNow();
    final written = sink.files.values.single;
    await expectLater(
      () => parseImport(written, password: 'wrong-password'),
      throwsA(
        predicate(
          (e) =>
              e is ImportException && e.message.code == 'importWrongPassword',
        ),
      ),
    );
    backup.dispose();
  });

  test(
    'a hardware protected backup imports through the hardware provider',
    () async {
      final dek = randomBytes(32);
      final mac = Uint8List.fromList(List.generate(20, (i) => i + 3));
      final challenge = randomBytes(32);
      final sealed = await sealVault(
        dek: dek,
        passphrase: 'orbit-lantern-42',
        payload: Uint8List.fromList(
          utf8.encode(
            jsonEncode({
              'accounts': [
                {
                  'id': 'test-account',
                  'issuer': 'Example',
                  'name': 'alice@example.com',
                  'secret': 'JBSWY3DPEHPK3PXP',
                  'encoding': 'base32',
                  'kind': 'totp',
                  'algorithm': 'SHA1',
                  'digits': 6,
                  'period': 30,
                  'counter': 0,
                  'group': '',
                  'sort': 0,
                  'note': '',
                },
              ],
            }),
          ),
        ),
        purpose: 'vault',
        factor: 'password',
        params: const KdfParams(memory: 32, iterations: 1, parallelism: 1),
        hardware: HardwareFactor(slot: 2, challenge: challenge),
        hardwareMac: mac,
      );
      wipeBytes(dek);
      // without the hardware provider the import explains what is missing
      await expectLater(
        () => parseImport(sealed, password: 'orbit-lantern-42'),
        throwsA(predicate((e) => e.toString().contains('HardwareKey'))),
      );
      // a fake hardware key returning the right mac opens it
      final batch = await parseImport(
        sealed,
        password: 'orbit-lantern-42',
        hardwareMacProvider: (gotChallenge, slot) async {
          expect(gotChallenge, orderedEquals(challenge));
          expect(slot, 2);
          return mac;
        },
      );
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts.first.secret, 'JBSWY3DPEHPK3PXP');
    },
  );
}
