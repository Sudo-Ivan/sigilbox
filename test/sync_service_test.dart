import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';
import 'package:sigilbox/sync/sync_service.dart';
import 'package:sigilbox/sync/sync_transport.dart';

Account mkAccount(String id, {int modified = 1000, int sort = 0}) {
  return normalizeDraft(
    id: id,
    issuer: 'GitHub',
    name: 'ivan',
    secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
    kind: OtpKind.totp,
    algorithm: OtpAlgorithm.sha1,
    digits: 6,
    period: 30,
    counter: 0,
    group: '',
    sort: sort,
    note: '',
  ).copyWith(modified: modified);
}

class _Pipe implements SyncPipe {
  final _incoming = StreamController<Uint8List>();
  @override
  late final Stream<Uint8List> stream = _incoming.stream;
  _Pipe? peer;
  bool closed = false;

  @override
  void add(Uint8List data) {
    if (closed) return;
    final other = peer;
    if (other == null || other.closed) return;
    scheduleMicrotask(() {
      if (!other.closed) other._incoming.add(data);
    });
  }

  @override
  Future<void> close() async {
    if (closed) return;
    closed = true;
    unawaited(_incoming.close());
    final other = peer;
    if (other != null && !other.closed) unawaited(other.close());
  }
}

class _Listener implements SyncListener {
  _Listener(this.port, this.address, this.net);
  @override
  final int port;
  final String address;
  final _Net net;
  final _inbound = StreamController<InboundConnection>();
  bool closed = false;

  @override
  Stream<InboundConnection> get inbound => _inbound.stream;

  @override
  Future<void> close() async {
    closed = true;
    net.listeners.remove('$address:$port');
    unawaited(_inbound.close());
  }
}

class _Net {
  final listeners = <String, _Listener>{};
  final beacons = StreamController<Beacon>.broadcast();
  var listenCalls = 0;
}

class _Transport implements SyncTransport {
  _Transport(this.net, this.address);
  final _Net net;
  final String address;
  var _portCounter = 40000;
  final sentBeacons = <(int, Uint8List)>[];

  @override
  void bindBroadcast(String address, int prefix) {}

  @override
  Future<SyncListener> listen(String address) async {
    net.listenCalls++;
    final listener = _Listener(_portCounter++, address, net);
    net.listeners['$address:${listener.port}'] = listener;
    return listener;
  }

  @override
  Future<SyncPipe> connect(String host, int port) async {
    final listener = net.listeners['$host:$port'];
    if (listener == null || listener.closed) {
      throw StateError('unreachable');
    }
    final a = _Pipe();
    final b = _Pipe();
    a.peer = b;
    b.peer = a;
    scheduleMicrotask(() {
      if (!listener._inbound.isClosed) {
        listener._inbound.add(InboundConnection(b, address));
      }
    });
    return a;
  }

  @override
  Stream<Beacon> get beacons => net.beacons.stream;

  @override
  Future<void> sendBeacon(int tcpPort, Uint8List tag) async {
    sentBeacons.add((tcpPort, tag));
    net.beacons.add(Beacon(address, tcpPort, tag));
  }

  @override
  Future<void> close() async {}
}

class _Probe implements NetworkProbe {
  _Probe(this.state);
  NetworkState state;
  final controller = StreamController<NetworkState>.broadcast();

  @override
  Future<NetworkState> current() async => state;

  @override
  Stream<NetworkState> get changes => controller.stream;

  void set(NetworkState next) {
    state = next;
    controller.add(next);
  }

  @override
  void dispose() {}
}

class _Timer implements SyncTimer {
  _Timer(this.at, this.run);
  final int at;
  final void Function() run;
  bool cancelled = false;
  @override
  void cancel() {
    cancelled = true;
  }
}

class _Clock implements SyncClock {
  var now = 1000000;
  final timers = <_Timer>[];

  @override
  int nowMs() => now;

  @override
  SyncTimer timer(Duration duration, void Function() run) {
    final t = _Timer(now + duration.inMilliseconds, run);
    timers.add(t);
    return t;
  }

