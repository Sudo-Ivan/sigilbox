import 'dart:async';
import 'dart:typed_data';

import 'package:sigilbox/sync/sync_channel.dart';

class InboundConnection {
  InboundConnection(this.pipe, this.sourceAddress);
  final SyncPipe pipe;
  final String sourceAddress;
}

abstract class SyncListener {
  int get port;
  Stream<InboundConnection> get inbound;
  Future<void> close();
}

class Beacon {
  Beacon(this.sourceAddress, this.tcpPort, this.tag);
  final String sourceAddress;
  final int tcpPort;
  final Uint8List tag;
}

abstract class SyncTransport {
  void bindBroadcast(String address, int prefix) {}
  Future<SyncListener> listen(String address);
  Future<SyncPipe> connect(String host, int port);
  Stream<Beacon> get beacons;
  Future<void> sendBeacon(int tcpPort, Uint8List tag);
  Future<void> close();
}

enum NetworkTransportKind { wifi, ethernet, cellular, vpn, none, unknown }

class NetworkState {
  const NetworkState({
    this.transport = NetworkTransportKind.unknown,
    this.gateway = '',
    this.prefix = 0,
    this.address = '',
  });

  static const none = NetworkState(transport: NetworkTransportKind.none);

  final NetworkTransportKind transport;
  final String gateway;
  final int prefix;
  final String address;

  @override
  bool operator ==(Object other) =>
      other is NetworkState &&
      other.transport == transport &&
      other.gateway == gateway &&
      other.prefix == prefix &&
      other.address == address;

  @override
  int get hashCode => Object.hash(transport, gateway, prefix, address);
}

abstract class NetworkProbe {
  Future<NetworkState> current();
  Stream<NetworkState> get changes;
  void dispose() {}
}

/// Implemented by probes that poll, so they can slow down while the app is
/// hidden and save battery.
abstract interface class BackgroundAwareProbe implements NetworkProbe {
  void setBackground(bool background);
}

const foregroundProbeInterval = Duration(seconds: 5);
const backgroundProbeInterval = Duration(seconds: 30);

abstract class SyncTimer {
  void cancel();
}

abstract class SyncClock {
  int nowMs();
  SyncTimer timer(Duration duration, void Function() run);
}

class SystemSyncClock implements SyncClock {
  @override
  int nowMs() => DateTime.now().millisecondsSinceEpoch;

  @override
  SyncTimer timer(Duration duration, void Function() run) =>
      _SystemTimer(duration, run);
}

class _SystemTimer implements SyncTimer {
  _SystemTimer(Duration duration, void Function() run)
    : _timer = Timer(duration, run);
  final Timer _timer;
  @override
  void cancel() => _timer.cancel();
}

bool isPrivateSyncSource(String address) {
  if (address.contains(':')) {
    final lower = address.toLowerCase();
    if (lower == '::1') return true;
    final first = lower.split(':').first;
    final value = int.tryParse(first, radix: 16) ?? 0xffff;
    if ((value & 0xfe00) == 0xfc00) return true;
    if ((value & 0xffc0) == 0xfe80) return true;
    return false;
  }
  final parts = address.split('.');
  if (parts.length != 4) return false;
  final octets = parts.map(int.tryParse).toList();
  if (octets.any((o) => o == null || o < 0 || o > 255)) return false;
  final a = octets[0]!;
  final b = octets[1]!;
  if (a == 10) return true;
  if (a == 127) return true;
  if (a == 172 && b >= 16 && b <= 31) return true;
  if (a == 192 && b == 168) return true;
  if (a == 169 && b == 254) return true;
  return false;
}

String broadcastAddressFor(String address, int prefix) {
  final parts = address.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.any((p) => p == null)) {
    return '255.255.255.255';
  }
  if (prefix <= 0 || prefix > 30) return '255.255.255.255';
  var ip = 0;
  for (final part in parts) {
    ip = (ip << 8) | part!;
  }
  final hostBits = 32 - prefix;
  final mask = hostBits >= 32 ? 0 : (0xffffffff << hostBits) & 0xffffffff;
  final broadcast = (ip & mask) | (~mask & 0xffffffff);
  return [
    (broadcast >> 24) & 0xff,
    (broadcast >> 16) & 0xff,
    (broadcast >> 8) & 0xff,
    broadcast & 0xff,
  ].join('.');
}
