import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_transport.dart';

const syncBeaconPort = 47891;
final _beaconMagic = utf8.encode('SIGB');

class _SocketPipe implements SyncPipe {
  _SocketPipe(this._socket);
  final Socket _socket;

  @override
  Stream<Uint8List> get stream => _socket;

  @override
  void add(Uint8List data) {
    try {
      _socket.add(data);
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    try {
      _socket.destroy();
    } catch (_) {}
  }
}

class IoSyncListener implements SyncListener {
  IoSyncListener(this._server);
  final ServerSocket _server;
  final _inbound = StreamController<InboundConnection>();
  StreamSubscription<Socket>? _sub;

  void start() {
    _sub = _server.listen(
      (socket) => _inbound.add(
        InboundConnection(_SocketPipe(socket), socket.remoteAddress.address),
      ),
      onError: (_) {},
    );
  }

  @override
  int get port => _server.port;

  @override
  Stream<InboundConnection> get inbound => _inbound.stream;

  @override
  Future<void> close() async {
    await _sub?.cancel();
    try {
      await _server.close();
    } catch (_) {}
    unawaited(_inbound.close());
  }
}

class IoSyncTransport implements SyncTransport {
  final _beacons = StreamController<Beacon>.broadcast();
  RawDatagramSocket? _rx;
  RawDatagramSocket? _tx;
  String _broadcastAddress = '255.255.255.255';
  bool _closed = false;

  @override
  void bindBroadcast(String address, int prefix) {
    _broadcastAddress = broadcastAddressFor(address, prefix);
  }

  Future<void> _ensureSockets() async {
    if (_rx != null) return;
    try {
      _rx = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        syncBeaconPort,
        reuseAddress: true,
        reusePort: true,
      );
      _rx!.broadcastEnabled = true;
      _rx!.listen((event) {
        if (event != RawSocketEvent.read) return;
        final datagram = _rx!.receive();
        if (datagram == null) return;
        final data = datagram.data;
        if (data.length != 15) return;
        for (var i = 0; i < 4; i++) {
          if (data[i] != _beaconMagic[i]) return;
        }
        if (data[4] != 1) return;
        final port = (data[5] << 8) | data[6];
        final tag = Uint8List.fromList(data.sublist(7, 15));
        if (!_beacons.isClosed) {
          _beacons.add(Beacon(datagram.address.address, port, tag));
        }
      }, onError: (_) {});
    } catch (_) {
      _rx = null;
    }
    try {
      _tx = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      _tx!.broadcastEnabled = true;
    } catch (_) {
      _tx = null;
    }
  }

  @override
  Future<SyncListener> listen(String address) async {
    final server = await ServerSocket.bind(address, 0);
    final listener = IoSyncListener(server);
    listener.start();
    return listener;
  }

  @override
  Future<SyncPipe> connect(String host, int port) async {
    final socket = await Socket.connect(
      host,
      port,
      timeout: const Duration(seconds: 8),
    );
    return _SocketPipe(socket);
  }

  @override
  Stream<Beacon> get beacons => _beacons.stream;

  @override
  Future<void> sendBeacon(int tcpPort, Uint8List tag) async {
    await _ensureSockets();
    final tx = _tx;
    if (tx == null) return;
    final packet = Uint8List(15);
    packet.setRange(0, 4, _beaconMagic);
    packet[4] = 1;
    packet[5] = (tcpPort >> 8) & 0xff;
    packet[6] = tcpPort & 0xff;
    packet.setRange(7, 15, tag);
    try {
      tx.send(packet, InternetAddress(_broadcastAddress), syncBeaconPort);
    } catch (_) {}
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _rx?.close();
    _tx?.close();
    _rx = null;
    _tx = null;
    unawaited(_beacons.close());
  }
}

NetworkTransportKind _transportFromString(String value) {
  switch (value) {
    case 'wifi':
      return NetworkTransportKind.wifi;
    case 'ethernet':
      return NetworkTransportKind.ethernet;
    case 'cellular':
      return NetworkTransportKind.cellular;
    case 'vpn':
      return NetworkTransportKind.vpn;
    case 'none':
      return NetworkTransportKind.none;
    default:
      return NetworkTransportKind.unknown;
  }
}

Future<List<({String address, int prefix})>> _ipv4Interfaces() async {
  final out = <({String address, int prefix})>[];
  try {
    for (final interface in await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    )) {
      for (final address in interface.addresses) {
        if (address.address.startsWith('127.')) continue;
        out.add((address: address.address, prefix: 24));
      }
    }
  } catch (_) {}
  return out;
}

