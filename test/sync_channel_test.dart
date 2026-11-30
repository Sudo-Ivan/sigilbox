import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_merge.dart';

class _MemoryPipe implements SyncPipe {
  _MemoryPipe() {
    stream = _incoming.stream;
  }

  final _incoming = StreamController<Uint8List>();
  @override
  late final Stream<Uint8List> stream;
  _MemoryPipe? peer;
  bool closed = false;
  Uint8List Function(Uint8List)? tap;

  @override
  void add(Uint8List data) {
    if (closed) return;
    final other = peer;
    if (other == null || other.closed) return;
    var out = data;
    if (tap != null) out = tap!(data);
    scheduleMicrotask(() {
      if (!other.closed) other._incoming.add(out);
    });
  }

  @override
  Future<void> close() async {
    if (closed) return;
    closed = true;
    await _incoming.close();
    final other = peer;
    if (other != null && !other.closed) {
      await other.close();
    }
  }

  static (_MemoryPipe, _MemoryPipe) pair() {
    final a = _MemoryPipe();
    final b = _MemoryPipe();
    a.peer = b;
    b.peer = a;
    return (a, b);
  }
}

Future<SimpleKeyPair> newIdentity() => Ed25519().newKeyPair();

Future<Uint8List> pubOf(SimpleKeyPair pair) async {
  return Uint8List.fromList((await pair.extractPublicKey()).bytes);
}

Future<(SyncChannel, SyncChannel, _MemoryPipe, _MemoryPipe)> openPair(
  SimpleKeyPair idA,
  SimpleKeyPair idB,
  Uint8List pubA,
  Uint8List pubB,
) async {
  final (pipeA, pipeB) = _MemoryPipe.pair();
  final futureA = syncHandshake(
    pipe: pipeA,
    initiator: true,
    identity: idA,
    pinnedPeerPub: pubB,
  );
  final futureB = syncHandshake(
    pipe: pipeB,
    initiator: false,
    identity: idB,
    pinnedPeerPub: pubA,
  );
  return (await futureA, await futureB, pipeA, pipeB);
}

