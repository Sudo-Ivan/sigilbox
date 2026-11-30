import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_policy.dart';
import 'package:sigilbox/bridge/bridge_relay_client.dart';
import 'package:sigilbox/bridge/bridge_server.dart';
import 'package:sigilbox/bridge/bridge_transport.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/sync/pairing_code.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_service.dart';
import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/l10n/ui_message.dart';

const bridgeChannelLabel = 'sigilbox-bridge-v1';
const maxBridgeMessage = 64 * 1024;

abstract class BridgeHost {
  bool get isUnlocked;
  bool get appActive;
  BridgeConfig get bridgeConfig;
  Future<void> updateBridgeConfig(BridgeConfig config);
  Account? bridgeAccount(String id);
  List<Account> accountsForBridge();
  String? bridgeCodeFor(String id);
  int bridgeValidFor(String id);
  Future<void> advanceBridgeHotp(String id);
  Future<void> saveBridgeAccount(Account account);
  bool lanNetworkTrusted(String fingerprint);
  void bridgePromptAlert();
}

enum BridgePromptKind { code, link }

class BridgePrompt {
  BridgePrompt({
    required this.kind,
    required this.browserName,
    required this.host,
    required this.lookalike,
    required this.accountId,
    required this.accountLabel,
    required this.candidates,
    required Duration timeout,
    required void Function() onTimeout,
  }) {
    _timer = Timer(timeout, () {
      if (!_done) {
        _done = true;
        onTimeout();
        if (!_completer.isCompleted) _completer.complete(null);
      }
    });
  }

  final BridgePromptKind kind;
  final String browserName;
  final String host;
  final bool lookalike;
  final String accountId;
  final String accountLabel;
  final List<({String id, String label})> candidates;
  final Completer<String?> _completer = Completer<String?>();
  Timer? _timer;
  bool _done = false;

  Future<String?> get decision => _completer.future;

  void approve([String? accountId]) {
    if (_done) return;
    _done = true;
    _timer?.cancel();
    if (!_completer.isCompleted) {
      _completer.complete(accountId ?? this.accountId);
    }
  }

  void decline() {
    if (_done) return;
    _done = true;
    _timer?.cancel();
    if (!_completer.isCompleted) _completer.complete(null);
  }
}

class BridgeAuditEntry {
  const BridgeAuditEntry({
    required this.time,
    required this.browserName,
    required this.host,
    required this.result,
  });
  final int time;
  final String browserName;
  final String host;
  final String result;
}

enum BridgePairingEventType { connected, succeeded, failed, expired }

class BridgePairingEvent {
  const BridgePairingEvent(this.type, {this.confirmationNumber, this.peerName});
  final BridgePairingEventType type;
  final String? confirmationNumber;
  final String? peerName;
}

class BridgePairingOffer {
  final _events = StreamController<BridgePairingEvent>.broadcast();
  final Completer<bool> _confirmCompleter = Completer<bool>();
  bool _confirmSent = false;
  void Function(bool ok)? onConfirm;
  Future<void> Function()? onCancel;

  List<String> words = const [];
  String qrPayload = '';
  int expiresAt = 0;
  String? confirmationNumber;
  String? peerName;

  Stream<BridgePairingEvent> get events => _events.stream;

