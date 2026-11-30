import 'dart:async';
import 'dart:io';

import 'package:sigilbox/bridge/bridge_transport.dart';
import 'package:sigilbox/bridge/ws_pipe_io.dart';

bool originAllowed(String? origin) {
  if (origin == null || origin.isEmpty) return false;
  return origin.startsWith('chrome-extension://') ||
      origin.startsWith('moz-extension://');
}

class IoBridgeServer implements BridgeListener {
  IoBridgeServer._(this._server);

  final HttpServer _server;
  final _inbound = StreamController<BridgeInbound>();
  StreamSubscription<HttpRequest>? _sub;
  int _sessions = 0;
  static const maxSessions = 4;

  @override
  int get port => _server.port;
  @override
  Stream<BridgeInbound> get inbound => _inbound.stream;

  static Future<IoBridgeServer> bind(String address, int port) async {
    final server = await HttpServer.bind(address, port, shared: false);
    server.serverHeader = null;
    final bridge = IoBridgeServer._(server);
    bridge._start();
    return bridge;
  }

  void _start() {
    _sub = _server.listen((request) {
      unawaited(_handle(request));
    }, onError: (_) {});
  }

  Future<void> _handle(HttpRequest request) async {
    final isUpgrade =
        request.headers.value('upgrade')?.toLowerCase() == 'websocket';
    if (!isUpgrade) {
      request.response.statusCode = HttpStatus.upgradeRequired;
      await request.response.close();
      return;
    }
    if (!originAllowed(request.headers.value('origin')) ||
        _sessions >= maxSessions) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }
    final WebSocket socket;
    try {
      socket = await WebSocketTransformer.upgrade(request);
    } catch (_) {
      return;
    }
    _sessions++;
    final pipe = WsPipe(socket);
    pipe.start();
    final inbound = BridgeInbound(
      pipe,
      request.connectionInfo?.remoteAddress.address ?? '',
    );
    if (!_inbound.isClosed) _inbound.add(inbound);
    unawaited(
      pipe.stream.drain<void>().catchError((_) {}).whenComplete(() {
        _sessions--;
      }),
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    try {
      await _server.close(force: true);
    } catch (_) {}
    if (!_inbound.isClosed) unawaited(_inbound.close());
  }
}

Future<BridgeListener> bindBridgeServer(String address, int port) =>
    IoBridgeServer.bind(address, port);
