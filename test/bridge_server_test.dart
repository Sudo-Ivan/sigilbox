import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_server_io.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/bridge/ws_pipe_io.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/sync/pairing_code.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_transport.dart';

Account mkAccount(
  String id, {
  List<String> domains = const [],
  OtpKind kind = OtpKind.totp,
}) {
  return normalizeDraft(
    id: id,
    issuer: 'GitHub',
    name: 'ivan',
    secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
    kind: kind,
    algorithm: OtpAlgorithm.sha1,
    digits: 6,
    period: 30,
    counter: 0,
    group: '',
    sort: 0,
    note: '',
    domains: domains,
  );
}

class TestHost implements BridgeHost {
  bool unlocked = true;
  bool active = true;
  BridgeConfig config = BridgeConfig.empty;
  List<Account> accounts = [];
  int alerts = 0;
  int hotpAdvances = 0;

  @override
  bool get isUnlocked => unlocked;
  @override
  bool get appActive => active;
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
  Future<void> advanceBridgeHotp(String id) async {
    hotpAdvances++;
  }

  @override
  Future<void> saveBridgeAccount(Account account) async {
    accounts = [for (final a in accounts) a.id == account.id ? account : a];
  }

  @override
  bool lanNetworkTrusted(String fingerprint) => false;
  @override
  void bridgePromptAlert() {
    // mirrors _BridgeHostImpl: the system notification only fires when the
    // app is not in front
    if (!active) alerts++;
  }
}

class TestProbe implements NetworkProbe {
  @override
  Future<NetworkState> current() async => NetworkState.none;
  @override
  Stream<NetworkState> get changes => const Stream.empty();

  @override
  void dispose() {}
}

class ExtClient {
  ExtClient(this.channel, this.identity, this.pub, this.pipe);

  final SyncChannel channel;
  final SimpleKeyPair identity;
  final Uint8List pub;
  final SyncPipe pipe;

  final _inbox = StreamController<Map>.broadcast();
  StreamSubscription<Uint8List>? _sub;

  void listen() {
    _sub ??= channel.messages.listen((frame) {
      try {
        final decoded = jsonDecode(utf8.decode(frame));
        if (decoded is Map) _inbox.add(decoded);
      } catch (_) {}
    });
  }

  Future<Map> next({Duration timeout = const Duration(seconds: 5)}) async {
    final iter = StreamIterator(_inbox.stream);
    try {
      if (!await iter.moveNext().timeout(timeout)) {
        throw TimeoutException('no message');
      }
      return iter.current;
    } finally {
      unawaited(iter.cancel());
    }
  }

  Future<void> sendMsg(Object? json) async {
    await channel.send(Uint8List.fromList(utf8.encode(jsonEncode(json))));
  }

  Future<void> close() async {
    await channel.close();
  }
}

