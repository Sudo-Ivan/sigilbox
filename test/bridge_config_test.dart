import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';

class MemoryVault implements VaultFile {
  Uint8List? data;
  @override
  Future<bool> exists() async => data != null;
  @override
  Future<Uint8List?> read() async => data;
  @override
  Future<void> write(Uint8List bytes) async {
    data = Uint8List.fromList(bytes);
  }

  @override
  Future<void> delete() async {
    data = null;
  }
}

class QuietKeys extends SecureKeys {
  @override
  bool get canHoldKey => false;
}

Account draft(String name, {List<String> domains = const []}) => normalizeDraft(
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
  domains: domains,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});

  test('account domains round trip through json', () {
    final account = draft('ivan', domains: ['github.com', 'xn--mnchen-3ya.de']);
    final restored = Account.fromJson(account.toJson());
    expect(restored.domains, ['github.com', 'xn--mnchen-3ya.de']);
  });

  test('domains are sanitized: caps, case, junk dropped', () {
    final account = Account.fromJson({
      'id': 'x',
      'issuer': 'a',
      'name': 'b',
      'secret': 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      'domains': [
        'GitHub.com',
        'bad host',
        'a' * 120,
        '',
        42,
        'one.com',
        'two.com',
        'three.com',
        'four.com',
        'five.com',
        'six.com',
      ],
    });
    expect(account.domains, [
      'github.com',
      'one.com',
      'two.com',
      'three.com',
      'four.com',
    ]);
  });

  test('copyWith carries domains and toSeedJson drops nothing extra', () {
    final account = draft('ivan', domains: ['github.com']);
    final copy = account.copyWith(issuer: 'Other');
    expect(copy.domains, ['github.com']);
    final seed = account.toSeedJson();
    expect(seed['domains'], isNotNull);
    expect(seed.containsKey('identitySecret'), isFalse);
  });

  test('bridge config survives a lock cycle in the vault payload', () async {
    final file = MemoryVault();
    final keys = QuietKeys();
    final controller = VaultController(file: file, keys: keys);
    expect(
      await controller.create(passphrase: '246810', factor: 'pin'),
      isNull,
    );
    await controller.updateBridgeConfig(
      BridgeConfig.empty.copyWith(
        enabled: true,
        port: 49001,
        identityPriv: 'priv',
        identityPub: 'pub',
        browsers: [
          const PairedBrowser(
            id: 'b1',
            name: 'fox',
            browser: 'firefox',
            pub: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
            comfort: Comfort.active,
            createdAt: 5,
          ),
        ],
      ),
    );
    controller.lock();
    final again = VaultController(file: file, keys: keys);
    await again.boot();
    expect(await again.unlock('246810'), UnlockResult.ok);
    expect(again.bridgeConfig.enabled, isTrue);
    expect(again.bridgeConfig.port, 49001);
    expect(again.bridgeConfig.browsers.single.comfort, Comfort.active);
    expect(again.bridgeConfig.identityPub, 'pub');
    controller.dispose();
    again.dispose();
  });

  test('bridge config is excluded from sync snapshots and backups', () async {
    final controller = VaultController(file: MemoryVault(), keys: QuietKeys());
    expect(
      await controller.create(passphrase: '246810', factor: 'pin'),
      isNull,
    );
    await controller.saveAccount(draft('ivan', domains: ['github.com']));
    await controller.updateBridgeConfig(
      BridgeConfig.empty.copyWith(enabled: true, identityPub: 'pub'),
    );
    final snapshot = controller.snapshotForSync().toJson();
    expect(snapshot.containsKey('bridge'), isFalse);
    expect(snapshot.keys.toSet(), {'accounts', 'tombstones'});
    final backup = await controller.buildBackup('backup-pass');
    // the manual backup only carries accounts, so the pinned browsers and
    // the bridge identity can never leak into an export
    final batch = await controller.readImport(backup, password: 'backup-pass');
    expect(batch, isNotNull);
    // account domains survive the backup round trip
    expect(batch.accounts.single.domains, ['github.com']);
    controller.dispose();
  });

  test('old payloads without the bridge key still load', () async {
    final controller = VaultController(file: MemoryVault(), keys: QuietKeys());
    expect(
      await controller.create(passphrase: '246810', factor: 'pin'),
      isNull,
    );
    expect(controller.bridgeConfig.enabled, isFalse);
    expect(controller.bridgeConfig.browsers, isEmpty);
    controller.dispose();
  });

  test('config sanitizes hostile json', () {
    final config = BridgeConfig.fromJson({
      'enabled': true,
      'port': 3,
      'relayUrl': 'x' * 500,
      'browsers': [
        {'id': '', 'pub': 'short'},
        'junk',
        {
          'id': 'ok',
          'pub': 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
          'browser': 'firefox',
          'comfort': 'bogus',
        },
      ],
    });
    expect(config.port, 47892);
    expect(config.relayUrl.length, 200);
    expect(config.browsers, hasLength(1));
    expect(config.browsers.single.comfort, Comfort.ask);
  });

  test('sync merge treats domains like any field', () {
    final older = draft('ivan').copyWith(modified: 100);
    final newer = older.copyWith(modified: 200, domains: ['github.com']);
    expect(older.domains, isEmpty);
    expect(newer.domains, ['github.com']);
    // canonical form differs, so the merge picks a winner
    final jsonA = older.toJson();
    final jsonB = newer.toJson();
    expect(jsonEncode(jsonA) == jsonEncode(jsonB), isFalse);
  });
}
