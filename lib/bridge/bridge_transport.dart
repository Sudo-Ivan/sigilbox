import 'package:sigilbox/sync/sync_channel.dart';

class BridgeInbound {
  BridgeInbound(this.pipe, this.sourceAddress);
  final SyncPipe pipe;
  final String sourceAddress;
}

abstract class BridgeListener {
  int get port;
  Stream<BridgeInbound> get inbound;
  Future<void> close();
}
