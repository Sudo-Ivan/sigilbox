import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/sync/sync_merge.dart';

const syncChannelLabel = 'sigilbox-sync-v1';
const maxHandshakeFrame = 512;
const maxDataFrame = 4 * 1024 * 1024;

class SyncChannelException implements Exception {
  const SyncChannelException();
  @override
  String toString() => 'sync channel failure';
}

abstract class SyncPipe {
  Stream<Uint8List> get stream;
  void add(Uint8List data);
  Future<void> close();
}

bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

class _FrameReader {
  _FrameReader(SyncPipe pipe) {
    _sub = pipe.stream.listen(
      _onData,
      onError: (_) => _fail(),
      onDone: _finish,
      cancelOnError: true,
    );
  }

  int maxFrame = maxHandshakeFrame;
  late final StreamSubscription<Uint8List> _sub;
  List<int> _buf = [];
  final List<Uint8List> _frames = [];
  Completer<void>? _waiter;
  bool _done = false;
  bool _failed = false;

  void _onData(Uint8List data) {
    if (_done || _failed) return;
    _buf.addAll(data);
    while (_buf.length >= 4) {
      final length =
          (_buf[0] << 24) | (_buf[1] << 16) | (_buf[2] << 8) | _buf[3];
      if (length > maxFrame) {
        _fail();
        return;
      }
      if (_buf.length < 4 + length) break;
      _frames.add(Uint8List.fromList(_buf.sublist(4, 4 + length)));
      _buf = _buf.sublist(4 + length);
    }
    _wake();
  }

  void _wake() {
    final waiter = _waiter;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
    _waiter = null;
  }

  void _finish() {
    _done = true;
    _wake();
  }

  void _fail() {
    _failed = true;
    _wake();
  }

  Future<Uint8List?> next() async {
    for (;;) {
      if (_frames.isNotEmpty) return _frames.removeAt(0);
      if (_failed) throw const SyncChannelException();
      if (_done) return null;
      _waiter = Completer<void>();
      await _waiter!.future;
    }
  }

  Future<void> dispose() => _sub.cancel();
}

Uint8List _frame(Uint8List body) {
  final out = Uint8List(4 + body.length);
  ByteData.sublistView(out).setUint32(0, body.length);
  out.setAll(4, body);
  return out;
}

Uint8List _nonce(int counter) {
  final nonce = Uint8List(12);
  final data = ByteData.sublistView(nonce);
  data.setUint32(4, counter ~/ 0x100000000);
  data.setUint32(8, counter & 0xffffffff);
  return nonce;
}

Future<Uint8List> _seal(
  Uint8List key,
  int counter,
  Uint8List plaintext,
  String direction,
) async {
  final algorithm = AesGcm.with256bits();
  final secret = await algorithm.newSecretKeyFromBytes(key);
  final header = Uint8List(4);
  ByteData.sublistView(header).setUint32(0, plaintext.length + 16);
  final box = await algorithm.encrypt(
    plaintext,
    secretKey: secret,
    nonce: _nonce(counter),
    aad: [...header, ...utf8.encode(direction)],
  );
  final out = Uint8List(box.cipherText.length + box.mac.bytes.length);
  out.setAll(0, box.cipherText);
  out.setAll(box.cipherText.length, box.mac.bytes);
  return out;
}

Future<Uint8List> _open(
  Uint8List key,
  int counter,
  Uint8List ciphertext,
  String direction,
) async {
  if (ciphertext.length < 16) throw const SyncChannelException();
  final algorithm = AesGcm.with256bits();
  final secret = await algorithm.newSecretKeyFromBytes(key);
  final header = Uint8List(4);
  ByteData.sublistView(header).setUint32(0, ciphertext.length);
  final split = ciphertext.length - 16;
  try {
    final clear = await algorithm.decrypt(
      SecretBox(
        ciphertext.sublist(0, split),
        nonce: _nonce(counter),
        mac: Mac(ciphertext.sublist(split)),
      ),
      secretKey: secret,
      aad: [...header, ...utf8.encode(direction)],
    );
    return Uint8List.fromList(clear);
  } on SecretBoxAuthenticationError {
    throw const SyncChannelException();
  }
}

void wipeKey(Uint8List key) {
  for (var i = 0; i < key.length; i++) {
    key[i] = 0;
  }
}

Future<SimpleKeyPair> ed25519FromBytes(Uint8List priv, Uint8List pub) async {
  return SimpleKeyPairData(
    priv,
    publicKey: SimplePublicKey(pub, type: KeyPairType.ed25519),
    type: KeyPairType.ed25519,
  );
}

