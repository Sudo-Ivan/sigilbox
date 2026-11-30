import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:sigilbox/sync/pairing_code.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';
import 'package:sigilbox/sync/sync_transport.dart';

abstract class SyncHost {
  bool get isUnlocked;
  SyncConfig get syncConfig;
  SyncSnapshot snapshotForSync();
  Future<MergeReport> applySyncMerge(SyncSnapshot remote, {bool force = false});
  Future<void> updateSyncConfig(SyncConfig config);
}

enum SyncStatusKind { off, idle, searching, syncing, paused, error }

class SyncStatus {
  const SyncStatus(this.kind, [this.reason]);
  final SyncStatusKind kind;
  final SyncError? reason;

  @override
  bool operator ==(Object other) =>
      other is SyncStatus && other.kind == kind && other.reason == reason;

  @override
  int get hashCode => Object.hash(kind, reason);
}

class PeerResult {
  const PeerResult({required this.time, this.report, this.error});
  final int time;
  final MergeReport? report;
  final SyncError? error;
}

class VisiblePeer {
  const VisiblePeer({
    required this.peerId,
    required this.host,
    required this.port,
    required this.lastSeen,
  });
  final String peerId;
  final String host;
  final int port;
  final int lastSeen;
}

enum PairingEventType { connected, succeeded, failed }

class PairingEvent {
  const PairingEvent(
    this.type, {
    this.confirmationNumber,
    this.peerName,
    this.error,
  });
  final PairingEventType type;
  final String? confirmationNumber;
  final String? peerName;
  final SyncError? error;
}

class PairingHandle {
  final _events = StreamController<PairingEvent>.broadcast();
  final Completer<bool> _confirmCompleter = Completer<bool>();
  bool _confirmSent = false;
  void Function(bool ok)? onConfirm;
  Future<void> Function()? onCancel;

  List<String> words = const [];
  String qrPayload = '';
  int expiresAt = 0;
  String? confirmationNumber;
  String? peerName;

  Stream<PairingEvent> get events => _events.stream;

  void emit(PairingEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  void confirm(bool ok) {
    if (_confirmSent) return;
    _confirmSent = true;
    onConfirm?.call(ok);
    if (!_confirmCompleter.isCompleted) _confirmCompleter.complete(ok);
  }

  Future<bool> get confirmation => _confirmCompleter.future;

  Future<void> cancel() async {
    await onCancel?.call();
    confirm(false);
  }

  void close() {
    if (!_confirmCompleter.isCompleted) _confirmCompleter.complete(false);
    unawaited(_events.close());
  }
}

class PairingOffer extends PairingHandle {}

class PairingAttempt extends PairingHandle {}

abstract class PendingMergeConfirm {
  factory PendingMergeConfirm({
    required String peerId,
    required MergeReport report,
    required Future<void> Function(bool accept) finish,
  }) => _PendingMergeConfirmImpl(peerId, report, finish);

  String get peerId;
  MergeReport get report;
  Future<void> accept();
  Future<void> reject();
}

class _PendingMergeConfirmImpl implements PendingMergeConfirm {
  _PendingMergeConfirmImpl(this.peerId, this.report, this._finish);

  @override
  final String peerId;
  @override
  final MergeReport report;
  final Future<void> Function(bool accept) _finish;
  bool _done = false;

  @override
  Future<void> accept() => _run(true);
  @override
  Future<void> reject() => _run(false);