  void emit(BridgePairingEvent event) {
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

class BridgeService extends ChangeNotifier {
  BridgeService({
    required this.host,
    required this._probeFactory,
    Future<BridgeListener> Function(String address, int port)? bindListener,
    int Function()? nowMs,
    this.handshakeTimeout = const Duration(seconds: 10),
    this.idleTimeout = const Duration(minutes: 5),
    this.sessionTimeout = const Duration(minutes: 30),
    this.promptTimeout = const Duration(seconds: 30),
    this.pairingLifetime = const Duration(seconds: 120),
    this.pairingConfirmTimeout = const Duration(seconds: 60),
  }) : _bindListener = bindListener ?? bindBridgeServer,
       _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final BridgeHost host;
  final NetworkProbe Function() _probeFactory;
  NetworkProbe? _probe;
  final Future<BridgeListener> Function(String address, int port) _bindListener;
  final int Function() _nowMs;
  final Duration handshakeTimeout;
  final Duration idleTimeout;
  final Duration sessionTimeout;
  final Duration promptTimeout;
  final Duration pairingLifetime;
  final Duration pairingConfirmTimeout;

  bool _started = false;
  BridgeListener? _localListener;
  BridgeListener? _lanListener;
  StreamSubscription<BridgeInbound>? _localSub;
  StreamSubscription<BridgeInbound>? _lanSub;
  StreamSubscription<NetworkState>? _probeSub;
  final _relays = <String, RelayRoomClient>{};
  String? _relayUrlInUse;
  RelayRoomClient? _pairingRelay;
  final List<_BridgeSession> _sessions = [];
  final Map<String, List<int>> _handshakeFailures = {};
  BridgePrompt? pendingPrompt;
  final List<BridgeAuditEntry> audit = [];
  BridgePairingOffer? _pairing;
  PairingSession? _pairingSession;
  Timer? _pairingExpiry;
  final _rateLimiter = BridgeRateLimiter();
  NetworkState network = const NetworkState();
  String networkFingerprint = '';
  UiMessage? lastError;

  bool get running => _localListener != null || _lanListener != null;
  int? get localPort => _localListener?.port;
  BridgePairingOffer? get pairing => _pairing;
  int get sessionCount => _sessions.length;

  bool _disposed = false;

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    final probe = _probe ??= _probeFactory();
    _probeSub ??= probe.changes.listen((state) {
      unawaited(_onNetwork(state));
    });
    network = await probe.current();
    networkFingerprint = await fingerprintOf(network);
    await _evaluate();
  }

  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    await _probeSub?.cancel();
    _probeSub = null;
    await _teardown();
    _changed();
  }

  Future<void> _teardown() async {
    await _localSub?.cancel();
    _localSub = null;
    await _lanSub?.cancel();
    _lanSub = null;
    await _localListener?.close();
    _localListener = null;
    await _lanListener?.close();
    _lanListener = null;
    for (final relay in _relays.values) {
      await relay.stop();
    }
    _relays.clear();
    await _pairingRelay?.stop();
    _pairingRelay = null;
    for (final session in List<_BridgeSession>.of(_sessions)) {
      unawaited(session.close());
    }
    _sessions.clear();
    await _endPairing(null, cancelled: true);
  }

  Future<void> _onNetwork(NetworkState state) async {
    network = state;
    networkFingerprint = await fingerprintOf(state);
    if (_started) await _evaluate();
    _changed();
  }