class SyncChannel {
  SyncChannel._({
    required this.pipe,
    required this.peerPub,
    required this.confirmation,
    required this._sendKey,
    required this._recvKey,
    required this._sendDirection,
    required this._recvDirection,
    required this._reader,
    required this._sendCounter,
    required this._recvCounter,
    this._idle = const Duration(seconds: 30),
    Duration sessionTimeout = const Duration(minutes: 2),
  }) {
    _reader.maxFrame = maxDataFrame;
    _sessionTimer = Timer(sessionTimeout, close);
    unawaited(_loop());
  }

  final SyncPipe pipe;
  final Uint8List peerPub;
  final String? confirmation;
  final Uint8List _sendKey;
  final Uint8List _recvKey;
  final String _sendDirection;
  final String _recvDirection;
  final _FrameReader _reader;
  final Duration _idle;
  Timer? _sessionTimer;
  int _sendCounter;
  int _recvCounter;
  bool _closed = false;
  Future<void> _sendChain = Future<void>.value();
  final _messages = StreamController<Uint8List>();

  Stream<Uint8List> get messages => _messages.stream;

  bool get isClosed => _closed;

  Future<void> send(Uint8List plaintext) {
    if (_closed) throw const SyncChannelException();
    if (_sendCounter < 0) {
      unawaited(close());
      throw const SyncChannelException();
    }
    final counter = _sendCounter++;
    final key = Uint8List.fromList(_sendKey);
    final data = Uint8List.fromList(plaintext);
    final direction = _sendDirection;
    final task = _sendChain.then((_) async {
      if (_closed) return;
      try {
        final body = await _seal(key, counter, data, direction);
        if (!_closed) pipe.add(_frame(body));
      } catch (_) {
        unawaited(close());
        rethrow;
      } finally {
        wipeKey(key);
      }
    });
    _sendChain = task.catchError((_) {});
    return task;
  }