  Future<void> _run(bool accept) async {
    if (_done) return;
    _done = true;
    await _finish(accept);
  }
}

Future<Uint8List> beaconTag(Uint8List key, int epoch) async {
  final data = BytesBuilder();
  data.add(utf8.encode('beacon'));
  for (var shift = 56; shift >= 0; shift -= 8) {
    data.addByte((epoch >> shift) & 0xff);
  }
  final mac = await Hmac.sha256().calculateMac(
    data.toBytes(),
    secretKey: SecretKey(key),
  );
  return Uint8List.fromList(mac.bytes.sublist(0, 8));
}

int beaconEpoch(int nowMs) => nowMs ~/ 300000;

Future<Uint8List> peerBeaconKey(
  Uint8List psk,
  Uint8List pubA,
  Uint8List pubB,
) async {
  final first = _compareBytes(pubA, pubB) <= 0 ? pubA : pubB;
  final second = identical(first, pubA) ? pubB : pubA;
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  final key = await hkdf.deriveKey(
    secretKey: SecretKey(psk),
    nonce: [...first, ...second],
    info: utf8.encode('sigilbox-beacon'),
  );
  return Uint8List.fromList(await key.extractBytes());
}

int _compareBytes(List<int> a, List<int> b) {
  for (var i = 0; i < a.length && i < b.length; i++) {
    if (a[i] != b[i]) return a[i] - b[i];
  }
  return a.length - b.length;
}

String hexEncode(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Future<String> fingerprintOf(NetworkState state) async {
  final parts = state.address.split('.').map(int.tryParse).toList();
  var subnet = state.address;
  if (parts.length == 4 &&
      parts.every((p) => p != null) &&
      state.prefix > 0 &&
      state.prefix <= 32) {
    var ip = 0;
    for (final part in parts) {
      ip = (ip << 8) | part!;
    }
    final hostBits = 32 - state.prefix;
    final mask = hostBits >= 32 ? 0 : (0xffffffff << hostBits) & 0xffffffff;
    final base = ip & mask;
    subnet = [
      (base >> 24) & 0xff,
      (base >> 16) & 0xff,
      (base >> 8) & 0xff,
      base & 0xff,
    ].join('.');
  }
  final digest = await Sha256().hash(
    utf8.encode('${state.gateway}|${state.prefix}|$subnet'),
  );
  return hexEncode(digest.bytes);
}

class SyncService extends ChangeNotifier {
  SyncService({
    required this.host,
    required this.transport,
    required this.probe,
    SyncClock? clock,
    this.pairingLifetime = const Duration(seconds: 120),
    this.pairingConfirmTimeout = const Duration(seconds: 60),
    this.scanTimeout = const Duration(seconds: 12),
  }) : clock = clock ?? SystemSyncClock();

  final SyncHost host;
  final SyncTransport transport;
  final NetworkProbe probe;
  final SyncClock clock;
  final Duration pairingLifetime;
  final Duration pairingConfirmTimeout;
  final Duration scanTimeout;

  SyncStatus _status = const SyncStatus(SyncStatusKind.off);
  final Map<String, PeerResult> lastResults = {};
  final Map<String, VisiblePeer> visiblePeers = {};
  bool networkAllowed = false;
  PendingMergeConfirm? pending;
  NetworkState network = const NetworkState();
  String currentNetworkFingerprint = '';

  SyncStatus get status => _status;

  bool _started = false;
  bool _paused = false;
  bool _running = false;
  SyncListener? _listener;
  StreamSubscription<InboundConnection>? _inboundSub;
  StreamSubscription<Beacon>? _beaconSub;
  StreamSubscription<NetworkState>? _probeSub;
  final List<SyncTimer> _timers = [];
  final Map<String, int> _failCount = {};
  final Map<String, int> _nextAllowedAt = {};
  final Map<String, List<int>> _failuresByIp = {};
  final Map<String, int> _bannedIps = {};
  int _inflightHandshakes = 0;
  int _syncing = 0;
  PairingHandle? _hosting;
  PairingHandle? _joining;
  SyncListener? _pairingListener;
  StreamSubscription<InboundConnection>? _pairingSub;
  Uint8List? _pairingPsk;
  PairingSession? _pairingSession;
  SyncTimer? _debounce;
  Completer<Beacon>? _joinBeaconFound;

  void _setStatus(SyncStatus next) {
    if (_status == next) return;
    _status = next;
    notifyListeners();
  }

  void _changed() => notifyListeners();

  Future<void> start() async {
    _started = true;
    _paused = false;
    _probeSub ??= probe.changes.listen(_onNetwork);
    network = await probe.current();
    currentNetworkFingerprint = await fingerprintOf(network);
    await _evaluate();
  }

  Future<void> stop() async {
    _started = false;
    await _probeSub?.cancel();
    _probeSub = null;
    await _teardown();
    pending = null;
    _setStatus(const SyncStatus(SyncStatusKind.off));
  }

  Future<void> pause() async {
    _paused = true;
    await _teardown();
    if (_started) {
      _setStatus(const SyncStatus(SyncStatusKind.paused, SyncError.cancelled));
    }
  }

  Future<void> resume() async {
    if (!_paused) return;
    _paused = false;
    network = await probe.current();
    currentNetworkFingerprint = await fingerprintOf(network);
    await _evaluate();
  }

  void _onNetwork(NetworkState state) {
    unawaited(() async {
      final wasAllowed = networkAllowed;
      network = state;
      currentNetworkFingerprint = await fingerprintOf(state);
      if (_started && !_paused) {
        await _evaluate();
        if (!wasAllowed && networkAllowed) _triggerSyncAll();
      }
      _changed();
    }());
  }

  bool get _networkReady {
    final kind = network.transport;
    return kind == NetworkTransportKind.wifi ||
        kind == NetworkTransportKind.ethernet;
  }

  bool get _networkTrusted {
    if (!_networkReady) return false;
    if (currentNetworkFingerprint.isEmpty) return false;
    return host.syncConfig.networks.any(
      (n) => n.fp == currentNetworkFingerprint,
    );
  }

  final Queue<Completer<void>> _evaluationQueue = Queue();
  bool _evaluating = false;

  Future<void> _evaluate() {
    final done = Completer<void>();
    _evaluationQueue.add(done);
    if (!_evaluating) unawaited(_drainEvaluations());
    return done.future;
  }

  Future<void> _drainEvaluations() async {
    if (_evaluating) return;
    _evaluating = true;
    while (_evaluationQueue.isNotEmpty) {
      final waiters = <Completer<void>>[];
      while (_evaluationQueue.isNotEmpty) {
        waiters.add(_evaluationQueue.removeFirst());
      }
      try {
        await _evaluateNow();
        for (final waiter in waiters) {
          waiter.complete();
        }
      } catch (error, stack) {
        for (final waiter in waiters) {
          waiter.completeError(error, stack);
        }
      }
    }
    _evaluating = false;
  }

  Future<void> _evaluateNow() async {
    if (!_started || _paused) return;
    if (!host.isUnlocked || !host.syncConfig.enabled) {
      await _teardown();
      _setStatus(const SyncStatus(SyncStatusKind.off));
      return;
    }
    networkAllowed = _networkTrusted;
    final pairing = _hosting != null || _joining != null;
    if (!_networkReady && !pairing) {
      await _teardown();
      _setStatus(
        SyncStatus(
          SyncStatusKind.paused,
          network.transport == NetworkTransportKind.none
              ? SyncError.noNetwork
              : SyncError.networkNotAllowed,
        ),
      );
      return;
    }
    if (!networkAllowed && !pairing) {
      await _teardown();
      _setStatus(
        const SyncStatus(SyncStatusKind.paused, SyncError.networkNotAllowed),
      );
      return;
    }
    await _ensureRunning();
  }

  Future<void> _ensureRunning() async {
    if (_running) {
      if (_status.kind == SyncStatusKind.paused ||
          _status.kind == SyncStatusKind.off) {
        _setStatus(const SyncStatus(SyncStatusKind.idle));
      }
      return;
    }
    if (!_networkReady) return;
    try {
      transport.bindBroadcast(network.address, network.prefix);
      _listener = await transport.listen(network.address);
      _running = true;
      _inboundSub = _listener!.inbound.listen(
        (conn) => unawaited(_onInbound(conn)),
      );
      _beaconSub ??= transport.beacons.listen(
        (beacon) => unawaited(_onBeacon(beacon)),
      );
      _scheduleRepeating(const Duration(seconds: 5), _sendBeacons);
      _scheduleRepeating(const Duration(minutes: 5), () {
        if (visiblePeers.isNotEmpty && networkAllowed) _triggerSyncAll();
      });
      _setStatus(const SyncStatus(SyncStatusKind.idle));
      _triggerSyncAll();
    } catch (_) {
      _setStatus(const SyncStatus(SyncStatusKind.error, SyncError.internal));
    }
  }

  Future<void> _teardown() async {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    _debounce?.cancel();
    _debounce = null;
    await _inboundSub?.cancel();
    _inboundSub = null;
    await _listener?.close();
    _listener = null;
    await _beaconSub?.cancel();
    _beaconSub = null;
    await _pairingSub?.cancel();
    _pairingSub = null;
    await _closePairingListener();
    _running = false;
    visiblePeers.clear();
  }

  void _scheduleRepeating(Duration period, void Function() run) {
    late SyncTimer timer;
    void fire() {
      _timers.remove(timer);
      run();
      if (_started && !_paused && _running) {
        timer = clock.timer(period, fire);
        _timers.add(timer);
      }
    }

    timer = clock.timer(period, fire);
    _timers.add(timer);
  }

  Future<void> _sendBeacons() async {
    final epoch = beaconEpoch(clock.nowMs());
    final listener = _listener;
    if (listener != null && _networkReady) {
      for (final peer in host.syncConfig.peers) {
        if (peer.beaconKey.isEmpty) continue;
        try {
          final key = base64Decode(peer.beaconKey);
          final tag = await beaconTag(Uint8List.fromList(key), epoch);
          await transport.sendBeacon(listener.port, tag);
        } catch (_) {}
      }
    }
    if (_hosting != null && _pairingPsk != null && _pairingListener != null) {
      try {
        final tag = await beaconTag(_pairingPsk!, epoch);
        await transport.sendBeacon(_pairingListener!.port, tag);
      } catch (_) {}
    }
  }

  Future<void> _onBeacon(Beacon beacon) async {
    if (!_running) return;
    final epoch = beaconEpoch(clock.nowMs());
    if (_listener != null && beacon.tcpPort == _listener!.port) return;
    for (final peer in host.syncConfig.peers) {
      if (peer.beaconKey.isEmpty) continue;
      try {
        final key = Uint8List.fromList(base64Decode(peer.beaconKey));
        for (final candidate in [epoch, epoch - 1]) {
          final tag = await beaconTag(key, candidate);
          if (constantTimeEquals(tag, beacon.tag)) {
            visiblePeers[peer.id] = VisiblePeer(
              peerId: peer.id,
              host: beacon.sourceAddress,
              port: beacon.tcpPort,
              lastSeen: clock.nowMs(),
            );
            _changed();
            return;
          }
        }
      } catch (_) {}
    }
    if (_joining != null && _pairingPsk != null) {
      for (final candidate in [epoch, epoch - 1]) {
        final tag = await beaconTag(_pairingPsk!, candidate);
        if (constantTimeEquals(tag, beacon.tag)) {
          final found = _joinBeaconFound;
          if (found != null && !found.isCompleted) found.complete(beacon);
          return;
        }
      }
    }
  }

  void notifyLocalChange() {
    if (!_started || _paused) return;
    _debounce?.cancel();
    _debounce = clock.timer(const Duration(seconds: 5), () {
      if (networkAllowed && _running && host.syncConfig.auto) _triggerSyncAll();
    });
  }

  void _triggerSyncAll() {
    if (!_running || !networkAllowed) return;
    if (!host.syncConfig.auto) return;
    for (final peer in host.syncConfig.peers) {
      unawaited(_syncWithPeer(peer.id, manual: false));
    }
  }

  Future<void> syncNow({
    String? peerId,
    String? manualHost,
    int? manualPort,
  }) async {
    final peers = peerId == null
        ? host.syncConfig.peers
        : host.syncConfig.peers.where((p) => p.id == peerId).toList();
    for (final peer in peers) {
      await _syncWithPeer(
        peer.id,
        manual: true,
        hostOverride: manualHost,
        portOverride: manualPort,
      );
    }
  }

  Future<void> _syncWithPeer(
    String peerId, {
    required bool manual,
    String? hostOverride,
    int? portOverride,
  }) async {
    if (!_running || _paused || !host.isUnlocked || !networkAllowed) return;
    final config = host.syncConfig;
    final peer = config.peers.where((p) => p.id == peerId).firstOrNull;
    if (peer == null) return;
    final now = clock.nowMs();
    if (!manual && now < (_nextAllowedAt[peerId] ?? 0)) return;
    final visible = visiblePeers[peerId];
    final hostName = hostOverride ?? visible?.host;
    final port = portOverride ?? visible?.port;
    if (hostName == null || port == null) {
      await _notePeerFailure(peer, SyncError.peerNotFound, manual);
      return;
    }
    if (!manual && config.deviceId.compareTo(peerId) >= 0) return;
    if (_syncing > 0 && !manual) return;
    _syncing++;
    _setStatus(const SyncStatus(SyncStatusKind.syncing));
    try {
      final pipe = await transport.connect(hostName, port);
      final identity = await _identity();
      if (identity == null) throw const SyncChannelException();
      final channel = await syncHandshake(
        pipe: pipe,
        initiator: true,
        identity: identity,
        pinnedPeerPub: Uint8List.fromList(base64Decode(peer.pub)),
      );
      await _runSession(channel, peer, manual);
    } catch (_) {
      await _notePeerFailure(peer, SyncError.peerUnreachable, manual);
    } finally {
      _syncing--;
      if (_syncing == 0 && _running) {
        _setStatus(const SyncStatus(SyncStatusKind.idle));
      }
    }
  }

  Future<SimpleKeyPair?> _identity() async {
    final identity = host.syncConfig.identity;
    if (identity == null) return null;
    try {
      return await ed25519FromBytes(
        Uint8List.fromList(base64Decode(identity.priv)),
        Uint8List.fromList(base64Decode(identity.pub)),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _runSession(
    SyncChannel channel,
    SyncPeer peer,
    bool manual,
  ) async {
    try {
      final result = await syncExchange(
        channel: channel,
        local: host.snapshotForSync(),
        nowMs: clock.nowMs(),
      );
      if (result == null) {
        await _notePeerSuccess(peer, null, manual);
      } else {
        final report = await host.applySyncMerge(result.snapshot);
        if (report.outcome == SyncOutcome.needsConfirm) {
          _raisePending(peer.id, result.snapshot, report);
        } else {
          await _notePeerSuccess(peer, report, manual);
        }
      }
    } catch (_) {
      await _notePeerFailure(peer, SyncError.internal, manual);
    } finally {
      unawaited(channel.close());
    }
  }

  void _raisePending(String peerId, SyncSnapshot snapshot, MergeReport report) {
    pending = PendingMergeConfirm(
      peerId: peerId,
      report: report,
      finish: (accept) async {
        final peer = host.syncConfig.peers
            .where((p) => p.id == peerId)
            .firstOrNull;
        if (accept) {
          final applied = await host.applySyncMerge(snapshot, force: true);
          if (peer != null) await _notePeerSuccess(peer, applied, false);
        } else if (peer != null) {
          await _notePeerFailure(peer, SyncError.mergeNeedsConfirm, false);
        }
        pending = null;
        _changed();
      },
    );
    _changed();
  }

  Future<void> _notePeerSuccess(
    SyncPeer peer,
    MergeReport? report,
    bool manual,
  ) async {
    _failCount.remove(peer.id);
    _nextAllowedAt.remove(peer.id);
    lastResults[peer.id] = PeerResult(time: clock.nowMs(), report: report);
    await _updatePeer(peer.copyWith(lastSync: clock.nowMs()));
    _changed();
  }

  Future<void> _notePeerFailure(
    SyncPeer peer,
    SyncError error,
    bool manual,
  ) async {
    if (!manual) {
      final fails = (_failCount[peer.id] ?? 0) + 1;
      _failCount[peer.id] = fails;
      var backoffMs = 30000 << (fails - 1).clamp(0, 5);
      if (backoffMs > 600000) backoffMs = 600000;
      _nextAllowedAt[peer.id] = clock.nowMs() + backoffMs;
    }
    lastResults[peer.id] = PeerResult(time: clock.nowMs(), error: error);
    _changed();
  }

  Future<void> _updatePeer(SyncPeer peer) async {
    final config = host.syncConfig;
    final peers = [for (final p in config.peers) p.id == peer.id ? peer : p];
    await host.updateSyncConfig(config.copyWith(peers: peers));
  }

  Future<void> _onInbound(InboundConnection conn) async {
    if (!isPrivateSyncSource(conn.sourceAddress)) {
      unawaited(conn.pipe.close());
      return;
    }
    final now = clock.nowMs();
    _bannedIps.removeWhere((_, until) => until <= now);
    _trimInsertionOrder(_bannedIps, 512);
    if ((_bannedIps[conn.sourceAddress] ?? 0) > now) {
      unawaited(conn.pipe.close());
      return;
    }
    if (_inflightHandshakes >= 4) {
      unawaited(conn.pipe.close());
      return;
    }
    _inflightHandshakes++;
    try {
      final identity = await _identity();
      final pinned = [
        for (final peer in host.syncConfig.peers)
          if (peer.pub.isNotEmpty) Uint8List.fromList(base64Decode(peer.pub)),
      ];
      if (identity == null || pinned.isEmpty) {
        unawaited(conn.pipe.close());
        return;
      }
      final channel = await syncHandshake(
        pipe: conn.pipe,
        initiator: false,
        identity: identity,
        pinnedPeerPubs: pinned,
      );
      final peer = host.syncConfig.peers
          .where(
            (p) => constantTimeEquals(
              Uint8List.fromList(base64Decode(p.pub)),
              channel.peerPub,
            ),
          )
          .firstOrNull;
      if (peer == null || !networkAllowed) {
        unawaited(channel.close());
        return;
      }
      _syncing++;
      _setStatus(const SyncStatus(SyncStatusKind.syncing));
      try {
        await _runSession(channel, peer, false);
      } finally {
        _syncing--;
        if (_syncing == 0 && _running) {
          _setStatus(const SyncStatus(SyncStatusKind.idle));
        }
      }
    } catch (_) {
      _noteIpFailure(conn.sourceAddress);
      unawaited(conn.pipe.close());
    } finally {
      _inflightHandshakes--;
    }
  }

  @visibleForTesting
  Map<String, int> get bannedSourceIps => _bannedIps;

  void _noteIpFailure(String ip) {
    final now = clock.nowMs();
    final list = _failuresByIp.putIfAbsent(ip, () => []);
    list.add(now);
    list.removeWhere((t) => now - t > 60000);
    if (list.length >= 5) {
      _bannedIps[ip] = now + 60000;
      _failuresByIp.remove(ip);
    }
    _trimInsertionOrder(_failuresByIp, 256);
  }

  Future<void> trustCurrentNetwork(String label) async {
    if (!_networkReady) return;
    final fp = await fingerprintOf(network);
    if (fp.isEmpty) return;
    final config = host.syncConfig;
    final networks = [
      ...config.networks.where((n) => n.fp != fp),
      SyncNetwork(label: label, fp: fp),
    ];
    await host.updateSyncConfig(config.copyWith(networks: networks));
    currentNetworkFingerprint = fp;
    await _evaluate();
    _changed();
  }

  Future<void> forgetNetwork(String fp) async {
    final config = host.syncConfig;
    final networks = config.networks.where((n) => n.fp != fp).toList();
    await host.updateSyncConfig(config.copyWith(networks: networks));
    await _evaluate();
    _changed();
  }

  Future<PairingOffer> hostPairing() async {
    if (_hosting != null) throw StateError('pairing already active');
    final config = host.syncConfig;
    if (!host.isUnlocked || config.identity == null) {
      throw StateError('not ready');
    }
    if (!_networkReady) throw StateError('no usable network');
    final wordlist = await loadPairingWordlist();
    final words = generatePairingWords(wordlist);
    final secret = decodePairingWords(words, wordlist);
    final psk = await pairingPsk(secret);
    final identity = await _identity();
    if (identity == null) throw StateError('no identity');
    _pairingPsk = psk;
    _pairingSession = PairingSession(
      identity: identity,
      psk: psk,
      lifetime: pairingLifetime,
    );
    _pairingListener = await transport.listen(network.address);
    final handle = PairingOffer();
    handle.words = words;
    handle.qrPayload = buildPairingUri(words, [
      (host: network.address, port: _pairingListener!.port),
    ]);
    handle.expiresAt = clock.nowMs() + pairingLifetime.inMilliseconds;
    _hosting = handle;
    _pairingSub = _pairingListener!.inbound.listen((conn) {
      unawaited(_pairingSub?.cancel());
      _pairingSub = null;
      unawaited(_acceptPairing(conn, handle));
    });
    handle.onCancel = () => _endPairingHost(handle, SyncError.cancelled);
    unawaited(() async {
      await Future<void>.delayed(pairingLifetime);
      if (_hosting == handle) {
        await _endPairingHost(handle, SyncError.pairingExpired);
      }
    }());
    if (!_running) await _ensureRunning();
    return handle;
  }

  Future<void> _closePairingListener() async {
    final listener = _pairingListener;
    _pairingListener = null;
    await listener?.close();
  }

  Future<void> _endPairingHost(PairingHandle handle, SyncError error) async {
    if (_hosting != handle) return;
    _hosting = null;
    _pairingPsk = null;
    _pairingSession = null;
    await _pairingSub?.cancel();
    _pairingSub = null;
    await _closePairingListener();
    handle.emit(PairingEvent(PairingEventType.failed, error: error));
    handle.close();
    await _evaluate();
  }

  Future<void> _acceptPairing(
    InboundConnection conn,
    PairingHandle handle,
  ) async {
    final session = _pairingSession;
    if (session == null) {
      unawaited(conn.pipe.close());
      return;
    }
    try {
      final channel = await session.accept(conn.pipe);
      await _pairingExchange(channel, handle, psk: session.psk);
    } catch (_) {
      unawaited(conn.pipe.close());
      await _endPairingHost(handle, SyncError.pairingFailed);
    }
  }

  Future<PairingAttempt> joinPairing({
    List<String>? words,
    String? qr,
    String? manualAddress,
  }) async {
    if (_joining != null || _hosting != null) {
      throw StateError('pairing already active');
    }
    if (!host.isUnlocked) throw StateError('locked');
    if (!_networkReady) throw StateError('no usable network');
    final wordlist = await loadPairingWordlist();
    List<String> finalWords;
    var addresses = <({String host, int port})>[];
    if (qr != null) {
      final payload = parsePairingUri(qr, wordlist);
      finalWords = payload.words;
      addresses = payload.addresses;
    } else if (words != null) {
      finalWords = words.map((w) => w.trim().toLowerCase()).toList();
      decodePairingWords(finalWords, wordlist);
    } else {
      throw ArgumentError('words or qr required');
    }
    final secret = decodePairingWords(finalWords, wordlist);
    final psk = await pairingPsk(secret);
    if (manualAddress != null) {
      final index = manualAddress.lastIndexOf(':');
      if (index > 0) {
        final port = int.tryParse(manualAddress.substring(index + 1)) ?? 0;
        final hostName = manualAddress.substring(0, index);
        if (port > 0 && port <= 65535) {
          addresses = [(host: hostName, port: port), ...addresses];
        }
      }
    }
    final handle = PairingAttempt();
    handle.words = finalWords;
    handle.expiresAt = clock.nowMs() + pairingLifetime.inMilliseconds;
    _joining = handle;
    _pairingPsk = psk;
    handle.onCancel = () => _endPairingJoin(handle, SyncError.cancelled);
    unawaited(_joinConnect(handle, psk, addresses));
    if (_running) _setStatus(const SyncStatus(SyncStatusKind.searching));
    return handle;
  }

  Future<void> _joinConnect(
    PairingHandle handle,
    Uint8List psk,
    List<({String host, int port})> addresses,
  ) async {
    try {
      SyncPipe? pipe;
      for (final address in addresses) {
        if (_joining != handle) return;
        try {
          pipe = await transport.connect(address.host, address.port);
          break;
        } catch (_) {}
      }
      if (pipe == null) {
        final found = Completer<Beacon>();
        _joinBeaconFound = found;
        try {
          final beacon = await found.future.timeout(scanTimeout);
          if (_joining != handle) return;
          pipe = await transport.connect(beacon.sourceAddress, beacon.tcpPort);
        } finally {
          _joinBeaconFound = null;
        }
      }
      if (_joining != handle) {
        unawaited(pipe.close());
        return;
      }
      final identity = await _identity();
      if (identity == null) throw const SyncChannelException();
      final channel = await syncHandshake(
        pipe: pipe,
        initiator: true,
        identity: identity,
        psk: psk,
      );
      await _pairingExchange(channel, handle, psk: psk);
    } catch (_) {
      if (_joining == handle) {
        await _endPairingJoin(handle, SyncError.pairingFailed);
      }
    }
  }

  Future<void> _endPairingJoin(PairingHandle handle, SyncError error) async {
    if (_joining != handle) return;
    _joining = null;
    _pairingPsk = null;
    handle.emit(PairingEvent(PairingEventType.failed, error: error));
    handle.close();
    if (_running) _setStatus(const SyncStatus(SyncStatusKind.idle));
  }

  Future<void> _pairingExchange(
    SyncChannel channel,
    PairingHandle handle, {
    required Uint8List psk,
  }) async {
    final config = host.syncConfig;
    final incoming = StreamIterator<Uint8List>(channel.messages);
    channel.send(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            't': 'name',
            'name': config.deviceName,
            'id': config.deviceId,
          }),
        ),
      ),
    );
    handle.onConfirm = (ok) {
      try {
        channel.send(
          Uint8List.fromList(
            utf8.encode(jsonEncode({'t': 'confirm', 'ok': ok})),
          ),
        );
      } catch (_) {}
    };
    var connected = false;
    var peerFrameId = '';
    bool? remoteOk;
    final deadline = clock.nowMs() + pairingConfirmTimeout.inMilliseconds;
    try {
      while (!(connected && handle._confirmSent && remoteOk != null)) {
        if (clock.nowMs() > deadline) throw TimeoutException('pairing');
        bool hasNext;
        try {
          hasNext = await incoming.moveNext().timeout(
            const Duration(seconds: 2),
          );
        } on TimeoutException {
          continue;
        }
        if (!hasNext) throw const SyncChannelException();
        final frame = jsonDecode(utf8.decode(incoming.current));
        if (frame is! Map) continue;
        if (frame['t'] == 'name') {
          handle.peerName = frame['name']?.toString() ?? '';
          peerFrameId = frame['id']?.toString() ?? '';
          handle.confirmationNumber = channel.confirmation;
          connected = true;
          handle.emit(
            PairingEvent(
              PairingEventType.connected,
              confirmationNumber: channel.confirmation,
              peerName: handle.peerName,
            ),
          );
        } else if (frame['t'] == 'confirm') {
          remoteOk = frame['ok'] == true;
        }
      }
    } catch (_) {
      unawaited(channel.close());
      if (_hosting == handle) {
        await _endPairingHost(handle, SyncError.pairingFailed);
      } else if (_joining == handle) {
        await _endPairingJoin(handle, SyncError.pairingFailed);
      }
      return;
    }
    final localOk = await handle.confirmation;
    if (localOk != true || remoteOk != true) {
      unawaited(channel.close());
      final error = localOk == false || remoteOk == false
          ? SyncError.cancelled
          : SyncError.pairingFailed;
      if (_hosting == handle) {
        await _endPairingHost(handle, error);
      } else if (_joining == handle) {
        await _endPairingJoin(handle, error);
      }
      return;
    }
    try {
      final peerId = await _pinPeer(channel, handle, psk, peerFrameId);
      unawaited(_firstSync(channel, peerId));
      handle.emit(PairingEvent(PairingEventType.succeeded));
      if (_hosting == handle) {
        _hosting = null;
        _pairingPsk = null;
        _pairingSession = null;
        unawaited(_closePairingListener());
      } else if (_joining == handle) {
        _joining = null;
        _pairingPsk = null;
      }
      handle.close();
      if (_running) _setStatus(const SyncStatus(SyncStatusKind.idle));
      _changed();
    } catch (_) {
      if (_hosting == handle) {
        await _endPairingHost(handle, SyncError.internal);
      } else if (_joining == handle) {
        await _endPairingJoin(handle, SyncError.internal);
      }
    }
  }

  Future<String> _pinPeer(
    SyncChannel channel,
    PairingHandle handle,
    Uint8List psk,
    String peerFrameId,
  ) async {
    final config = host.syncConfig;
    final myPub = base64Decode(config.identity!.pub);
    final key = await peerBeaconKey(
      psk,
      Uint8List.fromList(myPub),
      channel.peerPub,
    );
    final peerId = peerFrameId.isEmpty
        ? hexEncode(channel.peerPub)
        : peerFrameId;
    final peer = SyncPeer(
      id: peerId,
      name: handle.peerName ?? '',
      pub: base64Encode(channel.peerPub),
      addedAt: clock.nowMs(),
      beaconKey: base64Encode(key),
    );
    final peers = [
      ...host.syncConfig.peers.where((p) => p.id != peer.id),
      peer,
    ];
    await host.updateSyncConfig(host.syncConfig.copyWith(peers: peers));
    return peer.id;
  }

  Future<void> _firstSync(SyncChannel channel, String peerId) async {
    final peer = host.syncConfig.peers.where((p) => p.id == peerId).firstOrNull;
    if (peer == null) return;
    await _runSession(channel, peer, true);
  }

  @override
  Future<void> dispose() async {
    await stop();
    probe.dispose();
    super.dispose();
  }
}

void _trimInsertionOrder<K, V>(Map<K, V> map, int maximum) {
  while (map.length > maximum) {
    map.remove(map.keys.first);
  }
}
