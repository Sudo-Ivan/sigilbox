// End-to-end proof that the TypeScript extension client and the Dart bridge
// server interoperate: real handshake, real encryption, real pairing code,
// real find and code round trip. Skipped automatically when node or the
// built interop client is missing.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/sync/sync_transport.dart';

class _Host implements BridgeHost {
  BridgeConfig config = BridgeConfig.empty;
  List<Account> accounts = [];

  @override
  bool get isUnlocked => true;
  @override
  bool get appActive => true;
  @override
  BridgeConfig get bridgeConfig => config;
  @override
  Future<void> updateBridgeConfig(BridgeConfig next) async {
    config = next;
  }

  @override
  Account? bridgeAccount(String id) {
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  @override
  List<Account> accountsForBridge() => accounts;
  @override
  String? bridgeCodeFor(String id) => '123456';
  @override
  int bridgeValidFor(String id) => 17;
  @override
  Future<void> advanceBridgeHotp(String id) async {}
  @override
  Future<void> saveBridgeAccount(Account account) async {
    accounts = [for (final a in accounts) a.id == account.id ? account : a];
  }

  @override
  bool lanNetworkTrusted(String fingerprint) => false;
  @override
  void bridgePromptAlert() {}
}

class _Probe implements NetworkProbe {
  @override
  Future<NetworkState> current() async => NetworkState.none;
  @override
  Stream<NetworkState> get changes => const Stream.empty();

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'typescript client pairs, finds and fills against the dart server',
    () async {
      final interop = File('extension/dist/node/interop.mjs');
      if (!interop.existsSync()) {
        markTestSkipped(
          'interop bundle missing, run npm run build in extension/',
        );
        return;
      }
      final node = await Process.run('node', ['--version']);
      if (node.exitCode != 0) {
        markTestSkipped('node missing');
        return;
      }
      final host = _Host();
      host.accounts = [
        normalizeDraft(
          id: 'acc1',
          issuer: 'GitHub',
          name: 'ivan',
          secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
          kind: OtpKind.totp,
          algorithm: OtpAlgorithm.sha1,
          digits: 6,
          period: 30,
          counter: 0,
          group: '',
          sort: 0,
          note: '',
          domains: const ['github.com'],
        ),
      ];
      await host.updateBridgeConfig(
        host.config.copyWith(enabled: true, local: true, port: 0),
      );
      final service = BridgeService(
        host: host,
        probeFactory: () => _Probe(),
        idleTimeout: const Duration(minutes: 5),
        promptTimeout: const Duration(seconds: 30),
      );
      await service.start();
      addTearDown(() async {
        await service.stop();
      });
      final port = service.localPort!;
      final offer = await service.hostPairing();
      // Auto-approve the code prompt the way a user would.
      final approver = Timer.periodic(const Duration(milliseconds: 150), (_) {
        service.pendingPrompt?.approve();
        if (offer.confirmationNumber != null) offer.confirm(true);
      });
      addTearDown(approver.cancel);
      final result = await Process.run('node', [
        'extension/dist/node/interop.mjs',
        '$port',
        offer.words.join('-'),
      ]).timeout(const Duration(seconds: 30));
      final line = (result.stdout as String).trim();
      expect(result.stderr as String, isEmpty, reason: line);
      final out = jsonDecode(line) as Map;
      expect(out['error'], isNull, reason: line);
      expect(out['confirmation'], isNotNull);
      expect(out['confirmation'], offer.confirmationNumber);
      expect(out['state'], 'unlocked');
      final candidates = out['candidates'] as List;
      expect(candidates, hasLength(1));
      expect(candidates.first['issuer'], 'GitHub');
      expect(candidates.first['linked'], isTrue);
      expect(out['code'], '123456');
      // The browser is now paired on the app side.
      expect(host.config.browsers, hasLength(1));
      expect(host.config.browsers.first.name, contains('interop'));
    },
    timeout: const Timeout(Duration(seconds: 60)),
    tags: 'interop',
  );
}
