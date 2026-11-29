import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/base32.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/clipboard_guard.dart';

void main() {
  final secret = utf8.encode('12345678901234567890');

  test('totp matches rfc 6238 sha1 vectors', () {
    expect(
      generateTotp(secret: secret, unixSeconds: 59, digits: 8),
      '94287082',
    );
    expect(
      generateTotp(secret: secret, unixSeconds: 1111111109, digits: 8),
      '07081804',
    );
    expect(
      generateTotp(secret: secret, unixSeconds: 1111111111, digits: 8),
      '14050471',
    );
    expect(
      generateTotp(secret: secret, unixSeconds: 1234567890, digits: 8),
      '89005924',
    );
    expect(
      generateTotp(secret: secret, unixSeconds: 2000000000, digits: 8),
      '69279037',
    );
    expect(
      generateTotp(secret: secret, unixSeconds: 20000000000, digits: 8),
      '65353130',
    );
  });

  test('hotp matches rfc 4226 vectors', () {
    const expected = [
      '755224',
      '287082',
      '359152',
      '969429',
      '338314',
      '254676',
      '287922',
      '162583',
      '399871',
      '520489',
    ];
    for (var counter = 0; counter < expected.length; counter++) {
      expect(generateHotp(secret: secret, counter: counter), expected[counter]);
    }
  });

  test('steam guard matches steam-guard-cli vectors', () {
    final first = decodeBase64Loose('zvIayp3JPvtvX/QGHqSqKUccSRQ=');
    expect(generateSteam(secret: first, unixSeconds: 0), '88QMM');
    expect(generateSteam(secret: first, unixSeconds: 30), '4X6HJ');
    expect(generateSteam(secret: first, unixSeconds: 1111111111), 'JR5DP');
    expect(generateSteam(secret: first, unixSeconds: 1464600000), 'W64GG');
    expect(generateSteam(secret: first, unixSeconds: 1660000000), '2457P');
    expect(generateSteam(secret: first, unixSeconds: 1700000000), '42QHY');
    final second = decodeBase64Loose('cnOgv/KdpLoP6Nbh0GMkXkPXALQ=');
    expect(generateSteam(secret: second, unixSeconds: 0), 'W3J46');
    expect(generateSteam(secret: second, unixSeconds: 1464600000), 'X9WNQ');
    expect(generateSteam(secret: second, unixSeconds: 1700000000), 'X45RP');
  });

  test('base32 round trip matches the rfc secret', () {
    expect(encodeBase32(secret), 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ');
    expect(decodeBase32('gezd gnbv gy3t qojq gezd gnbv gy3t qojq'), secret);
    expect(decodeBase32('GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ'), secret);
  });

  test('remaining seconds lands on the period boundary', () {
    expect(remainingSeconds(0, 30), 30);
    expect(remainingSeconds(1, 30), 29);
    expect(remainingSeconds(29, 30), 1);
    expect(remainingSeconds(30, 30), 30);
  });

  test('clipboard clear only replaces the copied code', () {
    expect(clipboardStillHolds('123456', '123456'), isTrue);
    expect(clipboardStillHolds('other', '123456'), isFalse);
  });

  test('account json does not grow session fields', () {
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
    );
    final encoded = jsonEncode(account.toJson());
    expect(encoded.contains('SteamLoginSecure'), isFalse);
    expect(encoded.contains('identity_secret'), isFalse);
    expect(account.kind, OtpKind.steam);
  });
}
