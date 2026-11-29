import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  Future<VaultController> open() async {
    final controller = VaultController(
      file: _MemoryVault(),
      keys: _QuietKeys(),
    );
    expect(
      await controller.create(passphrase: '246810', factor: 'pin'),
      isNull,
    );
    return controller;
  }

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

  test('edits stamp modified and deletes write tombstones', () async {
    final controller = await open();
    await controller.saveAccount(draft('one'));
    expect(controller.accounts.single.modified, greaterThan(0));
    final id = controller.accounts.single.id;
    await controller.deleteAccount(id);
    expect(controller.snapshotForSync().tombstones[id], greaterThan(0));
    controller.dispose();
  });

  test('tombstones and sync config survive a lock cycle', () async {
    final file = _MemoryVault();
    final keys = _QuietKeys();
    final controller = VaultController(file: file, keys: keys);
    expect(
      await controller.create(passphrase: '246810', factor: 'pin'),
      isNull,
    );
    await controller.saveAccount(draft('one'));
    final id = controller.accounts.single.id;
    await controller.deleteAccount(id);
    await controller.updateSyncConfig(
      const SyncConfig(enabled: true, deviceName: 'pixel'),
    );
    expect(controller.syncConfig.identity, isNotNull);
    expect(controller.syncConfig.deviceId, hasLength(16));
    final deviceId = controller.syncConfig.deviceId;
    controller.lock();

    final again = VaultController(file: file, keys: keys);
    await again.boot();
    expect(await again.unlock('246810'), UnlockResult.ok);
    expect(again.snapshotForSync().tombstones[id], greaterThan(0));
    expect(again.syncConfig.enabled, isTrue);
    expect(again.syncConfig.deviceName, 'pixel');
    expect(again.syncConfig.deviceId, deviceId);
    controller.dispose();
    again.dispose();
  });

  test('snapshot digest changes with content', () async {
    final controller = await open();
    final before = controller.snapshotForSync().digest;
    await controller.saveAccount(draft('one'));
    expect(controller.snapshotForSync().digest, isNot(before));
    controller.dispose();
  });

  test(
    'applySyncMerge adds and updates without restamping remote values',
    () async {
      final controller = await open();
      await controller.saveAccount(draft('one'));
      final local = controller.accounts.single;
      final remote = draft('two').copyWith(modified: 1000, sort: 0);
      final report = await controller.applySyncMerge(
        SyncSnapshot(
          accounts: [
            local.copyWith(modified: local.modified),
            remote,
          ],
          tombstones: {},
        ),
      );
      expect(report.outcome, SyncOutcome.applied);
      expect(report.added, 1);
      final added = controller.accounts.firstWhere((a) => a.id == remote.id);
      expect(added.modified, 1000);
      expect(added.sort, 1);
      controller.dispose();
    },
  );

  test('large deletion guard blocks until forced', () async {
    final controller = await open();
    for (var i = 0; i < 8; i++) {
      await controller.saveAccount(draft('a$i'));
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final tombstones = {
      for (final account in controller.accounts) account.id: now + 1000,
    };
    final report = await controller.applySyncMerge(
      SyncSnapshot(accounts: const [], tombstones: tombstones),
    );
    expect(report.outcome, SyncOutcome.needsConfirm);
    expect(controller.accounts, hasLength(8));
    final forced = await controller.applySyncMerge(
      SyncSnapshot(accounts: const [], tombstones: tombstones),
      force: true,
    );
    expect(forced.outcome, SyncOutcome.applied);
    expect(controller.accounts, isEmpty);
    controller.dispose();
  });

  test('backups and seeds never contain the sync block', () async {
    final controller = await open();
    await controller.saveAccount(draft('one'));
    await controller.deleteAccount(controller.accounts.single.id);
    await controller.updateSyncConfig(const SyncConfig(enabled: true));
    final seeds = utf8.decode(controller.buildSeeds());
    expect(seeds.contains('tombstones'), isFalse);
    expect(seeds.contains('sync'), isFalse);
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
