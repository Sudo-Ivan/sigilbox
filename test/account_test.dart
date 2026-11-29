import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/account.dart';

void main() {
  Map<String, Object?> base() => {
    'id': 'abc',
    'issuer': 'GitHub',
    'name': 'ivan',
    'secret': 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
    'encoding': 'base32',
    'kind': 'totp',
    'algorithm': 'sha1',
    'digits': 6,
    'period': 30,
    'counter': 0,
  };

  test('digits and period are clamped', () {
    final wild = Account.fromJson({...base(), 'digits': 99, 'period': 0});
    expect(wild.digits, 8);
    expect(wild.period, 30);
    final low = Account.fromJson({...base(), 'digits': 2, 'period': 99999999});
    expect(low.digits, 6);
    expect(low.period, 30);
    final negative = Account.fromJson({...base(), 'counter': -5});
    expect(negative.counter, 0);
  });

  test('non-finite numbers fall back instead of throwing', () {
    final account = Account.fromJson({
      ...base(),
      'digits': double.infinity,
      'period': double.nan,
    });
    expect(account.digits, 6);
    expect(account.period, 30);
  });

  test('steam accounts keep steam shape regardless of stored values', () {
    final account = Account.fromJson({
      ...base(),
      'kind': 'steam',
      'digits': 8,
      'period': 7,
    });
    expect(account.digits, 5);
    expect(account.period, 30);
  });

  test('long text fields are capped', () {
    final account = Account.fromJson({
      ...base(),
      'issuer': 'x' * 500,
      'name': 'y' * 500,
      'group': 'z' * 500,
      'note': 'n' * 5000,
    });
    expect(account.issuer.length, 200);
    expect(account.name.length, 200);
    expect(account.group.length, 200);
    expect(account.note.length, 2000);
  });

  test('invalid session fields are dropped instead of kept', () {
    final account = Account.fromJson({
      ...base(),
      'kind': 'steam',
      'steamId': 'not a number',
      'deviceId': 'bad device!',
      'serial': 'abc',
      'sessionId': 'with newline\n',
      'accessToken': 'has\nnewline',
      'identitySecret': '!!!',
    });
    expect(account.steamId, isNull);
    expect(account.deviceId, isNull);
    expect(account.serial, isNull);
    expect(account.sessionId, isNull);
    expect(account.accessToken, isNull);
    expect(account.identitySecret, isNull);
  });

  test('valid session fields survive parsing', () {
    final account = Account.fromJson({
      ...base(),
      'kind': 'steam',
      'steamId': '76561198000000000',
      'deviceId': 'android:01234567-89ab-4cde-8fab-0123456789ab',
      'serial': '12345',
      'sessionId': 'abcdefgh12345678',
      'accessToken': 'token-value',
      'identitySecret': 'AAAAAAAAAAAAAAAAAAAAAA==',
    });
    expect(account.steamId, '76561198000000000');
    expect(account.serial, '12345');
    expect(account.sessionId, 'abcdefgh12345678');
    expect(account.accessToken, 'token-value');
    expect(account.identitySecret, isNotNull);
  });

  test('an undecodable secret does not crash fromJson', () {
    final account = Account.fromJson({...base(), 'secret': '!!!not-base32!!!'});
    expect(account.secret, '!!!not-base32!!!');
  });

  test('normalizeDraft clamps importer supplied values', () {
    final account = normalizeDraft(
      issuer: 'GitHub',
      name: 'ivan',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      kind: OtpKind.totp,
      algorithm: OtpAlgorithm.sha1,
      digits: 99,
      period: 0,
      counter: -3,
      group: '',
      sort: 0,
      note: '',
    );
    expect(account.digits, 8);
    expect(account.period, 30);
    expect(account.counter, 0);
  });
}