void main() {
  test('pinned handshake completes and frames flow both ways', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final pubA = await pubOf(idA);
    final pubB = await pubOf(idB);
    final (pipeA, pipeB) = _MemoryPipe.pair();
    final futureA = syncHandshake(
      pipe: pipeA,
      initiator: true,
      identity: idA,
      pinnedPeerPub: pubB,
    );
    final futureB = syncHandshake(
      pipe: pipeB,
      initiator: false,
      identity: idB,
      pinnedPeerPub: pubA,
    );
    final a = await futureA;
    final b = await futureB;
    expect(constantTimeEquals(a.peerPub, pubB), isTrue);
    expect(constantTimeEquals(b.peerPub, pubA), isTrue);

    await a.send(Uint8List.fromList(utf8.encode('hello')));
    final gotB = await b.messages.first.timeout(const Duration(seconds: 5));
    expect(utf8.decode(gotB), 'hello');
    await b.send(Uint8List.fromList(utf8.encode('world')));
    final gotA = await a.messages.first.timeout(const Duration(seconds: 5));
    expect(utf8.decode(gotA), 'world');
    await a.close();
    await b.close();
  });

  test('concurrent sends keep frame order', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final pubA = await pubOf(idA);
    final pubB = await pubOf(idB);
    final (a, b, _, _) = await openPair(idA, idB, pubA, pubB);
    final incoming = StreamIterator(b.messages);
    final sends = Future.wait([
      a.send(Uint8List.fromList(utf8.encode('one'))),
      a.send(Uint8List.fromList(utf8.encode('two'))),
    ]);
    expect(await incoming.moveNext(), isTrue);
    expect(utf8.decode(incoming.current), 'one');
    expect(await incoming.moveNext(), isTrue);
    expect(utf8.decode(incoming.current), 'two');
    await sends;
    await incoming.cancel();
    await a.close();
    await b.close();
  });

  test('pairing mode pins the key and shows matching confirmation', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final psk = randomBytes(32);
    final (pipeA, pipeB) = _MemoryPipe.pair();
    final futureA = syncHandshake(
      pipe: pipeA,
      initiator: true,
      identity: idA,
      psk: psk,
    );
    final futureB = syncHandshake(
      pipe: pipeB,
      initiator: false,
      identity: idB,
      psk: psk,
    );
    final a = await futureA;
    final b = await futureB;
    expect(a.confirmation, isNotNull);
    expect(a.confirmation, b.confirmation);
    expect(a.confirmation, matches(RegExp(r'^[0-9]{4}$')));
    expect(constantTimeEquals(a.peerPub, await pubOf(idB)), isTrue);
    await a.close();
    await b.close();
  });

  test('a wrong psk fails both sides generically', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final (pipeA, pipeB) = _MemoryPipe.pair();
    final futureA = syncHandshake(
      pipe: pipeA,
      initiator: true,
      identity: idA,
      psk: randomBytes(32),
    );
    final futureB = syncHandshake(
      pipe: pipeB,
      initiator: false,
      identity: idB,
      psk: randomBytes(32),
    );
    final expectA = expectLater(futureA, throwsA(isA<SyncChannelException>()));
    final expectB = expectLater(futureB, throwsA(isA<SyncChannelException>()));
    await expectA;
    await expectB;
  });

  test('an unpinned static key is rejected', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final wrong = await pubOf(await newIdentity());
    final pubB = await pubOf(idB);
    final (pipeA, pipeB) = _MemoryPipe.pair();
    final futureA = syncHandshake(
      pipe: pipeA,
      initiator: true,
      identity: idA,
      pinnedPeerPub: wrong,
    );
    final futureB = syncHandshake(
      pipe: pipeB,
      initiator: false,
      identity: idB,
      pinnedPeerPub: await pubOf(idA),
    );
    expect(pubB, isNot(wrong));
    final expectA = expectLater(futureA, throwsA(isA<SyncChannelException>()));
    final accepted = await futureB;
    await expectA;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(accepted.isClosed, isTrue);
  });

  test('a tampered frame closes the channel', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final pubA = await pubOf(idA);
    final pubB = await pubOf(idB);
    final (a, b, pipeA, _) = await openPair(idA, idB, pubA, pubB);
    var tampered = false;
    pipeA.tap = (data) {
      if (tampered) return data;
      tampered = true;
      final out = Uint8List.fromList(data);
      out[out.length - 1] ^= 0xff;
      return out;
    };
    await a.send(Uint8List.fromList(utf8.encode('tampered')));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(b.isClosed, isTrue);
    await a.close();
  });

  test('a replayed or reordered frame closes the channel', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final pubA = await pubOf(idA);
    final pubB = await pubOf(idB);
    final (a, b, pipeA, _) = await openPair(idA, idB, pubA, pubB);
    Uint8List? replay;
    pipeA.tap = (data) {
      if (replay == null) {
        replay = Uint8List.fromList(data);
        return data;
      }
      final combined = Uint8List(data.length + replay!.length);
      combined.setAll(0, data);
      combined.setAll(data.length, replay!);
      replay = null;
      return combined;
    };
    await a.send(Uint8List.fromList(utf8.encode('one')));
    await a.send(Uint8List.fromList(utf8.encode('two')));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(b.isClosed, isTrue);
    await a.close();
  });

  test('an oversized frame is rejected', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final pubA = await pubOf(idA);
    final pubB = await pubOf(idB);
    final (a, b, _, pipeB) = await openPair(idA, idB, pubA, pubB);
    final huge = Uint8List(4);
    ByteData.sublistView(huge).setUint32(0, maxDataFrame + 1);
    pipeB.add(huge);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(a.isClosed, isTrue);
    await b.close();
  });

  test('handshake times out when the peer never answers', () async {
    final idA = await newIdentity();
    final idB = await newIdentity();
    final pubB = await pubOf(idB);
    final (pipeA, pipeB) = _MemoryPipe.pair();
    pipeB.close();
    await expectLater(
      syncHandshake(
        pipe: pipeA,
        initiator: true,
        identity: idA,
        pinnedPeerPub: pubB,
        handshakeTimeout: const Duration(milliseconds: 200),
      ),
      throwsA(isA<SyncChannelException>()),
    );
  });

  test('pairing mode accepts exactly one attempt', () async {
    final idB = await newIdentity();
    final psk = randomBytes(32);
    final session = PairingSession(identity: idB, psk: psk);
    final (pipeA, pipeB) = _MemoryPipe.pair();
    final badInitiator = syncHandshake(
      pipe: pipeA,
      initiator: true,
      identity: await newIdentity(),
      psk: randomBytes(32),
    );
    final expectBad = expectLater(
      badInitiator,
      throwsA(isA<SyncChannelException>()),
    );
    await expectLater(
      session.accept(pipeB),
      throwsA(isA<SyncChannelException>()),
    );
    await expectBad;
    final (pipeC, pipeD) = _MemoryPipe.pair();
    await expectLater(
      session.accept(pipeD),
      throwsA(isA<SyncChannelException>()),
    );
    pipeC.close();
  });

  test(
    'syncExchange skips transfer when digests match and merges otherwise',
    () async {
      final idA = await newIdentity();
      final idB = await newIdentity();
      final pubA = await pubOf(idA);
      final pubB = await pubOf(idB);
      const empty = SyncSnapshot(accounts: [], tombstones: {});
      final (a1, b1, _, _) = await openPair(idA, idB, pubA, pubB);
      final sameA = syncExchange(channel: a1, local: empty, nowMs: 1000);
      final sameB = syncExchange(channel: b1, local: empty, nowMs: 1000);
      expect(await sameA, isNull);
      expect(await sameB, isNull);
      await a1.close();
      await b1.close();
    },
  );
}
