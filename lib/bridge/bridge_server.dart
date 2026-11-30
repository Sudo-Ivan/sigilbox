import 'package:sigilbox/bridge/bridge_server_stub.dart'
    if (dart.library.io) 'package:sigilbox/bridge/bridge_server_io.dart'
    as impl;
import 'package:sigilbox/bridge/bridge_transport.dart';

Future<BridgeListener> bindBridgeServer(String address, int port) =>
    impl.bindBridgeServer(address, port);
