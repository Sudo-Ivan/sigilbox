import 'dart:convert';
import 'dart:typed_data';

import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_proto.dart';
import 'package:sigilbox/steam/steam_types.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('confirmation keys match the Steam mobile tag', () {
    final secret = base64Decode('zvIayp3JPvtvX/QGHqSqKUccSRQ=');
    expect(
      steamConfirmKey(secret, 1464600000, 'conf'),
      'v8Wql4hYFATHFhmznQ4Nw1ywDv8=',
    );
    expect(
      steamConfirmKey(secret, 1464600000, 'allow'),
      'os6FyL4abOarZodmooeL+xg/VP0=',
    );
    expect(
      steamConfirmKey(secret, 1464600000, 'cancel'),
      '8iz9lXxDQuRYbX74dqAr/r9xt5I=',
    );
    expect(
      steamConfirmKey(secret, 1700000000, 'details'),
      'mlbzR8wpX6EL45ZsF5N0EKsYocQ=',
    );
    expect(steamConfirmKey(secret, 1, ''), 'Kooo0dGfRoS+LE15KqqJBPzxx0k=');
  });

  test('login protobuf keeps the client id and guard kind', () {
    final requestId = Uint8List.fromList([1, 2, 3, 4]);
    final body = protoBegin(
      deviceName: 'Sigilbox',
      account: 'ivan',
      encryptedPassword: 'abc',
      timestamp: 42,
    );
    expect(body, isNotEmpty);
    final response = _beginResponse(
      clientId: BigInt.from(99),
      requestId: requestId,
      steamId: BigInt.parse('76561198000000000'),
      kind: 2,
    );
    final parsed = parseBegin(response);
    expect(parsed.clientId, BigInt.from(99));
    expect(parsed.requestId, requestId);
    expect(parsed.steamId, BigInt.parse('76561198000000000'));
    expect(parsed.guard, SteamGuardKind.email);
    final again = parsePoll(
      _pollResponse(access: 'access-token', refresh: 'refresh-token'),
    );
    expect(again.access, 'access-token');
    expect(again.refresh, 'refresh-token');
  });

  test('seed export drops the steam session', () {
    final account = normalizeDraft(
      issuer: 'Steam',
      name: 'ivan',
      secret: 'zvIayp3JPvtvX/QGHqSqKUccSRQ=',
      kind: OtpKind.steam,
      algorithm: OtpAlgorithm.sha1,
      digits: 5,
      period: 30,
      counter: 0,
      group: '',
      sort: 0,
      note: '',
      steamId: '76561198000000000',
      identitySecret: 'AAAAAAAAAAAAAAAAAAAAAA==',
      deviceId: 'android:01234567-89ab-4cde-8fab-0123456789ab',
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      sessionId: 'abcdef1234567890',
    );
    final vault = jsonEncode(account.toJson());
    final seed = jsonEncode(account.toSeedJson());
    expect(vault.contains('access-token'), isTrue);
    expect(seed.contains('access-token'), isFalse);
    expect(seed.contains('identitySecret'), isFalse);
    expect(seed.contains('refresh-token'), isFalse);
    expect(account.canConfirm, isTrue);
  });
}

Uint8List _beginResponse({
  required BigInt clientId,
  required Uint8List requestId,
  required BigInt steamId,
  required int kind,
}) {
  final nested = _varintField(1, BigInt.from(kind));
  return Uint8List.fromList([
    ..._varintField(1, clientId),
    ..._bytesField(2, requestId),
    ..._bytesField(4, nested),
    ..._varintField(5, steamId),
  ]);
}

Uint8List _pollResponse({required String access, required String refresh}) {
  return Uint8List.fromList([
    ..._bytesField(3, utf8.encode(refresh)),
    ..._bytesField(4, utf8.encode(access)),
  ]);
}

List<int> _varintField(int field, BigInt value) {
  return [
    ..._varint((BigInt.from(field) << 3) | BigInt.zero),
    ..._varint(value),
  ];
}

List<int> _bytesField(int field, List<int> data) {
  return [
    ..._varint((BigInt.from(field) << 3) | BigInt.two),
    ..._varint(BigInt.from(data.length)),
    ...data,
  ];
}

List<int> _varint(BigInt value) {
  final out = <int>[];
  var rest = value;
  while (rest > BigInt.from(0x7f)) {
    out.add(((rest & BigInt.from(0x7f)) | BigInt.from(0x80)).toInt());
    rest >>= 7;
  }
  out.add(rest.toInt());
  return out;
}
