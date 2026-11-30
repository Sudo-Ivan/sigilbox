import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:sigilbox/sync/sync_channel.dart';

// One WebSocket binary message carries exactly one frame body. The sync
// channel speaks in 4-byte length-prefixed frames, so the pipe strips the
// length when sending and prepends it when receiving, keeping the channel
// code byte-identical across raw sockets and WebSockets.
class WsPipe implements SyncPipe {
  WsPipe(this._socket) {
    _outgoing = _incoming.stream.asBroadcastStream();
  }

  final WebSocket _socket;
  final _incoming = StreamController<Uint8List>();
  late final Stream<Uint8List> _outgoing;
  StreamSubscription<dynamic>? _sub;
  bool _closed = false;

  void start() {
    _sub = _socket.listen(
      (event) {
        if (event is! List<int>) {
          unawaited(close());
          return;
        }
        if (event.length > 64 * 1024 + 4) {
          unawaited(close());
          return;
        }
        final wrapped = Uint8List(event.length + 4);
        ByteData.sublistView(wrapped).setUint32(0, event.length);
        wrapped.setAll(4, event);
        if (!_incoming.isClosed) _incoming.add(wrapped);
      },
      onError: (_) => close(),
      onDone: () => close(),
      cancelOnError: true,
    );
  }

  @override
  Stream<Uint8List> get stream => _outgoing;

  @override
  void add(Uint8List data) {
    if (_closed) return;
    var offset = 0;
    while (offset + 4 <= data.length) {
      final length = ByteData.sublistView(data, offset).getUint32(0);
      if (length > 64 * 1024 || offset + 4 + length > data.length) {
        unawaited(close());
        return;
      }
      try {
        _socket.add(
          Uint8List.sublistView(data, offset + 4, offset + 4 + length),
        );
      } catch (_) {
        unawaited(close());
        return;
      }
      offset += 4 + length;
    }
    if (offset != data.length) unawaited(close());
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _sub?.cancel();
    try {
      await _socket.close();
    } catch (_) {}
    if (!_incoming.isClosed) unawaited(_incoming.close());
  }
}

Future<SyncPipe> connectWebSocket(
  String url, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  final socket = await WebSocket.connect(url).timeout(timeout);
  final pipe = WsPipe(socket);
  pipe.start();
  return pipe;
}
