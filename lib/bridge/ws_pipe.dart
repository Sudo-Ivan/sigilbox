import 'package:sigilbox/bridge/ws_pipe_stub.dart'
    if (dart.library.io) 'package:sigilbox/bridge/ws_pipe_io.dart'
    as impl;

import 'package:sigilbox/sync/sync_channel.dart';

Future<SyncPipe> connectBridgeWebSocket(
  String url, {
  Duration timeout = const Duration(seconds: 8),
}) => impl.connectWebSocket(url, timeout: timeout);
