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

  test('steam guard matches the known vectors', () {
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

  test('totp matches rfc 6238 sha256 vectors', () {
    final key = utf8.encode('12345678901234567890123456789012');
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 59,
        digits: 8,
        algorithm: OtpAlgorithm.sha256,
      ),
      '46119246',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 1111111109,
        digits: 8,
        algorithm: OtpAlgorithm.sha256,
      ),
      '68084774',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 1111111111,
        digits: 8,
        algorithm: OtpAlgorithm.sha256,
      ),
      '67062674',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 1234567890,
        digits: 8,
        algorithm: OtpAlgorithm.sha256,
      ),
      '91819424',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 2000000000,
        digits: 8,
        algorithm: OtpAlgorithm.sha256,
      ),
      '90698825',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 20000000000,
        digits: 8,
        algorithm: OtpAlgorithm.sha256,
      ),
      '77737706',
    );
  });

  test('totp matches rfc 6238 sha512 vectors', () {
    final key = utf8.encode(
      '1234567890123456789012345678901234567890123456789012345678901234',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 59,
        digits: 8,
        algorithm: OtpAlgorithm.sha512,
      ),
      '90693936',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 1111111109,
        digits: 8,
        algorithm: OtpAlgorithm.sha512,
      ),
      '25091201',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 1111111111,
        digits: 8,
        algorithm: OtpAlgorithm.sha512,
      ),
      '99943326',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 1234567890,
        digits: 8,
        algorithm: OtpAlgorithm.sha512,
      ),
      '93441116',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 2000000000,
        digits: 8,
        algorithm: OtpAlgorithm.sha512,
      ),
      '38618901',
    );
    expect(
      generateTotp(
        secret: key,
        unixSeconds: 20000000000,
        digits: 8,
        algorithm: OtpAlgorithm.sha512,
      ),
      '47863826',
    );
  });

  test('hotp counters above thirty two bits split correctly', () {
    // reference values computed with python hmac, independent of this code
    expect(generateHotp(secret: secret, counter: 4294967296), '999456');
    expect(generateHotp(secret: secret, counter: 4294967301), '250721');
    expect(generateHotp(secret: secret, counter: 1099511640121), '856491');
  });

  test('hotp counter near the exact double bound stays correct', () {
    // 2^53 - 1 is the largest exactly representable integer in dart2js.
    // Counters we accept must still produce the reference code.
    expect(generateHotp(secret: secret, counter: 9007199254740991), '891307');
  });

  test('totp with a time step counter above thirty two bits', () {
    // unixSeconds 128849021880 gives counter 4294967396, above 2^32.
    expect(generateTotp(secret: secret, unixSeconds: 128849021880), '639184');
  });

  test('input validation rejects bad secrets counters and digits', () {
    expect(
      () => generateHotp(secret: const [], counter: 0),
      throwsArgumentError,
    );
    expect(
      () => generateHotp(secret: secret, counter: -1),
      throwsArgumentError,
    );
    expect(
      () => generateHotp(secret: secret, counter: 0, digits: 5),
      throwsArgumentError,
    );
    expect(
      () => generateHotp(secret: secret, counter: 0, digits: 9),
      throwsArgumentError,
    );
    expect(
      () => generateTotp(secret: secret, unixSeconds: 10, period: 0),
      throwsArgumentError,
    );
    expect(
      () => generateTotp(secret: secret, unixSeconds: -1),
      throwsArgumentError,
    );
  });

  test('hotp seven and eight digit lengths work', () {
    expect(generateHotp(secret: secret, counter: 0, digits: 7), '4755224');
    expect(generateHotp(secret: secret, counter: 0, digits: 8), '84755224');
  });

  test('format code groups six seven and eight digit codes', () {
    expect(formatCode('123456'), '123 456');
    expect(formatCode('1234567'), '123 4567');
    expect(formatCode('12345678'), '1234 5678');
    expect(formatCode('ABCDE'), 'ABCDE');
  });

  test('base32 rejects bad input and handles padding', () {
    expect(() => decodeBase32(''), throwsFormatException);
    expect(() => decodeBase32('GEZ!'), throwsFormatException);
    expect(decodeBase32('GEZDGNBVGY3TQOJQ===='), utf8.encode('1234567890'));
    expect(decodeBase32('gezdgnbvgy3tqojq'), utf8.encode('1234567890'));
  });

  test('base64 loose decoding tolerates missing padding', () {
    expect(decodeBase64Loose('aGVsbG8'), utf8.encode('hello'));
    expect(decodeBase64Loose('aGVsbG8='), utf8.encode('hello'));
    expect(() => decodeBase64Loose(''), throwsFormatException);
    expect(() => decodeBase64Loose('!!@@##'), throwsFormatException);
  });
}
