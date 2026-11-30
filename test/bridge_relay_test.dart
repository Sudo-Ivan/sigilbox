import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/bridge/bridge_relay_client.dart';
import 'package:sigilbox/bridge/ws_pipe_io.dart';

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
  test('waiting socket accepts the second joiner and pipes bytes', () async {
    final relay = await FakeRelay.start();
    final url = 'ws://127.0.0.1:${relay.server.port}';
    final accepted = <WsPipe>[];
    final client = RelayRoomClient(
      relayUrl: url,
      roomId: 'aa' * 16,
      onAccepted: (pipe) => accepted.add(pipe as WsPipe),
    );
    client.start();
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (accepted.isEmpty && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(accepted, hasLength(1));

    // extension joins the room
    final ext = await WebSocket.connect('$url/r/${'aa' * 16}');
    ext.add(Uint8List.fromList([1, 2, 3]));

    // the app's waiting pipe receives framed bytes (length prefix added)
    final frame = await accepted.single.stream.first.timeout(
      const Duration(seconds: 3),
    );
    expect(frame.length, 7);
    expect(ByteData.sublistView(frame).getUint32(0), 3);
    expect(frame.sublist(4), [1, 2, 3]);
    await client.stop();
    await ext.close();
    await relay.close();
  });

  test('reconnects after the socket drops', () async {
    final relay = await FakeRelay.start();
    final url = 'ws://127.0.0.1:${relay.server.port}';
    final accepted = <WsPipe>[];
    final client = RelayRoomClient(
      relayUrl: url,
      roomId: 'bb' * 16,
      onAccepted: (pipe) => accepted.add(pipe as WsPipe),
      minBackoff: const Duration(milliseconds: 50),
    );
    client.start();
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (accepted.isEmpty && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(accepted, hasLength(1));
    // server side kills the room
    for (final socket in relay.rooms['bb' * 16] ?? <WebSocket>[]) {
      unawaited(socket.close());
    }
    relay.rooms.remove('bb' * 16);
    final deadline2 = DateTime.now().add(const Duration(seconds: 4));
    while (accepted.length < 2 && DateTime.now().isBefore(deadline2)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(accepted.length, greaterThanOrEqualTo(2));
    await client.stop();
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
