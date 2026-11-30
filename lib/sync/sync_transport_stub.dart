import 'dart:typed_data';

import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_transport.dart';

SyncTransport createSyncTransport() => _StubTransport();

NetworkProbe createNetworkProbe() => _StubProbe();

class _StubTransport implements SyncTransport {
  @override
  void bindBroadcast(String address, int prefix) {}
  @override
  Stream<Beacon> get beacons => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<SyncPipe> connect(String host, int port) =>
      throw UnsupportedError('sync transport unavailable');
  @override
  Future<SyncListener> listen(String address) =>
      throw UnsupportedError('sync transport unavailable');
  @override
  Future<void> sendBeacon(int tcpPort, Uint8List tag) async {}
}

class _StubProbe implements NetworkProbe {
  @override
  Stream<NetworkState> get changes => const Stream.empty();
  @override
  Future<NetworkState> current() async => NetworkState.none;

  @override
  void dispose() {}
}