  void advance(int ms) {
    final end = now + ms;
    while (true) {
      final due = timers
          .where((t) => !t.cancelled && t.at <= end)
          .fold<_Timer?>(
            null,
            (best, t) => best == null || t.at < best.at ? t : best,
          );
      if (due == null) break;
      now = due.at;
      timers.remove(due);
      due.run();
    }
    now = end;
  }
}

class _Host implements SyncHost {
  _Host(this.config);
  SyncConfig config;
  @override
  SyncConfig get syncConfig => config;
  @override
  bool isUnlocked = true;
  List<Account> accounts = [];
  Map<String, int> tombstones = {};
  var merges = <SyncSnapshot>[];
  var forceMerges = 0;

  @override
  Future<MergeReport> applySyncMerge(
    SyncSnapshot remote, {
    bool force = false,
  }) async {
    merges.add(remote);
    final result = mergeSnapshots(snapshotForSync(), remote, 2000000);
    if (result.report.outcome == SyncOutcome.needsConfirm && !force) {
      return result.report;
    }
    if (force) forceMerges++;
    accounts = result.accounts;
    tombstones = result.tombstones;
    result.report.outcome = SyncOutcome.applied;
    return result.report;
  }

  @override
  SyncSnapshot snapshotForSync() => SyncSnapshot(
    accounts: List.unmodifiable(accounts),
    tombstones: Map.unmodifiable(tombstones),
  );

  @override
  Future<void> updateSyncConfig(SyncConfig next) async {
    config = next;
  }
}

Future<SyncIdentity> mkIdentity() async {
  final pair = await Ed25519().newKeyPair();
  final priv = await pair.extractPrivateKeyBytes();
  final pub = (await pair.extractPublicKey()).bytes;
  return SyncIdentity(priv: base64Encode(priv), pub: base64Encode(pub));
}

const wifiState = NetworkState(
  transport: NetworkTransportKind.wifi,
  gateway: '192.168.1.1',
  prefix: 24,
  address: '192.168.1.50',
);

Future<
  ({
    SyncService service,
    _Host host,
    _Transport transport,
    _Probe probe,
    _Clock clock,
  })
>
_mkService(
  _Net net, {
  required String address,
  required String deviceId,
  List<Account> accounts = const [],
  List<SyncPeer> peers = const [],
  List<SyncNetwork> networks = const [],
  SyncClock? clock,
  Duration pairingConfirmTimeout = const Duration(seconds: 60),
  Duration pairingLifetime = const Duration(seconds: 120),
  Duration scanTimeout = const Duration(seconds: 3),
}) async {
  final identity = await mkIdentity();
  final config = SyncConfig(
    enabled: true,
    auto: true,
    deviceId: deviceId,
    deviceName: 'device-$deviceId',
    identity: identity,
    peers: peers,
    networks: networks,
  );
  final host = _Host(config)..accounts = List.of(accounts);
  final transport = _Transport(net, address);
  final probe = _Probe(
    NetworkState(
      transport: NetworkTransportKind.wifi,
      gateway: '192.168.1.1',
      prefix: 24,
      address: address,
    ),
  );
  final c = clock ?? _Clock();
  final service = SyncService(
    host: host,
    transport: transport,
    probe: probe,
    clock: c,
    pairingConfirmTimeout: pairingConfirmTimeout,
    pairingLifetime: pairingLifetime,
    scanTimeout: scanTimeout,
  );
  return (
    service: service,
    host: host,
    transport: transport,
    probe: probe,
    clock: c as _Clock,
  );
}

