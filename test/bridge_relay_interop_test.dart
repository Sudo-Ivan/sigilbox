// Three-party interop: the TypeScript extension client talks to the real
// Dart bridge server through the real TypeScript relay. Skipped when node or
// the built clients are missing.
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
  Future<void> saveBridgeAccount(Account account) async {}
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
}

Future<int> freePort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'typescript client reaches the dart server through the real relay',
    () async {
      final interop = File('extension/dist/node/interop.mjs');
      final relay = File('relay/src/server.ts');
      if (!interop.existsSync() || !relay.existsSync()) {
        markTestSkipped('builds missing');
        return;
      }
      final node = await Process.run('node', ['--version']);
      if (node.exitCode != 0) {
        markTestSkipped('node missing');
        return;
      }
      final relayPort = await freePort();
      final relayProcess = await Process.start(
        'node',
        ['--experimental-strip-types', 'relay/src/server.ts'],
        environment: {
          'PORT': '$relayPort',
          'HOST': '127.0.0.1',
          'PATH': Platform.environment['PATH'] ?? '',
        },
        workingDirectory: Directory.current.path,
        mode: ProcessStartMode.normal,
      );
      addTearDown(() => relayProcess.kill());
      await Future<void>.delayed(const Duration(seconds: 2));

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
        host.config.copyWith(
          enabled: true,
          local: true,
          relay: true,
          relayUrl: 'ws://127.0.0.1:$relayPort',
          port: 0,
        ),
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
      final offer = await service.hostPairing();
      final approver = Timer.periodic(const Duration(milliseconds: 150), (_) {
        service.pendingPrompt?.approve();
        if (offer.confirmationNumber != null) offer.confirm(true);
      });
      addTearDown(approver.cancel);
      // The TS client must reach the app over the relay room. The room id
      // comes from the pairing material, so pairing itself goes through the
      // relay too: pass the relay base URL as the address.
      final relayBase = 'ws://127.0.0.1:$relayPort';
      final localPort = service.localPort!;
      final result = await Process.run(
        'node',
        [
          'extension/dist/node/interop.mjs',
          '$localPort',
          offer.words.join('-'),
          'relay',
          relayBase,
        ],
      ).timeout(const Duration(seconds: 45));
      final line = (result.stdout as String).trim();
      final out = jsonDecode(line.isEmpty ? '{}' : line) as Map;
      expect(out['error'], isNull, reason: '$line stderr: ${result.stderr}');
      expect(out['confirmation'], offer.confirmationNumber);
      final candidates = out['candidates'] as List;
      expect(candidates, hasLength(1));
      expect(out['code'], '123456');
    },
    timeout: const Timeout(Duration(seconds: 90)),
    tags: 'interop',
  );
}