  Future<void> _loop() async {
    try {
      for (;;) {
        final frame = await _reader.next().timeout(_idle);
        if (frame == null) break;
        if (_recvCounter < 0) throw const SyncChannelException();
        final plain = await _open(
          _recvKey,
          _recvCounter,
          frame,
          _recvDirection,
        );
        _recvCounter++;
        if (!_messages.isClosed) _messages.add(plain);
      }
      await close();
    } catch (_) {
      await close();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _sessionTimer?.cancel();
    await _reader.dispose();
    try {
      await pipe.close();
    } catch (_) {}
    wipeKey(_sendKey);
    wipeKey(_recvKey);
    if (!_messages.isClosed) unawaited(_messages.close());
  }
}

Future<SyncChannel> syncHandshake({
  required SyncPipe pipe,
  required bool initiator,
  required SimpleKeyPair identity,
  Uint8List? pinnedPeerPub,
  List<Uint8List>? pinnedPeerPubs,
  Uint8List? psk,
  String label = syncChannelLabel,
  Duration handshakeTimeout = const Duration(seconds: 10),
  Duration idleTimeout = const Duration(seconds: 30),
  Duration sessionTimeout = const Duration(minutes: 2),
  @visibleForTesting SimpleKeyPair? fixedEphemeral,
  @visibleForTesting Uint8List? fixedNonce,
}) async {
  final reader = _FrameReader(pipe);
  final pinned = <Uint8List>[?pinnedPeerPub, ...?pinnedPeerPubs];
  try {
    return await _handshake(
      pipe,
      reader,
      initiator,
      identity,
      pinned,
      psk,
      label,
      idleTimeout,
      sessionTimeout,
      fixedEphemeral,
      fixedNonce,
    ).timeout(
      handshakeTimeout,
      onTimeout: () => throw const SyncChannelException(),
    );
  } catch (_) {
    await reader.dispose();
    try {
      await pipe.close();
    } catch (_) {}
    rethrow;
  }
}

Future<SyncChannel> _handshake(
  SyncPipe pipe,
  _FrameReader reader,
  bool initiator,
  SimpleKeyPair identity,
  List<Uint8List> pinnedPeerPubs,
  Uint8List? psk,
  String channelLabel,
  Duration idleTimeout,
  Duration sessionTimeout,
  SimpleKeyPair? fixedEphemeral,
  Uint8List? fixedNonce,
) async {
  final label = utf8.encode(channelLabel);
  final x = X25519();
  final ephemeral = fixedEphemeral ?? await x.newKeyPair();
  final ephemeralPub = (await ephemeral.extractPublicKey()).bytes;
  final nonce = fixedNonce ?? randomBytes(16);
  late final Uint8List eI;
  late final Uint8List nI;
  late final Uint8List eR;
  late final Uint8List nR;
  if (initiator) {
    final hello = Uint8List(1 + 32 + 16);
    hello[0] = 1;
    hello.setAll(1, ephemeralPub);
    hello.setAll(33, nonce);
    pipe.add(_frame(hello));
    final reply = await reader.next();
    if (reply == null || reply.length != 48) {
      throw const SyncChannelException();
    }
    eI = Uint8List.fromList(ephemeralPub);
    nI = nonce;
    eR = reply.sublist(0, 32);
    nR = reply.sublist(32, 48);
  } else {
    final hello = await reader.next();
    if (hello == null || hello.length != 49 || hello[0] != 1) {
      throw const SyncChannelException();
    }
    eI = hello.sublist(1, 33);
    nI = hello.sublist(33, 49);
    eR = Uint8List.fromList(ephemeralPub);
    nR = nonce;
    final reply = Uint8List(32 + 16);
    reply.setAll(0, ephemeralPub);
    reply.setAll(32, nonce);
    pipe.add(_frame(reply));
  }
  final shared = await x.sharedSecretKey(
    keyPair: ephemeral,
    remotePublicKey: SimplePublicKey(
      initiator ? eR : eI,
      type: KeyPairType.x25519,
    ),
  );
  final dh = Uint8List.fromList(await shared.extractBytes());
  if (dh.every((byte) => byte == 0)) {
    wipeKey(dh);
    throw const SyncChannelException();
  }
  final transcript = await Sha256().hash([
    ...label,
    1,
    ...eI,
    ...nI,
    ...eR,
    ...nR,
  ]);
  final t = Uint8List.fromList(transcript.bytes);
  final salt = psk == null ? t : Uint8List.fromList([...t, ...psk]);
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  Future<Uint8List> expand(String info) async {
    final key = await hkdf.deriveKey(
      secretKey: SecretKey(dh),
      nonce: salt,
      info: utf8.encode(info),
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  final kIR = await expand('$channelLabel|i2r');
  final kRI = await expand('$channelLabel|r2i');
  String? confirmation;
  if (psk != null) {
    final confirmKey = await hkdf.deriveKey(
      secretKey: SecretKey(dh),
      nonce: salt,
      info: utf8.encode('confirm'),
    );
    final digits = await confirmKey.extractBytes();
    final value = ByteData.sublistView(Uint8List.fromList(digits)).getUint32(0);
    confirmation = (value % 10000).toString().padLeft(4, '0');
  }
  wipeKey(dh);
  final staticPub = Uint8List.fromList(
    (await identity.extractPublicKey()).bytes,
  );
  final role = initiator ? 'I' : 'R';
  final peerRole = initiator ? 'R' : 'I';
  final ed = Ed25519();
  final signature = await ed.sign(
    Uint8List.fromList([
      ...label,
      ...utf8.encode('auth'),
      role.codeUnitAt(0),
      ...t,
    ]),
    keyPair: identity,
  );
  final auth = <int>[...staticPub, ...signature.bytes];
  if (psk != null) {
    final mac = await Hmac.sha256().calculateMac([
      ...utf8.encode('pair'),
      ..._roleByte(role),
      ...t,
      ...staticPub,
    ], secretKey: SecretKey(psk));
    auth.addAll(mac.bytes);
  }
  final sendKey = initiator ? kIR : kRI;
  final recvKey = initiator ? kRI : kIR;
  final sendDirection = initiator ? 'i2r' : 'r2i';
  final recvDirection = initiator ? 'r2i' : 'i2r';
  final sealedAuth = await _seal(
    sendKey,
    0,
    Uint8List.fromList(auth),
    sendDirection,
  );
  pipe.add(_frame(sealedAuth));
  final peerFrame = await reader.next();
  if (peerFrame == null) throw const SyncChannelException();
  final peerAuth = await _open(recvKey, 0, peerFrame, recvDirection);
  final expected = psk == null ? 96 : 128;
  if (peerAuth.length != expected) throw const SyncChannelException();
  final theirPub = peerAuth.sublist(0, 32);
  final theirSig = peerAuth.sublist(32, 96);
  var valid = true;
  if (psk != null) {
    final expectedMac = await Hmac.sha256().calculateMac([
      ...utf8.encode('pair'),
      ..._roleByte(peerRole),
      ...t,
      ...theirPub,
    ], secretKey: SecretKey(psk));
    if (!constantTimeEquals(expectedMac.bytes, peerAuth.sublist(96, 128))) {
      valid = false;
    }
  } else if (!pinnedPeerPubs.any(
    (pinned) => constantTimeEquals(pinned, theirPub),
  )) {
    valid = false;
  }
  final sigOk = await ed.verify(
    Uint8List.fromList([
      ...label,
      ...utf8.encode('auth'),
      peerRole.codeUnitAt(0),
      ...t,
    ]),
    signature: Signature(
      theirSig,
      publicKey: SimplePublicKey(theirPub, type: KeyPairType.ed25519),
    ),
  );
  if (!sigOk) valid = false;
  if (!valid) throw const SyncChannelException();
  return SyncChannel._(
    pipe: pipe,
    peerPub: Uint8List.fromList(theirPub),
    confirmation: confirmation,
    sendKey: sendKey,
    recvKey: recvKey,
    sendDirection: sendDirection,
    recvDirection: recvDirection,
    reader: reader,
    sendCounter: 1,
    recvCounter: 1,
    idle: idleTimeout,
    sessionTimeout: sessionTimeout,
  );
}

List<int> _roleByte(String role) => [role.codeUnitAt(0)];

class PairingSession {
  PairingSession({
    required this.identity,
    required this.psk,
    this.lifetime = const Duration(seconds: 120),
  });

  final SimpleKeyPair identity;
  final Uint8List psk;
  final Duration lifetime;
  final DateTime _started = DateTime.now();
  bool _used = false;

  bool get expired => DateTime.now().difference(_started) >= lifetime;

  Future<SyncChannel> accept(
    SyncPipe pipe, {
    String label = syncChannelLabel,
    Duration handshakeTimeout = const Duration(seconds: 10),
    Duration idleTimeout = const Duration(seconds: 30),
    Duration sessionTimeout = const Duration(minutes: 2),
  }) async {
    if (_used || expired) {
      throw const SyncChannelException();
    }
    _used = true;
    return syncHandshake(
      pipe: pipe,
      initiator: false,
      identity: identity,
      psk: psk,
      label: label,
      handshakeTimeout: handshakeTimeout,
      idleTimeout: idleTimeout,
      sessionTimeout: sessionTimeout,
    );
  }
}

class SyncSessionResult {
  const SyncSessionResult(this.snapshot, this.report);
  final SyncSnapshot snapshot;
  final MergeReport report;
}

Future<SyncSessionResult?> syncExchange({
  required SyncChannel channel,
  required SyncSnapshot local,
  int? nowMs,
  Duration timeout = const Duration(seconds: 30),
}) async {
  final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
  final incoming = StreamIterator<Uint8List>(channel.messages);
  Future<Uint8List> read() async {
    if (!await incoming.moveNext().timeout(timeout)) {
      throw const SyncChannelException();
    }
    return incoming.current;
  }

  try {
    await channel.send(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({'t': 'hello', 'ver': 1, 'digest': local.digest}),
        ),
      ),
    );
    final helloFrame = await read();
    final hello = jsonDecode(utf8.decode(helloFrame));
    if (hello is! Map || hello['t'] != 'hello' || hello['digest'] is! String) {
      throw const SyncChannelException();
    }
    if (hello['ver'] != 1) throw const SyncChannelException();
    if (hello['digest'] == local.digest) return null;
    await channel.send(
      Uint8List.fromList(
        utf8.encode(jsonEncode({'t': 'snap', ...local.toJson()})),
      ),
    );
    final snapFrame = await read();
    if (snapFrame.length > maxDataFrame) throw const SyncChannelException();
    final snapJson = jsonDecode(utf8.decode(snapFrame));
    if (snapJson is! Map || snapJson['t'] != 'snap') {
      throw const SyncChannelException();
    }
    final remote = SyncSnapshot.fromJson(snapJson);
    final result = mergeSnapshots(local, remote, now);
    await channel.send(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            't': 'done',
            'added': result.report.added,
            'updated': result.report.updated,
            'removed': result.report.removed,
          }),
        ),
      ),
    );
    final doneFrame = await read();
    final done = jsonDecode(utf8.decode(doneFrame));
    if (done is! Map || done['t'] != 'done') {
      throw const SyncChannelException();
    }
    return SyncSessionResult(remote, result.report);
  } on FormatException {
    throw const SyncChannelException();
  } finally {
    await incoming.cancel();
  }
}
