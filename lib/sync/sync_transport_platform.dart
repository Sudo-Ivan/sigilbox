import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/sync/sync_transport_stub.dart'
    if (dart.library.io) 'package:sigilbox/sync/sync_transport_io.dart'
    as platform;

SyncTransport newSyncTransport() => platform.createSyncTransport();
NetworkProbe newNetworkProbe() => platform.createNetworkProbe();
