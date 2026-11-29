import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/models/account.dart';

void main() {
  test('otpauth totp and hotp links', () async {
    const raw = '''
otpauth://totp/GitHub:ivan?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=GitHub&algorithm=SHA1&digits=6&period=30
otpauth://hotp/Example:name?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&counter=7&digits=6
''';
    final batch = await parseImport(Uint8List.fromList(utf8.encode(raw)));
    expect(batch.accounts, hasLength(2));
    expect(batch.accounts.first.kind, OtpKind.totp);
    expect(batch.accounts.first.issuer, 'GitHub');
    expect(batch.accounts.first.name, 'ivan');
    expect(batch.accounts.last.kind, OtpKind.hotp);
    expect(batch.accounts.last.counter, 7);
  });

  test('steam otpauth uses the steam encoder', () async {
    const raw =
        'otpauth://totp/Steam:ivan?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Steam&encoder=steam';
    final batch = await parseImport(Uint8List.fromList(utf8.encode(raw)));
    expect(batch.accounts.single.kind, OtpKind.steam);
    expect(batch.accounts.single.encoding, SecretEncoding.base64);
    final again = await parseImport(
      Uint8List.fromList(utf8.encode(otpauthUri(batch.accounts.single))),
    );
    expect(again.accounts.single.kind, OtpKind.steam);
    expect(
      again.accounts.single.secretBytes,
      batch.accounts.single.secretBytes,
    );
  });

  test('maFile keeps the identity secret and drops the session cookie', () async {
    final raw = jsonEncode({
      'account_name': 'ivan',
      'shared_secret': 'zvIayp3JPvtvX/QGHqSqKUccSRQ=',
      'identity_secret': 'AAAAAAAAAAAAAAAAAAAAAA==',
      'revocation_code': 'R12345',
      'device_id': 'android:01234567-89ab-4cde-8fab-0123456789ab',
      'steamid': '76561198000000000',
      'Session': {
        'SteamID': '76561198000000000',
        'SessionID': 'session',
        'SteamLoginSecure': 'should-not-stick',
      },
    });
    final batch = await parseImport(Uint8List.fromList(utf8.encode(raw)));
    final account = batch.accounts.single;
    final encoded = jsonEncode(account.toJson());
    expect(account.kind, OtpKind.steam);
    expect(account.name, 'ivan');
    expect(account.revocationCode, 'R12345');
    expect(account.identitySecret, 'AAAAAAAAAAAAAAAAAAAAAA==');
    expect(account.deviceId, 'android:01234567-89ab-4cde-8fab-0123456789ab');
    expect(encoded.contains('should-not-stick'), isFalse);
    expect(encoded.contains('identity_secret'), isFalse);
    expect(encoded.contains('session'), isFalse);
    expect(account.toSeedJson().containsKey('identitySecret'), isFalse);
    expect(account.toSeedJson().containsKey('deviceId'), isFalse);
  });

  test('google authenticator migration payload', () async {
    final secret = utf8.encode('12345678901234567890');
    final entry = BytesBuilder()
      ..add(_bytesField(1, secret))
      ..add(_stringField(2, 'GitHub:ivan'))
      ..add(_stringField(3, 'GitHub'))
      ..add(_varintField(4, 1))
      ..add(_varintField(5, 1))
      ..add(_varintField(6, 2));
    final payload = BytesBuilder()..add(_bytesField(1, entry.toBytes()));
    final data = base64Encode(payload.toBytes());
    final batch = await parseImport(
      Uint8List.fromList(utf8.encode('otpauth-migration://offline?data=$data')),
    );
    expect(batch.accounts.single.issuer, 'GitHub');
    expect(batch.accounts.single.name, 'ivan');
    expect(batch.accounts.single.kind, OtpKind.totp);
    expect(batch.accounts.single.secretBytes, secret);
  });

  test('aegis unencrypted json', () async {
    final raw = jsonEncode({
      'version': 1,
      'db': {
        'entries': [
          {
            'type': 'totp',
            'name': 'ivan',
            'issuer': 'GitHub',
            'note': '',
            'info': {
              'secret': 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
              'algo': 'SHA1',
              'digits': 6,
              'period': 30,
            },
          },
        ],
      },
    });
    final batch = await parseImport(Uint8List.fromList(utf8.encode(raw)));
    expect(batch.accounts.single.issuer, 'GitHub');
  });
}

List<int> _varint(int value) {
  final out = <int>[];
  var rest = value;
  while (rest > 0x7f) {
    out.add((rest & 0x7f) | 0x80);
    rest >>= 7;
  }
  out.add(rest);
  return out;
}

List<int> _bytesField(int field, List<int> data) {
  return [..._varint((field << 3) | 2), ..._varint(data.length), ...data];
}

List<int> _stringField(int field, String value) =>
    _bytesField(field, utf8.encode(value));

List<int> _varintField(int field, int value) => [
  ..._varint((field << 3) | 0),
  ..._varint(value),
];