Future<ExtClient> connectExt(
  int port, {
  SimpleKeyPair? identity,
  Uint8List? pinnedPub,
  Uint8List? psk,
  String origin = 'chrome-extension://abcdef',
}) async {
  final id = identity ?? await Ed25519().newKeyPair();
  final pub = Uint8List.fromList((await id.extractPublicKey()).bytes);
  final socket = await WebSocket.connect(
    'ws://127.0.0.1:$port/',
    headers: {'origin': origin},
  );
  final pipe = WsPipe(socket)..start();
  final channel = await syncHandshake(
    pipe: pipe,
    initiator: true,
    identity: id,
    pinnedPeerPub: psk == null ? pinnedPub : null,
    psk: psk,
    label: bridgeChannelLabel,
  );
  final client = ExtClient(channel, id, pub, pipe);
  client.listen();
  return client;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHost host;
  late BridgeService service;

  Future<BridgeService> startService({
    BridgeConfig? config,
    Duration? idle,
    Duration? prompt,
  }) async {
    service = BridgeService(
      host: host,
      probeFactory: () => TestProbe(),
      idleTimeout: idle ?? const Duration(minutes: 5),
      promptTimeout: prompt ?? const Duration(seconds: 30),
    );
    await service.start();
    return service;
  }

  Future<int> enableWithPort() async {
    await host.updateBridgeConfig(
      host.config.copyWith(enabled: true, local: true, port: 0),
    );
    return 0;
  }

  setUp(() {
    host = TestHost();
  });

  tearDown(() async {
    await service.stop();
  });

  Future<({PairedBrowser browser, Uint8List pub, SimpleKeyPair identity})>
  pairBrowser(String name) async {
    final identity = await Ed25519().newKeyPair();
    final pub = Uint8List.fromList((await identity.extractPublicKey()).bytes);
    final browser = PairedBrowser(
      id: 'b$name',
      name: name,
      browser: 'firefox',
      pub: base64Encode(pub),
      comfort: Comfort.ask,
      createdAt: 1,
    );
    await host.updateBridgeConfig(host.config.copyWith(browsers: [browser]));
    return (browser: browser, pub: pub, identity: identity);
  }

  test('pairing over loopback succeeds with confirm', () async {
    await enableWithPort();
    await startService();
    final port = service.localPort!;
    final offer = await service.hostPairing();
    final wordlist = await loadPairingWordlist();
    final secret = decodePairingWords(offer.words, wordlist);
    final psk = await pairingPsk(secret);

    final events = <BridgePairingEvent>[];
    final sub = offer.events.listen(events.add);

    final client = await connectExt(port, psk: psk);
    await client.sendMsg({
      't': 'hello',
      'ver': 1,
      'browser': 'firefox',
      'name': 'fox',
    });
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(
      events.any((e) => e.type == BridgePairingEventType.connected),
      isTrue,
    );
    expect(offer.confirmationNumber, isNotNull);
    offer.confirm(true);
    final hello = await client.next();
    expect(hello['t'], 'hello');
    expect(hello['state'], 'unlocked');
    expect(hello['comfort'], 'ask');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(host.config.browsers, hasLength(1));
    expect(host.config.browsers.single.name, 'fox');
    expect(host.config.browsers.single.comfort, Comfort.ask);
    expect(
      events.any((e) => e.type == BridgePairingEventType.succeeded),
      isTrue,
    );
    await client.close();
    await sub.cancel();
  });

  test('pairing with wrong code fails the handshake', () async {
    await enableWithPort();
    await startService();
    final port = service.localPort!;
    final offer = await service.hostPairing();
    final wrongPsk = await pairingPsk(
      Uint8List.fromList([3, ...List.filled(8, 1)]),
    );
    Object? error;
    try {
      final client = await connectExt(port, psk: wrongPsk);
      await client.close();
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    unawaited(offer.cancel());
  });

  test('missing or http origin is rejected', () async {
    await enableWithPort();
    await startService();
    final port = service.localPort!;
    Object? error;
    try {
      await WebSocket.connect('ws://127.0.0.1:$port/');
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    error = null;
    try {
      await WebSocket.connect(
        'ws://127.0.0.1:$port/',
        headers: {'origin': 'https://evil.example'},
      );
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    error = null;
    try {
      final socket = await WebSocket.connect(
        'ws://127.0.0.1:$port/',
        headers: {'origin': 'moz-extension://abcdef'},
      );
      await socket.close();
    } catch (e) {
      error = e;
    }
    expect(error, isNull);
  });

  test('unknown pinned key is rejected', () async {
    await enableWithPort();
    await pairBrowser('known');
    await startService();
    final port = service.localPort!;
    final stranger = await Ed25519().newKeyPair();
    Object? error;
    try {
      final client = await connectExt(port, identity: stranger);
      await client.close();
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
  });

  test('session cap rejects the fifth connection', () async {
    final server = await IoBridgeServer.bind('127.0.0.1', 0);
    final sockets = <WebSocket>[];
    for (var i = 0; i < 4; i++) {
      sockets.add(
        await WebSocket.connect(
          'ws://127.0.0.1:${server.port}/',
          headers: {'origin': 'chrome-extension://abcdef'},
        ),
      );
    }
    Object? error;
    try {
      sockets.add(
        await WebSocket.connect(
          'ws://127.0.0.1:${server.port}/',
          headers: {'origin': 'chrome-extension://abcdef'},
        ),
      );
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    for (final socket in sockets) {
      unawaited(socket.close());
    }
    await server.close();
  });

  test('oversize message closes the session', () async {
    await enableWithPort();
    final pairing = await pairBrowser('fox');
    await startService();
    final port = service.localPort!;
    final appPub = base64Decode(host.config.identityPub);
    final client = await connectExt(
      port,
      identity: pairing.identity,
      pinnedPub: Uint8List.fromList(appPub),
    );
    await client.sendMsg({
      't': 'hello',
      'ver': 1,
      'browser': 'firefox',
      'name': 'fox',
    });
    await client.next();
    expect(service.sessionCount, 1);
    await client.sendMsg({'t': 'ping', 'pad': 'x' * 70000});
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.sessionCount > 0 && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(service.sessionCount, 0);
  });

  test('idle timeout closes quiet sessions', () async {
    await enableWithPort();
    final pairing = await pairBrowser('fox');
    await startService(idle: const Duration(seconds: 2));
    final port = service.localPort!;
    final appPub = base64Decode(host.config.identityPub);
    final client = await connectExt(
      port,
      identity: pairing.identity,
      pinnedPub: Uint8List.fromList(appPub),
    );
    await client.sendMsg({
      't': 'hello',
      'ver': 1,
      'browser': 'firefox',
      'name': 'fox',
    });
    await client.next();
    expect(service.sessionCount, 1);
    final deadline = DateTime.now().add(const Duration(seconds: 6));
    while (service.sessionCount > 0 && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(service.sessionCount, 0);
  });

  Future<ExtClient> pairedClient({
    String name = 'fox',
    Comfort comfort = Comfort.ask,
    List<Account>? accounts,
  }) async {
    await enableWithPort();
    final pairing = await pairBrowser(name);
    if (accounts != null) host.accounts = accounts;
    await startService();
    final config = host.config;
    await host.updateBridgeConfig(
      config.copyWith(
        browsers: [
          for (final b in config.browsers) b.copyWith(comfort: comfort),
        ],
      ),
    );
    final port = service.localPort!;
    final appPub = base64Decode(host.config.identityPub);
    final client = await connectExt(
      port,
      identity: pairing.identity,
      pinnedPub: Uint8List.fromList(appPub),
    );
    await client.sendMsg({
      't': 'hello',
      'ver': 1,
      'browser': 'firefox',
      'name': name,
    });
    await client.next();
    return client;
  }

  test('locked vault denies code requests', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(accounts: [account]);
    host.unlocked = false;
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://github.com',
    });
    final reply = await client.next();
    expect(reply['t'], 'denied');
    expect(reply['reason'], 'locked');
    await client.close();
  });

  test('find returns only linked accounts', () async {
    final linked = mkAccount('a1', domains: ['github.com']);
    final other = mkAccount('a2', domains: ['gitlab.com']);
    final plain = mkAccount('a3');
    final client = await pairedClient(accounts: [linked, other, plain]);
    await client.sendMsg({'t': 'find', 'origin': 'https://github.com'});
    final reply = await client.next();
    expect(reply['t'], 'candidates');
    final items = reply['items'] as List;
    expect(items, hasLength(1));
    expect(items.single['id'], 'a1');
    await client.sendMsg({'t': 'find', 'origin': 'https://unrelated.example'});
    final empty = await client.next();
    expect((empty['items'] as List), isEmpty);
    expect(empty['canLink'], isTrue);
    await client.close();
  });

  test('code flow with ask comfort uses the prompt', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(accounts: [account]);
    unawaited(
      client.sendMsg({'t': 'code', 'id': 'a1', 'origin': 'https://github.com'}),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(service.pendingPrompt, isNotNull);
    expect(service.pendingPrompt!.host, 'github.com');
    expect(host.alerts, 0);
    service.pendingPrompt!.approve();
    final reply = await client.next();
    expect(reply['t'], 'code');
    expect(reply['code'], '123456');
    expect(reply['validFor'], 17);
    expect(service.audit.first.result, 'codeServed');
    await client.close();
  });

  test('unlinking during approval denies the pending code', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(accounts: [account]);
    unawaited(
      client.sendMsg({'t': 'code', 'id': 'a1', 'origin': 'https://github.com'}),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(service.pendingPrompt, isNotNull);
    host.accounts = [mkAccount('a1')];
    service.pendingPrompt!.approve();
    final reply = await client.next();
    expect(reply['t'], 'denied');
    expect(reply['reason'], 'unlinked');
    await client.close();
  });

  test('prompts show the stored browser name, not the one in hello', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    await enableWithPort();
    final pairing = await pairBrowser('fox');
    host.accounts = [account];
    await startService();
    final appPub = base64Decode(host.config.identityPub);
    final client = await connectExt(
      service.localPort!,
      identity: pairing.identity,
      pinnedPub: Uint8List.fromList(appPub),
    );
    await client.sendMsg({
      't': 'hello',
      'ver': 1,
      'browser': 'firefox',
      'name': 'Your Bank',
    });
    await client.next();
    unawaited(
      client.sendMsg({'t': 'code', 'id': 'a1', 'origin': 'https://github.com'}),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(service.pendingPrompt!.browserName, 'fox');
    service.pendingPrompt!.decline();
    await client.next();
    await client.close();
  });

  test('declined prompt denies', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(accounts: [account]);
    unawaited(
      client.sendMsg({'t': 'code', 'id': 'a1', 'origin': 'https://github.com'}),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    service.pendingPrompt!.decline();
    final reply = await client.next();
    expect(reply['reason'], 'declined');
    await client.close();
  });

  test('unlocked comfort auto-approves without a prompt', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://github.com',
    });
    final reply = await client.next();
    expect(reply['t'], 'code');
    expect(service.pendingPrompt, isNull);
    await client.close();
  });

  test('active comfort denies while the app is inactive', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.active,
    );
    host.active = false;
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://github.com',
    });
    final reply = await client.next();
    expect(reply['reason'], 'inactive');
    host.active = true;
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://github.com',
    });
    final ok = await client.next();
    expect(ok['t'], 'code');
    await client.close();
  });

  test('subdomain of a linked host is served', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://gist.github.com',
    });
    final reply = await client.next();
    expect(reply['t'], 'code');
    await client.close();
  });

  test('unlinked origin is never served', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://evil-github.com',
    });
    final reply = await client.next();
    expect(reply['reason'], 'unlinked');
    await client.close();
  });

  test('hotp requires approval and advances the counter', () async {
    final account = mkAccount(
      'a1',
      domains: ['github.com'],
      kind: OtpKind.hotp,
    );
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    unawaited(
      client.sendMsg({'t': 'code', 'id': 'a1', 'origin': 'https://github.com'}),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(service.pendingPrompt, isNotNull);
    service.pendingPrompt!.approve();
    final reply = await client.next();
    expect(reply['t'], 'code');
    expect(host.hotpAdvances, 1);
    await client.close();
  });

  test('rate limit kicks in after five code requests', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    for (var i = 0; i < 5; i++) {
      await client.sendMsg({
        't': 'code',
        'id': 'a1',
        'origin': 'https://github.com',
      });
      final reply = await client.next();
      expect(reply['t'], 'code');
    }
    await client.sendMsg({
      't': 'code',
      'id': 'a1',
      'origin': 'https://github.com',
    });
    final reply = await client.next();
    expect(reply['t'], 'denied');
    expect(reply['reason'], 'rate');
    await client.close();
  });

  test('link flow stores the domain on approval', () async {
    final account = mkAccount('a1');
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    unawaited(
      client.sendMsg({
        't': 'link',
        'account': 'a1',
        'origin': 'https://github.com',
      }),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final prompt = service.pendingPrompt!;
    expect(prompt.kind, BridgePromptKind.link);
    expect(prompt.candidates, hasLength(1));
    prompt.approve('a1');
    final reply = await client.next();
    expect(reply['t'], 'linked');
    expect(reply['account'], 'a1');
    expect(reply['issuer'], isNotNull);
    expect(host.bridgeAccount('a1')!.domains, ['github.com']);
    await client.close();
  });

  test('link declined stores nothing', () async {
    final account = mkAccount('a1');
    final client = await pairedClient(
      accounts: [account],
      comfort: Comfort.unlocked,
    );
    unawaited(
      client.sendMsg({'t': 'link', 'id': 'a1', 'origin': 'https://github.com'}),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.pendingPrompt == null && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    service.pendingPrompt!.decline();
    final reply = await client.next();
    expect(reply['t'], 'denied');
    expect(host.bridgeAccount('a1')!.domains, isEmpty);
    await client.close();
  });

  test('forget browser closes its session', () async {
    final account = mkAccount('a1', domains: ['github.com']);
    await pairedClient(accounts: [account]);
    expect(service.sessionCount, 1);
    await service.forgetBrowser(host.config.browsers.single.id);
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (service.sessionCount > 0 && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(service.sessionCount, 0);
    expect(host.config.browsers, isEmpty);
  });
}