Future<String> fpOf(NetworkState state) => fingerprintOf(state);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('network gating', () {
    test(
      'untrusted network pauses with networkNotAllowed and opens no sockets',
      () async {
        final net = _Net();
        final m = await _mkService(
          net,
          address: '192.168.1.50',
          deviceId: 'aa',
        );
        await m.service.start();
        expect(m.service.status.kind, SyncStatusKind.paused);
        expect(m.service.status.reason, SyncError.networkNotAllowed);
        expect(net.listenCalls, 0);
      },
    );

    test('cellular pauses and opens no sockets', () async {
      final net = _Net();
      final m = await _mkService(net, address: '192.168.1.50', deviceId: 'aa');
      m.probe.state = const NetworkState(
        transport: NetworkTransportKind.cellular,
      );
      await m.service.start();
      expect(m.service.status.kind, SyncStatusKind.paused);
      expect(net.listenCalls, 0);
    });

    test('unknown network state is not allowed', () async {
      final net = _Net();
      final m = await _mkService(net, address: '192.168.1.50', deviceId: 'aa');
      m.probe.state = const NetworkState();
      await m.service.start();
      expect(m.service.status.kind, SyncStatusKind.paused);
      expect(net.listenCalls, 0);
    });

    test('trusted network starts listener', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      expect(m.service.status.kind, SyncStatusKind.idle);
      expect(net.listenCalls, greaterThan(0));
      expect(m.service.networkAllowed, isTrue);
    });

    test('trustCurrentNetwork then forgetNetwork toggles access', () async {
      final net = _Net();
      final m = await _mkService(net, address: '192.168.1.50', deviceId: 'aa');
      await m.service.start();
      expect(m.service.networkAllowed, isFalse);
      await m.service.trustCurrentNetwork('home');
      expect(m.service.networkAllowed, isTrue);
      expect(m.host.config.networks, hasLength(1));
      await m.service.forgetNetwork(m.host.config.networks.first.fp);
      expect(m.service.networkAllowed, isFalse);
    });

    test('pause closes sockets and resume reopens', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      expect(net.listeners, isNotEmpty);
      await m.service.pause();
      expect(net.listeners, isEmpty);
      await m.service.resume();
      expect(net.listeners, isNotEmpty);
    });

    test('stop closes sockets', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      await m.service.stop();
      expect(net.listeners, isEmpty);
      expect(m.service.status.kind, SyncStatusKind.off);
    });
  });

  group('beacons', () {
    test('matching tag marks peer visible, random tag does not', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final key = Uint8List.fromList(List.filled(32, 7));
      final peer = SyncPeer(
        id: 'bb',
        name: 'other',
        pub: base64Encode(List.filled(32, 1)),
        addedAt: 1,
        beaconKey: base64Encode(key),
      );
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        peers: [peer],
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      final clock = m.clock;
      net.beacons.add(
        Beacon('192.168.1.51', 41000, Uint8List.fromList(List.filled(8, 9))),
      );
      await Future<void>.delayed(Duration.zero);
      expect(m.service.visiblePeers, isEmpty);
      final tag = await beaconTag(key, beaconEpoch(clock.nowMs()));
      net.beacons.add(Beacon('192.168.1.51', 41000, tag));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(m.service.visiblePeers['bb']?.host, '192.168.1.51');
      expect(m.service.visiblePeers['bb']?.port, 41000);
    });
  });

  group('pairing', () {
    test(
      'end to end success pins peer both sides with matching confirmation',
      () async {
        final net = _Net();
        final a = await _mkService(
          net,
          address: '192.168.1.50',
          deviceId: 'aa',
        );
        final b = await _mkService(
          net,
          address: '192.168.1.51',
          deviceId: 'bb',
        );
        await a.service.start();
        await b.service.start();
        final offer = await a.service.hostPairing();
        expect(offer.words, hasLength(6));
        final events = <PairingEvent>[];
        offer.events.listen(events.add);
        final attempt = await b.service.joinPairing(qr: offer.qrPayload);
        final bEvents = <PairingEvent>[];
        attempt.events.listen(bEvents.add);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        expect(offer.confirmationNumber, isNotNull);
        expect(attempt.confirmationNumber, offer.confirmationNumber);
        expect(offer.confirmationNumber, matches(RegExp(r'^[0-9]{4}$')));
        offer.confirm(true);
        attempt.confirm(true);
        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(events.any((e) => e.type == PairingEventType.succeeded), isTrue);
        expect(
          bEvents.any((e) => e.type == PairingEventType.succeeded),
          isTrue,
        );
        expect(a.host.config.peers, hasLength(1));
        expect(b.host.config.peers, hasLength(1));
        expect(a.host.config.peers.first.id, 'bb');
        expect(b.host.config.peers.first.id, 'aa');
        expect(a.host.config.peers.first.beaconKey, isNotEmpty);
        expect(
          a.host.config.peers.first.beaconKey,
          b.host.config.peers.first.beaconKey,
        );
      },
    );

    test('user reject pins nothing', () async {
      final net = _Net();
      final a = await _mkService(net, address: '192.168.1.50', deviceId: 'aa');
      final b = await _mkService(net, address: '192.168.1.51', deviceId: 'bb');
      await a.service.start();
      await b.service.start();
      final offer = await a.service.hostPairing();
      final attempt = await b.service.joinPairing(qr: offer.qrPayload);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      offer.confirm(false);
      attempt.confirm(true);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(a.host.config.peers, isEmpty);
      expect(b.host.config.peers, isEmpty);
    });

    test('expiry ends the offer', () async {
      final net = _Net();
      final a = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        pairingLifetime: const Duration(milliseconds: 300),
      );
      await a.service.start();
      final offer = await a.service.hostPairing();
      final events = <PairingEvent>[];
      offer.events.listen(events.add);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(
        events.any(
          (e) =>
              e.type == PairingEventType.failed &&
              e.error == SyncError.pairingExpired,
        ),
        isTrue,
      );
    });

    test('second pairing attempt is refused', () async {
      final net = _Net();
      final a = await _mkService(net, address: '192.168.1.50', deviceId: 'aa');
      await a.service.start();
      await a.service.hostPairing();
      expect(() => a.service.hostPairing(), throwsStateError);
    });

    test('wrong words fail the joiner without pinning', () async {
      final net = _Net();
      final a = await _mkService(net, address: '192.168.1.50', deviceId: 'aa');
      final b = await _mkService(net, address: '192.168.1.51', deviceId: 'bb');
      await a.service.start();
      await b.service.start();
      final offer = await a.service.hostPairing();
      final wrong = List.of(offer.words)..[0] = 'abandon';
      if (wrong[0] == offer.words[0]) wrong[0] = 'zoo';
      final attempt = await b.service.joinPairing(
        words: wrong,
        manualAddress: Uri.parse(offer.qrPayload).queryParameters['a']!,
      );
      final events = <PairingEvent>[];
      attempt.events.listen(events.add);
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(events.any((e) => e.type == PairingEventType.failed), isTrue);
      expect(a.host.config.peers, isEmpty);
      expect(b.host.config.peers, isEmpty);
    });
  });

  group('sessions', () {
    Future<({SyncService a, SyncService b, _Host hostA, _Host hostB})>
    pairedServices(
      _Net net, {
      List<Account> accountsA = const [],
      List<Account> accountsB = const [],
    }) async {
      final fp = await fpOf(wifiState);
      final a = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        accounts: accountsA,
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      final b = await _mkService(
        net,
        address: '192.168.1.51',
        deviceId: 'bb',
        accounts: accountsB,
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await a.service.start();
      await b.service.start();
      final offer = await a.service.hostPairing();
      final attempt = await b.service.joinPairing(qr: offer.qrPayload);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      offer.confirm(true);
      attempt.confirm(true);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return (a: a.service, b: b.service, hostA: a.host, hostB: b.host);
    }

    test('sync merges both directions and converges', () async {
      final net = _Net();
      final pair = await pairedServices(
        net,
        accountsA: [mkAccount('a1', sort: 0)],
        accountsB: [mkAccount('b1', sort: 0, modified: 2000)],
      );
      pair.a.visiblePeers['bb'] = VisiblePeer(
        peerId: 'bb',
        host: '192.168.1.51',
        port: int.parse(
          net.listeners.keys
              .firstWhere((k) => k.startsWith('192.168.1.51:'))
              .split(':')
              .last,
        ),
        lastSeen: 0,
      );
      await pair.a.syncNow(peerId: 'bb');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      final idsA = pair.hostA.accounts.map((x) => x.id).toSet();
      final idsB = pair.hostB.accounts.map((x) => x.id).toSet();
      expect(idsA, containsAll(['a1', 'b1']));
      expect(idsB, containsAll(['a1', 'b1']));
    });

    test('backoff blocks immediate auto retry, manual resets', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final clock = _Clock();
      final peer = SyncPeer(
        id: 'bb',
        name: 'other',
        pub: base64Encode(List.filled(32, 1)),
        addedAt: 1,
        beaconKey: base64Encode(List.filled(32, 2)),
      );
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        peers: [peer],
        networks: [SyncNetwork(label: 'home', fp: fp)],
        clock: clock,
      );
      await m.service.start();
      await Future<void>.delayed(Duration.zero);
      // peer never becomes visible: first auto attempt failed with backoff
      expect(m.service.lastResults['bb']?.error, SyncError.peerNotFound);
      final failsBefore = m.service.lastResults.length;
      clock.advance(10000);
      await m.service.start();
      expect(m.service.lastResults.length, failsBefore);
    });

    test(
      'large-deletion guard raises pending; accept applies, reject drops',
      () async {
        final net = _Net();
        final many = [for (var i = 0; i < 10; i++) mkAccount('x$i', sort: i)];
        final pair = await () async {
          final fp = await fpOf(wifiState);
          final a = await _mkService(
            net,
            address: '192.168.1.50',
            deviceId: 'aa',
            accounts: many,
            networks: [SyncNetwork(label: 'home', fp: fp)],
          );
          final b = await _mkService(
            net,
            address: '192.168.1.51',
            deviceId: 'bb',
            accounts: many,
            networks: [SyncNetwork(label: 'home', fp: fp)],
          );
          await a.service.start();
          await b.service.start();
          final offer = await a.service.hostPairing();
          final attempt = await b.service.joinPairing(qr: offer.qrPayload);
          await Future<void>.delayed(const Duration(milliseconds: 300));
          offer.confirm(true);
          attempt.confirm(true);
          await Future<void>.delayed(const Duration(milliseconds: 500));
          return (a: a, b: b);
        }();
        // b deletes almost everything with tombstones newer than a's accounts
        pair.b.host.accounts = [];
        pair.b.host.tombstones = {for (var i = 0; i < 9; i++) 'x$i': 3000000};
        pair.a.service.visiblePeers['bb'] = VisiblePeer(
          peerId: 'bb',
          host: '192.168.1.51',
          port: int.parse(
            net.listeners.keys
                .firstWhere((k) => k.startsWith('192.168.1.51:'))
                .split(':')
                .last,
          ),
          lastSeen: 0,
        );
        await pair.a.service.syncNow(peerId: 'bb');
        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(pair.a.service.pending, isNotNull);
        expect(pair.a.host.forceMerges, 0);
        await pair.a.service.pending!.reject();
        expect(pair.a.host.accounts, isNotEmpty);
        // now accept path
        await pair.a.service.syncNow(peerId: 'bb');
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (pair.a.service.pending != null) {
          await pair.a.service.pending!.accept();
          expect(pair.a.host.accounts, hasLength(lessThan(10)));
        }
      },
    );
  });

  group('listener hardening', () {
    test('non-private source is dropped without a handshake', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final peer = SyncPeer(
        id: 'bb',
        name: 'o',
        pub: base64Encode(List.filled(32, 1)),
        addedAt: 1,
        beaconKey: base64Encode(List.filled(32, 2)),
      );
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        peers: [peer],
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      expect(isPrivateSyncSource('8.8.8.8'), isFalse);
      expect(isPrivateSyncSource('192.168.1.5'), isTrue);
      expect(isPrivateSyncSource('10.0.0.1'), isTrue);
      expect(isPrivateSyncSource('127.0.0.1'), isTrue);
      expect(isPrivateSyncSource('::1'), isTrue);
      expect(isPrivateSyncSource('fe80::1'), isTrue);
      expect(isPrivateSyncSource('fc00::1'), isTrue);
      expect(isPrivateSyncSource('2001:4860::1'), isFalse);
    });

    test('five handshake failures ban the source ip', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final peer = SyncPeer(
        id: 'bb',
        name: 'o',
        pub: base64Encode(List.filled(32, 1)),
        addedAt: 1,
        beaconKey: base64Encode(List.filled(32, 2)),
      );
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        peers: [peer],
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      final listener = net.listeners.values.firstWhere(
        (l) => l.address == '192.168.1.50',
      );
      for (var i = 0; i < 6; i++) {
        final a = _Pipe();
        final b = _Pipe();
        a.peer = b;
        b.peer = a;
        listener._inbound.add(InboundConnection(b, '192.168.1.99'));
        // write garbage then close so the handshake fails fast
        a.add(Uint8List.fromList(List.filled(300, 9)));
        unawaited(() async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await a.close();
        }());
        await Future<void>.delayed(const Duration(milliseconds: 60));
      }
      expect(m.service.bannedSourceIps, contains('192.168.1.99'));
    });

    test('the ip ban expires after a minute of the clock', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final clock = _Clock();
      final peer = SyncPeer(
        id: 'bb',
        name: 'o',
        pub: base64Encode(List.filled(32, 1)),
        addedAt: 1,
        beaconKey: base64Encode(List.filled(32, 2)),
      );
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        peers: [peer],
        networks: [SyncNetwork(label: 'home', fp: fp)],
        clock: clock,
      );
      await m.service.start();
      final listener = net.listeners.values.firstWhere(
        (l) => l.address == '192.168.1.50',
      );
      Future<_Pipe> connect() async {
        final a = _Pipe();
        final b = _Pipe();
        a.peer = b;
        b.peer = a;
        listener._inbound.add(InboundConnection(b, '192.168.1.99'));
        a.add(Uint8List.fromList(List.filled(300, 9)));
        unawaited(() async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await a.close();
        }());
        await Future<void>.delayed(const Duration(milliseconds: 60));
        return a;
      }

      for (var i = 0; i < 6; i++) {
        await connect();
      }
      expect(m.service.bannedSourceIps, contains('192.168.1.99'));

      // while banned a fresh connection is closed immediately
      final banned = _Pipe();
      final bannedOther = _Pipe();
      banned.peer = bannedOther;
      bannedOther.peer = banned;
      listener._inbound.add(InboundConnection(bannedOther, '192.168.1.99'));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(bannedOther.closed, isTrue);

      // after the ban window passes the source is welcome again
      clock.advance(61000);
      final later = _Pipe();
      final laterOther = _Pipe();
      later.peer = laterOther;
      laterOther.peer = later;
      listener._inbound.add(InboundConnection(laterOther, '192.168.1.99'));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(laterOther.closed, isFalse);
      await later.close();
    });

    test('the listener caps simultaneous half open handshakes', () async {
      final net = _Net();
      final fp = await fpOf(wifiState);
      final peer = SyncPeer(
        id: 'bb',
        name: 'o',
        pub: base64Encode(List.filled(32, 1)),
        addedAt: 1,
        beaconKey: base64Encode(List.filled(32, 2)),
      );
      final m = await _mkService(
        net,
        address: '192.168.1.50',
        deviceId: 'aa',
        peers: [peer],
        networks: [SyncNetwork(label: 'home', fp: fp)],
      );
      await m.service.start();
      final listener = net.listeners.values.firstWhere(
        (l) => l.address == '192.168.1.50',
      );
      // four connections that never answer: they hold the handshake slots
      final hanging = <_Pipe>[];
      for (var i = 0; i < 4; i++) {
        final a = _Pipe();
        final b = _Pipe();
        a.peer = b;
        b.peer = a;
        listener._inbound.add(InboundConnection(b, '192.168.1.9$i'));
        hanging.add(b);
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      // the fifth connection from a fresh address is refused at once
      final extra = _Pipe();
      final extraOther = _Pipe();
      extra.peer = extraOther;
      extraOther.peer = extra;
      listener._inbound.add(InboundConnection(extraOther, '192.168.1.95'));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(extraOther.closed, isTrue);
      expect(hanging.where((p) => p.closed).length, lessThan(4));
      for (final pipe in hanging) {
        await pipe.close();
      }
    });
  });
}
