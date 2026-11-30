import 'dart:async';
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
import 'package:sigilbox/bridge/bridge_types.dart';
import 'package:sigilbox/l10n/ui_message.dart';
import 'package:sigilbox/util/coalescing_runner.dart';

export 'package:sigilbox/bridge/bridge_types.dart';

part 'bridge_pairing.dart';
part 'bridge_session.dart';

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

  void setBackground(bool background) {
    final current = _probe;
    if (current is BackgroundAwareProbe) current.setBackground(background);
  }

  Future<void> reload() => _evaluate();

  late final _evaluator = CoalescingRunner(_evaluateNow);

  Future<void> _evaluate() => _evaluator.run();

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
