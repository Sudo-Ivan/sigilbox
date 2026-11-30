import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:sigilbox/bridge/ws_pipe.dart';
import 'package:sigilbox/sync/sync_channel.dart';

Future<String> bridgeRoomId(Uint8List beaconKey) async {
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 16);
  final key = await hkdf.deriveKey(
    secretKey: SecretKey(beaconKey),
    nonce: const [],
    info: utf8.encode('sigilbox-bridge-room'),
  );
  final bytes = await key.extractBytes();
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

// Keeps one outbound waiting socket per room open to the relay. Accepted
// sockets surface on [accepted]; the handshake runs over them exactly as on
// the local listener. When a socket closes before a session starts, or the
// connection drops, the client reconnects with backoff.
class RelayRoomClient {
  RelayRoomClient({
    required this.relayUrl,
    required this.roomId,
    required this.onAccepted,
    this.minBackoff = const Duration(seconds: 2),
    this.maxBackoff = const Duration(minutes: 2),
    this.connectTimeout = const Duration(seconds: 10),
    void Function(SyncPipe)? pipeFactory,
  });

  final String relayUrl;
  final String roomId;
  final void Function(SyncPipe pipe) onAccepted;
  final Duration minBackoff;
  final Duration maxBackoff;
  final Duration connectTimeout;

  bool _stopped = false;
  bool _connecting = false;
  Timer? _retry;
  int _failures = 0;

  String get roomUrl {
    final base = relayUrl.endsWith('/')
        ? relayUrl.substring(0, relayUrl.length - 1)
        : relayUrl;
    return '$base/r/$roomId';
  }

  void start() {
    _stopped = false;
    unawaited(_connect());
  }

  Future<void> stop() async {
    _stopped = true;
    _retry?.cancel();
    _retry = null;
  }

  Future<void> _connect() async {
    if (_stopped || _connecting) return;
    _connecting = true;
    try {
      final pipe = await connectBridgeWebSocket(
        roomUrl,
        timeout: connectTimeout,
      );
      _failures = 0;
      onAccepted(pipe);
      unawaited(
        pipe.stream.drain<void>().catchError((_) {}).whenComplete(() {
          _scheduleRetry();
        }),
      );
    } catch (_) {
      _scheduleRetry();
    } finally {
      _connecting = false;
    }
  }

  void _scheduleRetry() {
    if (_stopped) return;
    final shift = _failures.clamp(0, 8);
    var delayMs = minBackoff.inMilliseconds << shift;
    if (delayMs > maxBackoff.inMilliseconds) {
      delayMs = maxBackoff.inMilliseconds;
    }
    _failures++;
    _retry?.cancel();
    _retry = Timer(Duration(milliseconds: delayMs), () {
      unawaited(_connect());
    });
  }
}