  Future<void> reload() => _evaluate();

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
    if (!_started) return;
    if (!host.isUnlocked || !host.bridgeConfig.enabled) {
      await _teardown();
      _changed();
      return;
    }
    final config = host.bridgeConfig;
    await _identity();
    if (config.local && _localListener == null) {
      try {
        _localListener = await _bindListener('127.0.0.1', config.port);
        _localSub = _localListener!.inbound.listen(
          (conn) => unawaited(_onInbound(conn)),
        );
        lastError = null;
      } catch (_) {
        lastError = UiMessage('brPortUnavailable', {'port': '${config.port}'});
      }
    }
    if (!config.local && _localListener != null) {
      await _localSub?.cancel();
      _localSub = null;
      await _localListener?.close();
      _localListener = null;
    }
    final lanOk = _lanAllowed;
    if (config.lan && lanOk && _lanListener == null) {
      try {
        _lanListener = await _bindListener(network.address, config.port);
        _lanSub = _lanListener!.inbound.listen(
          (conn) => unawaited(_onInbound(conn)),
        );
      } catch (_) {
        lastError = const UiMessage('brLanBindFailed');
      }
    }
    if ((!config.lan || !lanOk) && _lanListener != null) {
      await _lanSub?.cancel();
      _lanSub = null;
      await _lanListener?.close();
      _lanListener = null;
    }
    await _reconcileRelays(config);
    _changed();
  }

  // Keeps exactly one waiting relay socket per paired browser with a
  // beacon key, keyed by browser id, plus one on the pairing room while a
  // pairing offer is live. Called on every config evaluation so browsers
  // paired after start get their room and forgotten browsers lose theirs.
  Future<void> _reconcileRelays(BridgeConfig config) async {
    final wanted = <String, String>{};
    if (config.relay && config.relayUrl.isNotEmpty) {
      for (final browser in config.browsers) {
        if (browser.beaconKey.isEmpty) continue;
        try {
          wanted[browser.id] = await bridgeRoomId(
            Uint8List.fromList(base64Decode(browser.beaconKey)),
          );
        } catch (_) {}
      }
    }
    final urlChanged =
        _relayUrlInUse != null && _relayUrlInUse != config.relayUrl;
    for (final id in _relays.keys.toList()) {
      if (!wanted.containsKey(id) || urlChanged) {
        await _relays.remove(id)?.stop();
      }
    }
    for (final entry in wanted.entries) {
      if (_relays.containsKey(entry.key)) continue;
      final relay = RelayRoomClient(
        relayUrl: config.relayUrl,
        roomId: entry.value,
        onAccepted: (pipe) =>
            unawaited(_onInbound(BridgeInbound(pipe, 'relay'))),
      );
      relay.start();
      _relays[entry.key] = relay;
    }
    _relayUrlInUse = config.relay ? config.relayUrl : null;
    // Pairing room: while an offer is live, hold a waiting socket keyed by
    // the pairing psk so the browser can pair through the relay.
    final offer = _pairing;
    final pairingSession = _pairingSession;
    if (config.relay &&
        config.relayUrl.isNotEmpty &&
        offer != null &&
        pairingSession != null &&
        _pairingRelay == null) {
      try {
        final room = await bridgeRoomId(pairingSession.psk);
        _pairingRelay = RelayRoomClient(
          relayUrl: config.relayUrl,
          roomId: room,
          onAccepted: (pipe) =>
              unawaited(_onInbound(BridgeInbound(pipe, 'relay'))),
        );
        _pairingRelay!.start();
      } catch (_) {}
    }
    if ((offer == null || !config.relay || config.relayUrl.isEmpty) &&
        _pairingRelay != null) {
      await _pairingRelay!.stop();
      _pairingRelay = null;
    }
  }

  bool get _lanAllowed {
    final kind = network.transport;
    if (kind != NetworkTransportKind.wifi &&
        kind != NetworkTransportKind.ethernet) {
      return false;
    }
    if (network.address.isEmpty || networkFingerprint.isEmpty) return false;
    return host.lanNetworkTrusted(networkFingerprint);
  }

  Future<SimpleKeyPair?> _identity() async {
    final config = host.bridgeConfig;
    if (!config.hasIdentity) {
      final pair = await Ed25519().newKeyPair();
      final priv = await pair.extractPrivateKeyBytes();
      final pub = (await pair.extractPublicKey()).bytes;
      await host.updateBridgeConfig(
        config.copyWith(
          identityPriv: base64Encode(priv),
          identityPub: base64Encode(pub),
        ),
      );
      return pair;
    }
    try {
      return await ed25519FromBytes(
        Uint8List.fromList(base64Decode(config.identityPriv)),
        Uint8List.fromList(base64Decode(config.identityPub)),
      );
    } catch (_) {
      return null;
    }
  }

  bool _handshakeAllowed(String source) {
    final now = _nowMs();
    final list = _handshakeFailures.putIfAbsent(source, () => []);
    list.removeWhere((t) => now - t >= 60000);
    if (list.isEmpty) _handshakeFailures.remove(source);
    while (_handshakeFailures.length > 256) {
      _handshakeFailures.remove(_handshakeFailures.keys.first);
    }
    return list.length < 3;
  }

  void _noteHandshakeFailure(String source) {
    final now = _nowMs();
    final list = _handshakeFailures.putIfAbsent(source, () => []);
    list.add(now);
    while (_handshakeFailures.length > 256) {
      _handshakeFailures.remove(_handshakeFailures.keys.first);
    }
  }

  Future<void> _onInbound(BridgeInbound conn) async {
    if (!_handshakeAllowed(conn.sourceAddress)) {
      unawaited(conn.pipe.close());
      return;
    }
    final identity = await _identity();
    if (identity == null) {
      unawaited(conn.pipe.close());
      return;
    }
    final pairing = _pairingSession;
    try {
      final SyncChannel channel;
      if (pairing != null && !pairing.expired) {
        channel = await pairing.accept(
          conn.pipe,
          handshakeTimeout: handshakeTimeout,
          label: bridgeChannelLabel,
          idleTimeout: idleTimeout,
          sessionTimeout: sessionTimeout,
        );
      } else {
        final pinned = [
          for (final browser in host.bridgeConfig.browsers)
            if (browser.pub.isNotEmpty)
              Uint8List.fromList(base64Decode(browser.pub)),
        ];
        if (pinned.isEmpty) {
          unawaited(conn.pipe.close());
          return;
        }
        channel = await syncHandshake(
          pipe: conn.pipe,
          initiator: false,
          identity: identity,
          pinnedPeerPubs: pinned,
          label: bridgeChannelLabel,
          handshakeTimeout: handshakeTimeout,
          idleTimeout: idleTimeout,
          sessionTimeout: sessionTimeout,
        );
      }
      final session = _BridgeSession(
        service: this,
        channel: channel,
        isPairing: pairing != null && !pairing.expired,
      );
      _sessions.add(session);
      unawaited(
        session.run().whenComplete(() {
          _sessions.remove(session);
          _changed();
        }),
      );
      _changed();
    } catch (_) {
      _noteHandshakeFailure(conn.sourceAddress);
      unawaited(conn.pipe.close());
    }
  }

  Future<BridgePairingOffer> hostPairing() async {
    if (_pairing != null) throw StateError('pairing already active');
    if (!host.isUnlocked) throw StateError('locked');
    final identity = await _identity();
    if (identity == null) throw StateError('no identity');
    final wordlist = await loadPairingWordlist();
    final words = generatePairingWords(wordlist);
    final secret = decodePairingWords(words, wordlist);
    final psk = await pairingPsk(secret);
    _pairingSession = PairingSession(
      identity: identity,
      psk: psk,
      lifetime: pairingLifetime,
    );
    final handle = BridgePairingOffer();
    handle.words = words;
    final config = host.bridgeConfig;
    final lanListener = _lanListener;
    final useLan =
        config.lan && lanListener != null && network.address.isNotEmpty;
    final address = useLan ? network.address : '127.0.0.1';
    final port = useLan
        ? lanListener.port
        : (_localListener?.port ?? config.port);
    final printable = address.contains(':') ? '[$address]' : address;
    handle.qrPayload = buildBridgePairingUri(words, 'ws://$printable:$port');
    handle.expiresAt = _nowMs() + pairingLifetime.inMilliseconds;
    _pairing = handle;
    handle.onCancel = () async {
      await _endPairing(handle, cancelled: true);
    };
    _pairingExpiry = Timer(pairingLifetime, () {
      unawaited(_endPairing(handle, expired: true));
    });
    _changed();
    return handle;
  }

  Future<void> _endPairing(
    BridgePairingOffer? handle, {
    bool cancelled = false,
    bool expired = false,
  }) async {
    if (handle != null && _pairing != handle) return;
    final current = _pairing;
    _pairing = null;
    _pairingSession = null;
    _pairingExpiry?.cancel();
    _pairingExpiry = null;
    if (current != null && !cancelled) {
      current.emit(
        BridgePairingEvent(
          expired
              ? BridgePairingEventType.expired
              : BridgePairingEventType.failed,
        ),
      );
    }
    current?.close();
    _changed();
  }

  Future<void> _finishPairing(
    _BridgeSession session,
    String browserType,
    String name,
  ) async {
    final handle = _pairing;
    final pskSession = _pairingSession;
    if (handle == null || pskSession == null) {
      unawaited(session.close());
      return;
    }
    handle.confirmationNumber = session.channel.confirmation;
    handle.peerName = name;
    handle.emit(
      BridgePairingEvent(
        BridgePairingEventType.connected,
        confirmationNumber: session.channel.confirmation,
        peerName: name,
      ),
    );
    _changed();
    var localOk = false;
    try {
      localOk = await handle.confirmation.timeout(pairingConfirmTimeout);
    } catch (_) {
      localOk = false;
    }
    if (!localOk) {
      unawaited(session.close());
      await _endPairing(handle, cancelled: true);
      return;
    }
    final pub = session.channel.peerPub;
    final browserId = hexEncode(pub);
    final beacon = await peerBeaconKey(
      pskSession.psk,
      Uint8List.fromList(base64Decode(host.bridgeConfig.identityPub)),
      pub,
    );
    final browser = PairedBrowser(
      id: browserId.length > 16 ? browserId.substring(0, 16) : browserId,
      name: name.length > 60 ? name.substring(0, 60) : name,
      browser: browserType == 'firefox' ? 'firefox' : 'chrome',
      pub: base64Encode(pub),
      comfort: Comfort.ask,
      createdAt: _nowMs(),
      beaconKey: base64Encode(beacon),
    );
    final config = host.bridgeConfig;
    final browsers = [
      ...config.browsers.where((b) => b.id != browser.id),
      browser,
    ];
    await host.updateBridgeConfig(config.copyWith(browsers: browsers));
    session.browser = browser;
    handle.emit(BridgePairingEvent(BridgePairingEventType.succeeded));
    _pairing = null;
    _pairingSession = null;
    _pairingExpiry?.cancel();
    _pairingExpiry = null;
    handle.close();
    unawaited(_evaluate());
    _changed();
  }

  Future<void> forgetBrowser(String id) async {
    final config = host.bridgeConfig;
    await host.updateBridgeConfig(
      config.copyWith(
        browsers: config.browsers.where((b) => b.id != id).toList(),
      ),
    );
    for (final session in List<_BridgeSession>.of(_sessions)) {
      if (session.browser?.id == id) unawaited(session.close());
    }
    _rateLimiter.clear(id);
    unawaited(_evaluate());
    _changed();
  }

  Future<void> setComfort(String id, Comfort comfort) async {
    final config = host.bridgeConfig;
    final browsers = [
      for (final b in config.browsers)
        b.id == id ? b.copyWith(comfort: comfort) : b,
    ];
    await host.updateBridgeConfig(config.copyWith(browsers: browsers));
    for (final session in List<_BridgeSession>.of(_sessions)) {
      if (session.browser?.id == id) unawaited(session.close());
    }
    _changed();
  }

  void addAudit(String browserName, String host, String result) {
    audit.insert(
      0,
      BridgeAuditEntry(
        time: _nowMs(),
        browserName: browserName,
        host: host,
        result: result,
      ),
    );
    if (audit.length > 20) audit.removeRange(20, audit.length);
    _changed();
  }

  Future<String?> raisePrompt({
    required BridgePromptKind kind,
    required String browserName,
    required String host,
    required String accountId,
    required String accountLabel,
    required List<({String id, String label})> candidates,
  }) async {
    if (pendingPrompt != null) return null;
    final unicodeHost = hostToUnicode(host);
    final prompt = BridgePrompt(
      kind: kind,
      browserName: browserName,
      host: host,
      lookalike: hostNeedsLookalikeWarning(unicodeHost),
      accountId: accountId,
      accountLabel: accountLabel,
      candidates: candidates,
      timeout: promptTimeout,
      onTimeout: () {
        pendingPrompt = null;
        _changed();
      },
    );
    pendingPrompt = prompt;
    this.host.bridgePromptAlert();
    _changed();
    try {
      return await prompt.decision;
    } finally {
      if (pendingPrompt == prompt) {
        pendingPrompt = null;
        _changed();
      }
    }
  }

  @override
  Future<void> dispose() async {
    await stop();
    _probe?.dispose();
    _disposed = true;
    super.dispose();
  }
}

