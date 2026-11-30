// Generates the cross-implementation test vectors for the browser bridge
// from the real Dart channel code. Used by tool/gen_bridge_vectors.dart to
// write extension/test/vectors/handshake.json and by the drift test to
// regenerate and compare in memory.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:sigilbox/bridge/bridge_relay_client.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/sync/pairing_code.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_service.dart';

class MemoryPipe implements SyncPipe {
  MemoryPipe() {
    stream = _incoming.stream;
  }

  final _incoming = StreamController<Uint8List>();
  @override
  late final Stream<Uint8List> stream;
  MemoryPipe? peer;
  bool closed = false;
  final List<String> sentHex = [];

  @override
  void add(Uint8List data) {
    sentHex.add(hexEncode(data));
    if (closed) return;
    final other = peer;
    if (other == null || other.closed) return;
    scheduleMicrotask(() {
      if (!other.closed) other._incoming.add(Uint8List.fromList(data));
    });
  }

  @override
  Future<void> close() async {
    if (closed) return;
    closed = true;
    await _incoming.close();
    final other = peer;
    if (other != null && !other.closed) unawaited(other.close());
  }

  static (MemoryPipe, MemoryPipe) pair() {
    final a = MemoryPipe();
    final b = MemoryPipe();
    a.peer = b;
    b.peer = a;
    return (a, b);
  }
}

