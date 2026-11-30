import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/bridge/bridge_relay_client.dart';
import 'package:sigilbox/sync/sync_channel.dart';

// In-process fake relay: first socket in a room waits, the second gets
// piped both ways, the room closes when either side closes.
class FakeRelay {
  FakeRelay(this.server);
  final HttpServer server;
  final rooms = <String, List<WebSocket>>{};
  final seenPaths = <String>[];
  StreamSubscription<HttpRequest>? sub;

  static Future<FakeRelay> start() async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    final relay = FakeRelay(server);
    relay.sub = server.listen((request) async {
      relay.seenPaths.add(request.uri.path);
      final match = RegExp(r'^/r/([0-9a-f]{32})$').firstMatch(request.uri.path);
      if (match == null) {
        request.response.statusCode = 404;
        await request.response.close();
        return;
      }
      final room = match.group(1)!;
      final socket = await WebSocketTransformer.upgrade(request);
      final occupants = relay.rooms.putIfAbsent(room, () => []);
      if (occupants.length >= 2) {
        await socket.close();
        return;
      }
      occupants.add(socket);
      if (occupants.length == 2) {
        final a = occupants[0];
        final b = occupants[1];
        void pipe(WebSocket from, WebSocket to) {
          from.listen(
            (data) {
              try {
                to.add(data);
              } catch (_) {}
            },
            onDone: () {
              unawaited(to.close());
            },
            onError: (_) {
              unawaited(to.close());
            },
          );
        }

        pipe(a, b);
        pipe(b, a);
      }
    });
    return relay;
  }

  Future<void> close() async {
    await sub?.cancel();
    for (final occupants in rooms.values) {
      for (final socket in occupants) {
        unawaited(socket.close());
      }
    }
    await server.close(force: true);
  }
}

void main() {
  Future<void> until(bool Function() done, {int seconds = 4}) async {
    final deadline = DateTime.now().add(Duration(seconds: seconds));
    while (!done() && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  test(
    'a waiting socket hands over only once a peer sends the first frame',
    () async {
      final relay = await FakeRelay.start();
      final url = 'ws://127.0.0.1:${relay.server.port}';
      final room = 'aa' * 16;
      final accepted = <SyncPipe>[];
      final client = RelayRoomClient(
        relayUrl: url,
        roomId: room,
        onAccepted: accepted.add,
      );
      client.start();
      await until(() => (relay.rooms[room] ?? []).isNotEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(accepted, isEmpty);

      final ext = await WebSocket.connect('$url/r/$room');
      ext.add(Uint8List.fromList([1, 2, 3]));
      await until(() => accepted.isNotEmpty);
      expect(accepted, hasLength(1));

      final frame = await accepted.single.stream.first.timeout(
        const Duration(seconds: 3),
      );
      expect(frame.length, 7);
      expect(ByteData.sublistView(frame).getUint32(0), 3);
      expect(frame.sublist(4), [1, 2, 3]);

      final reply = ext.first;
      accepted.single.add(Uint8List.fromList([0, 0, 0, 2, 9, 8]));
      expect(await reply.timeout(const Duration(seconds: 3)), [9, 8]);
      await client.stop();
      await ext.close();
      await relay.close();
    },
  );

  test('reconnects a fresh waiting socket after a session ends', () async {
    final relay = await FakeRelay.start();
    final url = 'ws://127.0.0.1:${relay.server.port}';
    final room = 'bb' * 16;
    final accepted = <SyncPipe>[];
    final client = RelayRoomClient(
      relayUrl: url,
      roomId: room,
      onAccepted: accepted.add,
      minBackoff: const Duration(milliseconds: 50),
    );
    client.start();
    await until(() => (relay.rooms[room] ?? []).isNotEmpty);
    final ext = await WebSocket.connect('$url/r/$room');
    ext.add(Uint8List.fromList([1]));
    await until(() => accepted.length == 1);
    expect(accepted, hasLength(1));

    await ext.close();
    await until(
      () => (relay.rooms[room] ?? []).every((s) => s.closeCode != null),
    );
    relay.rooms.remove(room);
    await until(() => (relay.rooms[room] ?? []).isNotEmpty, seconds: 5);
    expect(relay.rooms[room], isNotEmpty);

    final ext2 = await WebSocket.connect('$url/r/$room');
    ext2.add(Uint8List.fromList([2]));
    await until(() => accepted.length == 2);
    expect(accepted, hasLength(2));
    await client.stop();
    await ext2.close();
    await relay.close();
  });

  test('room id derivation is stable hex', () async {
    final room = await bridgeRoomId(
      Uint8List.fromList(utf8.encode('a beacon key of some length!!')),
    );
    expect(room, hasLength(32));
    expect(room, matches(r'^[0-9a-f]+$'));
    final again = await bridgeRoomId(
      Uint8List.fromList(utf8.encode('a beacon key of some length!!')),
    );
    expect(room, again);
  });
}