String buildBridgePairingUri(List<String> words, String wsUrl) {
  final joined = words.join('-');
  return 'sigilbox-pair://v1?w=$joined&a=${Uri.encodeComponent(wsUrl)}';
}

class _BridgeSession {
  _BridgeSession({
    required this.service,
    required this.channel,
    required this.isPairing,
  });

  final BridgeService service;
  final SyncChannel channel;
  final bool isPairing;
  PairedBrowser? browser;
  String browserName = '';
  bool _closed = false;

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await channel.close();
  }

  Future<void> send(Object? json) async {
    await channel.send(Uint8List.fromList(utf8.encode(jsonEncode(json))));
  }

  Future<void> run() async {
    try {
      await for (final frame in channel.messages) {
        if (frame.length > maxBridgeMessage) {
          await close();
          return;
        }
        final Object? decoded;
        try {
          decoded = jsonDecode(utf8.decode(frame));
        } catch (_) {
          await close();
          return;
        }
        if (decoded is! Map) continue;
        final type = decoded['t']?.toString() ?? '';
        if (type == 'ping') {
          unawaited(send({'t': 'pong'}));
          continue;
        }
        final keepGoing = await _handle(type, decoded);
        if (!keepGoing) return;
      }
    } catch (_) {}
    await close();
  }

  Future<bool> _handle(String type, Map decoded) async {
    final service = this.service;
    final host = service.host;
    if (type == 'hello') {
      final browserType = decoded['browser']?.toString() ?? '';
      final name = (decoded['name']?.toString() ?? '').trim();
      browserName = name.length > 60 ? name.substring(0, 60) : name;
      if (isPairing) {
        await service._finishPairing(
          this,
          browserType,
          browserName.isEmpty ? 'Browser' : browserName,
        );
        if (browser == null) return false;
      } else {
        browser = _matchBrowser();
        if (browser == null) {
          await close();
          return false;
        }
      }
      final current = browser!;
      await send({
        't': 'hello',
        'ver': 1,
        'state': host.isUnlocked ? 'unlocked' : 'locked',
        'comfort': current.comfort.name,
      });
      return true;
    }
    final current = browser ?? _matchBrowser();
    if (current == null) {
      await close();
      return false;
    }
    browser = current;
    if (type == 'find') {
      await _handleFind(decoded);
      return true;
    }
    if (type == 'code') {
      await _handleCode(decoded, current);
      return true;
    }
    if (type == 'link') {
      await _handleLink(decoded, current);
      return true;
    }
    return true;
  }

  PairedBrowser? _matchBrowser() {
    for (final candidate in service.host.bridgeConfig.browsers) {
      try {
        if (constantTimeEquals(
          Uint8List.fromList(base64Decode(candidate.pub)),
          channel.peerPub,
        )) {
          return candidate;
        }
      } catch (_) {}
    }
    return null;
  }

  List<Account> _linkedAccounts(String host) {
    return [
      for (final account in service.host.accountsForBridge())
        if (account.domains.any((d) => hostMatches(d, host))) account,
    ];
  }

  Future<void> _handleFind(Map decoded) async {
    final origin = parseOrigin(decoded['origin']?.toString() ?? '');
    if (origin == null) {
      await send({'t': 'candidates', 'items': const [], 'canLink': false});
      return;
    }
    final linked = _linkedAccounts(origin.host);
    await send({
      't': 'candidates',
      'items': [
        for (final account in linked)
          {
            'id': account.id,
            'issuer': account.issuer,
            'name': account.name,
            'linked': true,
          },
      ],
      if (linked.isEmpty) 'canLink': true,
    });
    service.addAudit(
      browserName,
      origin.host,
      linked.isEmpty ? 'find empty' : 'find ${linked.length}',
    );
  }

  Future<void> _handleCode(Map decoded, PairedBrowser current) async {
    final service = this.service;
    final host = service.host;
    final origin = parseOrigin(decoded['origin']?.toString() ?? '');
    final id = decoded['id']?.toString() ?? '';
    Future<void> deny(BridgeDenyReason reason, String hostName) async {
      await send({'t': 'denied', 'reason': reason.wire});
      service.addAudit(browserName, hostName, 'denied.${reason.wire}');
    }

    final hostName = origin?.host ?? '';
    if (origin == null || id.isEmpty) {
      await deny(BridgeDenyReason.unsupported, hostName);
      return;
    }
    final account = host.bridgeAccount(id);
    if (account == null) {
      await deny(BridgeDenyReason.unlinked, hostName);
      return;
    }
    final linked = account.domains.any((d) => hostMatches(d, origin.host));
    final rateLimited = !service._rateLimiter.allow(current.id);
    final decision = decide(
      BridgeRequest(
        host: origin.host,
        scheme: origin.scheme,
        linked: linked,
        isHotp: account.kind == OtpKind.hotp,
      ),
      BridgeState(
        comfort: current.comfort,
        vaultUnlocked: host.isUnlocked,
        appActive: host.appActive,
        rateLimited: rateLimited,
      ),
    );
    if (decision.verdict == BridgeVerdict.deny) {
      await deny(decision.reason ?? BridgeDenyReason.unsupported, hostName);
      return;
    }
    var approved = true;
    if (decision.verdict == BridgeVerdict.prompt) {
      final choice = await service.raisePrompt(
        kind: BridgePromptKind.code,
        browserName: browserName,
        host: origin.host,
        accountId: account.id,
        accountLabel: account.label,
        candidates: const [],
      );
      approved = choice != null;
    }
    if (!approved) {
      await deny(BridgeDenyReason.declined, hostName);
      return;
    }
    final fresh = host.bridgeAccount(id);
    if (fresh == null) {
      await deny(BridgeDenyReason.unlinked, hostName);
      return;
    }
    final freshDecision = decide(
      BridgeRequest(
        host: origin.host,
        scheme: origin.scheme,
        linked: fresh.domains.any((d) => hostMatches(d, origin.host)),
        isHotp: fresh.kind == OtpKind.hotp,
      ),
      BridgeState(
        comfort: current.comfort,
        vaultUnlocked: host.isUnlocked,
        appActive: host.appActive,
        rateLimited: false,
      ),
    );
    if (freshDecision.verdict == BridgeVerdict.deny) {
      await deny(
        freshDecision.reason ?? BridgeDenyReason.unsupported,
        hostName,
      );
      return;
    }
    final code = host.bridgeCodeFor(id);
    if (code == null) {
      await deny(BridgeDenyReason.unsupported, hostName);
      return;
    }
    await send({
      't': 'code',
      'code': code,
      'validFor': host.bridgeValidFor(id),
    });
    service.addAudit(browserName, origin.host, 'codeServed');
    if (fresh.kind == OtpKind.hotp) {
      await host.advanceBridgeHotp(id);
    }
    final config = service.host.bridgeConfig;
    final browsers = [
      for (final b in config.browsers)
        b.id == current.id ? b.copyWith(lastUsed: service._nowMs()) : b,
    ];
    unawaited(
      service.host.updateBridgeConfig(config.copyWith(browsers: browsers)),
    );
  }

  Future<void> _handleLink(Map decoded, PairedBrowser current) async {
    final service = this.service;
    final host = service.host;
    final origin = parseOrigin(decoded['origin']?.toString() ?? '');
    Future<void> deny(BridgeDenyReason reason) async {
      await send({'t': 'denied', 'reason': reason.wire});
      service.addAudit(browserName, origin?.host ?? '', 'linkDenied');
    }

    if (origin == null) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    if (!host.isUnlocked) {
      await deny(BridgeDenyReason.locked);
      return;
    }
    if (!schemeAllowed(origin.scheme, origin.host)) {
      await deny(BridgeDenyReason.unlinked);
      return;
    }
    final suggested =
        decoded['account']?.toString() ?? decoded['id']?.toString() ?? '';
    final accounts = host.accountsForBridge();
    if (accounts.isEmpty) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    final first =
        accounts.where((a) => a.id == suggested).firstOrNull ?? accounts.first;
    final choice = await service.raisePrompt(
      kind: BridgePromptKind.link,
      browserName: browserName,
      host: origin.host,
      accountId: first.id,
      accountLabel: first.label,
      candidates: [for (final a in accounts) (id: a.id, label: a.label)],
    );
    if (choice == null) {
      await deny(BridgeDenyReason.declined);
      return;
    }
    final account = host.bridgeAccount(choice);
    if (account == null) {
      await deny(BridgeDenyReason.unlinked);
      return;
    }
    final ascii = hostToAscii(origin.host);
    if (!isValidLinkedHost(ascii) && !isValidLinkedHost(origin.host)) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    final linkHost = isValidLinkedHost(ascii)
        ? ascii
        : normalizeHost(origin.host);
    if (account.domains.contains(linkHost)) {
      await send({
        't': 'linked',
        'account': account.id,
        'issuer': account.issuer,
        'name': account.name,
      });
      service.addAudit(browserName, linkHost, 'linked');
      return;
    }
    if (account.domains.length >= 5) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    await host.saveBridgeAccount(
      account.copyWith(domains: [...account.domains, linkHost]),
    );
    await send({
      't': 'linked',
      'account': account.id,
      'issuer': account.issuer,
      'name': account.name,
    });
    service.addAudit(browserName, linkHost, 'linked');
  }
}