String? _linuxDefaultGateway() {
  try {
    for (final line in File('/proc/net/route').readAsLinesSync().skip(1)) {
      final fields = line.trim().split(RegExp(r'\s+'));
      if (fields.length < 3) continue;
      if (fields[1] != '00000000') continue;
      final hex = fields[2];
      if (hex.length != 8) continue;
      final value = int.tryParse(hex, radix: 16);
      if (value == null) continue;
      return [
        value & 0xff,
        (value >> 8) & 0xff,
        (value >> 16) & 0xff,
        (value >> 24) & 0xff,
      ].join('.');
    }
  } catch (_) {}
  return null;
}

/// Linux / generic dart:io probe. Android probing lives in
/// [PlatformNetworkProbe] over the guard channel.
class IoNetworkProbe implements BackgroundAwareProbe {
  final _changes = StreamController<NetworkState>.broadcast();
  NetworkState? _last;
  Timer? _poll;
  Duration _interval = foregroundProbeInterval;

  IoNetworkProbe() {
    _schedule();
    unawaited(_tick());
  }

  void _schedule() {
    _poll?.cancel();
    _poll = Timer.periodic(_interval, (_) => _tick());
  }

  @visibleForTesting
  Duration get pollInterval => _interval;

  @override
  void setBackground(bool background) {
    final next = background ? backgroundProbeInterval : foregroundProbeInterval;
    if (next == _interval) return;
    _interval = next;
    _schedule();
    if (!background) unawaited(_tick());
  }

  Future<void> _tick() async {
    final state = await current();
    if (state != _last) {
      _last = state;
      if (!_changes.isClosed) _changes.add(state);
    }
  }

  @override
  Future<NetworkState> current() async {
    final interfaces = await _ipv4Interfaces();
    if (interfaces.isEmpty) return NetworkState.none;
    final first = interfaces.first;
    final gateway = Platform.isLinux ? _linuxDefaultGateway() ?? '' : '';
    if (Platform.isLinux && gateway.isEmpty) return NetworkState.none;
    return NetworkState(
      transport: NetworkTransportKind.wifi,
      gateway: gateway,
      prefix: first.prefix,
      address: first.address,
    );
  }

  @override
  Stream<NetworkState> get changes => _changes.stream;

  @override
  void dispose() {
    _poll?.cancel();
    unawaited(_changes.close());
  }
}

NetworkState networkStateFromChannel(Map<dynamic, dynamic> map) {
  return NetworkState(
    transport: _transportFromString(map['transport']?.toString() ?? ''),
    gateway: map['gateway']?.toString() ?? '',
    prefix: map['prefix'] is int ? map['prefix'] as int : 0,
    address: map['address']?.toString() ?? '',
  );
}

SyncTransport createSyncTransport() => IoSyncTransport();

NetworkProbe createNetworkProbe() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return ChannelNetworkProbe();
  }
  return IoNetworkProbe();
}

/// Android probe backed by the guard channel's networkInfo method.
/// Polls because the platform channel is request/response only.
class ChannelNetworkProbe implements BackgroundAwareProbe {
  static const _channel = MethodChannel('dev.quad4.sigilbox/guard');
  final _changes = StreamController<NetworkState>.broadcast();
  NetworkState? _last;
  Timer? _poll;
  Duration _interval = foregroundProbeInterval;

  ChannelNetworkProbe() {
    _schedule();
    unawaited(_tick());
  }

  void _schedule() {
    _poll?.cancel();
    _poll = Timer.periodic(_interval, (_) => _tick());
  }

  @visibleForTesting
  Duration get pollInterval => _interval;

  @override
  void setBackground(bool background) {
    final next = background ? backgroundProbeInterval : foregroundProbeInterval;
    if (next == _interval) return;
    _interval = next;
    _schedule();
    if (!background) unawaited(_tick());
  }

  Future<void> _tick() async {
    final state = await current();
    if (state != _last) {
      _last = state;
      if (!_changes.isClosed) _changes.add(state);
    }
  }

  @override
  Future<NetworkState> current() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'networkInfo',
      );
      if (result == null) return NetworkState.none;
      return networkStateFromChannel(result);
    } catch (_) {
      return const NetworkState();
    }
  }

  @override
  Stream<NetworkState> get changes => _changes.stream;

  @override
  void dispose() {
    _poll?.cancel();
    unawaited(_changes.close());
  }
}