String hexEncodeBytes(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Uint8List hexBytes(String hex) {
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

Future<SimpleKeyPair> x25519FromBytes(Uint8List priv, Uint8List pub) {
  return Future.value(
    SimpleKeyPairData(
      priv,
      publicKey: SimplePublicKey(pub, type: KeyPairType.x25519),
      type: KeyPairType.x25519,
    ),
  );
}

Future<({Uint8List priv, Uint8List pub})> x25519FromSeed(String seed) async {
  final priv = hexBytes(seed);
  final pair = await X25519().newKeyPairFromSeed(priv);
  return (
    priv: priv,
    pub: Uint8List.fromList((await pair.extractPublicKey()).bytes),
  );
}

Future<({Uint8List priv, Uint8List pub})> ed25519FromSeed(String seed) async {
  final priv = hexBytes(seed);
  final pair = await Ed25519().newKeyPairFromSeed(priv);
  return (
    priv: priv,
    pub: Uint8List.fromList((await pair.extractPublicKey()).bytes),
  );
}

class _Fixed {
  _Fixed(this.privHex, this.pubHex, this.pair);
  final String privHex;
  final String pubHex;
  final SimpleKeyPair pair;
}

Future<_Fixed> _xFixed(String seed) async {
  final key = await x25519FromSeed(seed);
  return _Fixed(
    hexEncodeBytes(key.priv),
    hexEncodeBytes(key.pub),
    await x25519FromBytes(key.priv, key.pub),
  );
}

Future<Map<String, Object?>> _runScenario({
  required bool pairing,
  required _Fixed ephI,
  required _Fixed ephR,
  required Uint8List nonceI,
  required Uint8List nonceR,
  required SimpleKeyPair idI,
  required SimpleKeyPair idR,
  required Uint8List pubI,
  required Uint8List pubR,
  Uint8List? psk,
}) async {
  final (pipeI, pipeR) = MemoryPipe.pair();
  final futureI = syncHandshake(
    pipe: pipeI,
    initiator: true,
    identity: idI,
    pinnedPeerPub: pairing ? null : pubR,
    psk: psk,
    label: bridgeChannelLabel,
    // ignore: invalid_use_of_visible_for_testing_member
    fixedEphemeral: ephI.pair,
    // ignore: invalid_use_of_visible_for_testing_member
    fixedNonce: nonceI,
  );
  final futureR = syncHandshake(
    pipe: pipeR,
    initiator: false,
    identity: idR,
    pinnedPeerPub: pairing ? null : pubI,
    psk: psk,
    label: bridgeChannelLabel,
    // ignore: invalid_use_of_visible_for_testing_member
    fixedEphemeral: ephR.pair,
    // ignore: invalid_use_of_visible_for_testing_member
    fixedNonce: nonceR,
  );
  final channelI = await futureI;
  final channelR = await futureR;

  // replicate the key schedule from the fixed inputs and prove it by
  // decrypting the captured auth frames
  final x = X25519();
  final shared = await x.sharedSecretKey(
    keyPair: ephI.pair,
    remotePublicKey: SimplePublicKey(
      hexBytes(ephR.pubHex),
      type: KeyPairType.x25519,
    ),
  );
  final dh = Uint8List.fromList(await shared.extractBytes());
  final label = utf8.encode(bridgeChannelLabel);
  final transcript = await Sha256().hash([
    ...label,
    1,
    ...hexBytes(ephI.pubHex),
    ...nonceI,
    ...hexBytes(ephR.pubHex),
    ...nonceR,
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

  final kIR = await expand('$bridgeChannelLabel|i2r');
  final kRI = await expand('$bridgeChannelLabel|r2i');
  wipeKey(dh);

  // frames on the wire are 4-byte length prefixed; strip the prefix
  String stripLen(String frameHex) {
    final raw = hexBytes(frameHex);
    final length = ByteData.sublistView(raw).getUint32(0);
    if (length + 4 != raw.length) throw StateError('bad frame capture');
    return hexEncodeBytes(raw.sublist(4));
  }

  Future<Uint8List> openFrame(
    String keyHex,
    int counter,
    String frameHex,
    String direction,
  ) async {
    final body = hexBytes(stripLen(frameHex));
    final key = hexBytes(keyHex);
    final algorithm = AesGcm.with256bits();
    final secret = await algorithm.newSecretKeyFromBytes(key);
    final header = Uint8List(4);
    ByteData.sublistView(header).setUint32(0, body.length);
    final nonce = Uint8List(12);
    ByteData.sublistView(nonce).setUint32(4, counter ~/ 0x100000000);
    ByteData.sublistView(nonce).setUint32(8, counter & 0xffffffff);
    final split = body.length - 16;
    final clear = await algorithm.decrypt(
      SecretBox(
        body.sublist(0, split),
        nonce: nonce,
        mac: Mac(body.sublist(split)),
      ),
      secretKey: secret,
      aad: [...header, ...utf8.encode(direction)],
    );
    return Uint8List.fromList(clear);
  }

  // capture ordering: pipeI sent hello, auth-I, then data; pipeR sent
  // reply, auth-R, then data.
  final authIHex = pipeI.sentHex[1];
  final authRHex = pipeR.sentHex[1];
  final authI = await openFrame(hexEncodeBytes(kIR), 0, authIHex, 'i2r');
  final authR = await openFrame(hexEncodeBytes(kRI), 0, authRHex, 'r2i');
  if (!constantTimeEquals(authI.sublist(0, 32), pubI)) {
    throw StateError('replicated keys do not decrypt initiator auth');
  }
  if (!constantTimeEquals(authR.sublist(0, 32), pubR)) {
    throw StateError('replicated keys do not decrypt responder auth');
  }

  // data frames: two each way with fixed plaintexts
  const textsI = ['{"t":"hello","ver":1}', '{"t":"ping"}'];
  const textsR = ['{"t":"hello","ver":1,"state":"unlocked"}', '{"t":"pong"}'];
  for (final text in textsI) {
    await channelI.send(Uint8List.fromList(utf8.encode(text)));
  }
  for (final text in textsR) {
    await channelR.send(Uint8List.fromList(utf8.encode(text)));
  }
  await Future<void>.delayed(const Duration(milliseconds: 20));
  final dataI = <Map<String, Object?>>[];
  for (var i = 0; i < textsI.length; i++) {
    final frameHex = pipeI.sentHex[2 + i];
    final plain = await openFrame(hexEncodeBytes(kIR), 1 + i, frameHex, 'i2r');
    if (utf8.decode(plain) != textsI[i]) {
      throw StateError('data frame mismatch initiator');
    }
    dataI.add({'plain': textsI[i], 'frame': stripLen(frameHex)});
  }
  final dataR = <Map<String, Object?>>[];
  for (var i = 0; i < textsR.length; i++) {
    final frameHex = pipeR.sentHex[2 + i];
    final plain = await openFrame(hexEncodeBytes(kRI), 1 + i, frameHex, 'r2i');
    if (utf8.decode(plain) != textsR[i]) {
      throw StateError('data frame mismatch responder');
    }
    dataR.add({'plain': textsR[i], 'frame': stripLen(frameHex)});
  }

  // negative vector: the initiator auth plaintext with a corrupted signature
  final badAuth = Uint8List.fromList(authI);
  badAuth[40] = badAuth[40] ^ 0x01;

  await channelI.close();
  await channelR.close();

  final helloI = hexBytes(pipeI.sentHex[0]).sublist(4);
  final replyR = hexBytes(pipeR.sentHex[0]).sublist(4);
  return {
    'initiatorEphemeralPriv': ephI.privHex,
    'initiatorEphemeralPub': ephI.pubHex,
    'responderEphemeralPriv': ephR.privHex,
    'responderEphemeralPub': ephR.pubHex,
    'initiatorNonce': hexEncodeBytes(nonceI),
    'responderNonce': hexEncodeBytes(nonceR),
    'initiatorStaticPriv': hexEncodeBytes(await idI.extractPrivateKeyBytes()),
    'initiatorStaticPub': hexEncodeBytes(pubI),
    'responderStaticPriv': hexEncodeBytes(await idR.extractPrivateKeyBytes()),
    'responderStaticPub': hexEncodeBytes(pubR),
    if (psk != null) 'psk': hexEncodeBytes(psk),
    'transcript': hexEncodeBytes(t),
    'keyI2R': hexEncodeBytes(kIR),
    'keyR2I': hexEncodeBytes(kRI),
    if (channelI.confirmation != null) 'confirmation': channelI.confirmation,
    'helloFrame': hexEncodeBytes(helloI),
    'replyFrame': hexEncodeBytes(replyR),
    'authInitiator': {
      'plain': hexEncodeBytes(authI),
      'frame': stripLen(authIHex),
    },
    'authResponder': {
      'plain': hexEncodeBytes(authR),
      'frame': stripLen(authRHex),
    },
    'badSignatureAuth': hexEncodeBytes(badAuth),
    'dataI2R': dataI,
    'dataR2I': dataR,
  };
}

Future<Map<String, Object?>> generateBridgeVectors() async {
  final wordlist = await loadPairingWordlistTest();
  final words = [
    wordlist[0],
    wordlist[1],
    wordlist[2],
    wordlist[3],
    wordlist[4],
    wordlist[5],
  ];
  final secret = decodePairingWords(words, wordlist);
  final psk = await pairingPsk(secret);

  final ephI = await _xFixed(
    '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f',
  );
  final ephR = await _xFixed(
    'f0e1d2c3b4a5968778695a4b3c2d1e0f00112233445566778899aabbccddeeff',
  );
  final idISeed = await ed25519FromSeed(
    '1010101010101010101010101010101010101010101010101010101010101010',
  );
  final idRSeed = await ed25519FromSeed(
    '2020202020202020202020202020202020202020202020202020202020202020',
  );
  final idI = await ed25519FromBytes(idISeed.priv, idISeed.pub);
  final idR = await ed25519FromBytes(idRSeed.priv, idRSeed.pub);
  final nonceI = hexBytes('aa' * 16);
  final nonceR = hexBytes('bb' * 16);

  final pinned = await _runScenario(
    pairing: false,
    ephI: ephI,
    ephR: ephR,
    nonceI: nonceI,
    nonceR: nonceR,
    idI: idI,
    idR: idR,
    pubI: idISeed.pub,
    pubR: idRSeed.pub,
  );
  final pairing = await _runScenario(
    pairing: true,
    ephI: ephI,
    ephR: ephR,
    nonceI: nonceI,
    nonceR: nonceR,
    idI: idI,
    idR: idR,
    pubI: idISeed.pub,
    pubR: idRSeed.pub,
    psk: psk,
  );

  final beacon = await peerBeaconKey(psk, idISeed.pub, idRSeed.pub);
  final room = await bridgeRoomId(beacon);

  return {
    'version': 1,
    'label': bridgeChannelLabel,
    'notes':
        'Generated from the real Dart channel code in lib/sync/sync_channel.dart. '
        'Frames are the WebSocket binary message '
        'bodies (the 4-byte length prefix of the raw socket transport is '
        'stripped). Nonce for frame counter n is 12 zero bytes except '
        'uint32 big-endian at offset 4 (high) and offset 8 (low).',
    'pairingCode': {
      'words': words,
      'secret': hexEncodeBytes(secret),
      'psk': hexEncodeBytes(psk),
      'beaconKey': hexEncodeBytes(beacon),
      'beaconKeyPubs': [
        hexEncodeBytes(idISeed.pub),
        hexEncodeBytes(idRSeed.pub),
      ],
      'roomId': room,
    },
    'pinned': pinned,
    'pairing': pairing,
    'messages': {
      'helloExt': {
        't': 'hello',
        'ver': 1,
        'browser': 'firefox',
        'name': 'Firefox on thinkpad',
      },
      'helloApp': {
        't': 'hello',
        'ver': 1,
        'state': 'unlocked',
        'comfort': 'ask',
      },
      'find': {'t': 'find', 'origin': 'https://github.com'},
      'candidates': {
        't': 'candidates',
        'items': [
          {
            'id': 'ab12cd34ef56ab78',
            'issuer': 'GitHub',
            'name': 'ivan',
            'linked': true,
          },
        ],
      },
      'candidatesEmpty': {
        't': 'candidates',
        'items': <Object?>[],
        'canLink': true,
      },
      'codeRequest': {
        't': 'code',
        'id': 'ab12cd34ef56ab78',
        'origin': 'https://github.com',
      },
      'codeResponse': {'t': 'code', 'code': '123456', 'validFor': 17},
      'denied': {'t': 'denied', 'reason': 'locked'},
      'link': {
        't': 'link',
        'id': 'ab12cd34ef56ab78',
        'origin': 'https://github.com',
      },
      'linked': {'t': 'linked'},
      'ping': {'t': 'ping'},
    },
  };
}

// test hook: the real asset load needs a flutter binding, so tests pass a
// wordlist loader. The generator binary uses the asset directly.
Future<List<String>> loadPairingWordlistTest() => loadPairingWordlist();
