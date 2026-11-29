import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/sync/sync_transport_io.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loopback tcp pipe carries a full handshake', () async {
    ServerSocket? server;
    try {
      server = await ServerSocket.bind('127.0.0.1', 0);
    } catch (_) {
      return;
    }
    final transport = IoSyncTransport();
    final listener = await transport.listen('127.0.0.1');
    final idA = await Ed25519().newKeyPair();
    final idB = await Ed25519().newKeyPair();
    final pubB = Uint8List.fromList((await idB.extractPublicKey()).bytes);
    final pubA = Uint8List.fromList((await idA.extractPublicKey()).bytes);
    final completer = Completer<SyncChannel>();
    final sub = listener.inbound.listen((conn) async {
      expect(isPrivateSyncSource(conn.sourceAddress), isTrue);
      try {
        final channel = await syncHandshake(
          pipe: conn.pipe,
          initiator: false,
          identity: idB,
          pinnedPeerPub: pubA,
        );
        if (!completer.isCompleted) completer.complete(channel);
      } catch (_) {}
    });
    final pipe = await transport.connect('127.0.0.1', listener.port);
    final clientChannel = await syncHandshake(
      pipe: pipe,
      initiator: true,
      identity: idA,
      pinnedPeerPub: pubB,
    );
    final serverChannel = await completer.future.timeout(
      const Duration(seconds: 10),
    );
    await clientChannel.send(Uint8List.fromList(utf8.encode('ping')));
    final iterator = StreamIterator<Uint8List>(serverChannel.messages);
    expect(
      await iterator.moveNext().timeout(const Duration(seconds: 5)),
      isTrue,
    );
    expect(utf8.decode(iterator.current), 'ping');
    await clientChannel.close();
    await serverChannel.close();
    await sub.cancel();
    await listener.close();
    await transport.close();
    await server.close();
  });

  test('udp beacon round trip on loopback', () async {
    RawDatagramSocket? probe;
    try {
      probe = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        syncBeaconPort,
        reuseAddress: true,
      );
      probe.close();
    } catch (_) {
      return;
    }
    final transport = IoSyncTransport();
    transport.bindBroadcast('127.0.0.1', 8);
    final tag = Uint8List.fromList(List.filled(8, 3));
    final seen = Completer<Beacon>();
    final sub = transport.beacons.listen((beacon) {
      if (!seen.isCompleted) seen.complete(beacon);
    });
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await transport.sendBeacon(41234, tag);
    final beacon = await seen.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw StateError('no beacon received'),
    );
    expect(beacon.tcpPort, 41234);
    expect(beacon.tag, tag);
    await sub.cancel();
    await transport.close();
  });
}
