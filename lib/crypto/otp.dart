import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:sigilbox/models/account.dart';

const steamAlphabet = '23456789BCDFGHJKMNPQRTVWXY';

String generateHotp({
  required List<int> secret,
  required int counter,
  int digits = 6,
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
}) {
  if (secret.isEmpty || secret.length > 128) {
    throw ArgumentError.value(secret.length, 'secret');
  }
  if (counter < 0) throw ArgumentError.value(counter, 'counter');
  if (digits < 6 || digits > 8) throw ArgumentError.value(digits, 'digits');
  final message = Uint8List(8);
  final data = ByteData.sublistView(message);
  data.setUint32(0, counter ~/ 0x100000000);
  data.setUint32(4, counter & 0xffffffff);
  final mac = Hmac(_hash(algorithm), secret).convert(message).bytes;
  final offset = mac.last & 0x0f;
  if (offset + 4 > mac.length) throw StateError('bad hmac offset');
  final binary =
      ((mac[offset] & 0x7f) << 24) |
      (mac[offset + 1] << 16) |
      (mac[offset + 2] << 8) |
      mac[offset + 3];
  final modulus = switch (digits) {
    6 => 1000000,
    7 => 10000000,
    _ => 100000000,
  };
  return (binary % modulus).toString().padLeft(digits, '0');
}

String generateTotp({
  required List<int> secret,
  required int unixSeconds,
  int period = 30,
  int digits = 6,
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
}) {
  if (period <= 0) throw ArgumentError.value(period, 'period');
  if (unixSeconds < 0) throw ArgumentError.value(unixSeconds, 'unixSeconds');
  return generateHotp(
    secret: secret,
    counter: unixSeconds ~/ period,
    digits: digits,
    algorithm: algorithm,
  );
}

String generateSteam({
  required List<int> secret,
  required int unixSeconds,
  int period = 30,
}) {
  if (secret.isEmpty || secret.length > 128) {
    throw ArgumentError.value(secret.length, 'secret');
  }
  if (period <= 0 || unixSeconds < 0) {
    throw ArgumentError('invalid steam inputs');
  }
  final message = Uint8List(8);
  final data = ByteData.sublistView(message);
  final counter = unixSeconds ~/ period;
  data.setUint32(0, counter ~/ 0x100000000);
  data.setUint32(4, counter & 0xffffffff);
  final mac = Hmac(sha1, secret).convert(message).bytes;
  final offset = mac.last & 0x0f;
  if (offset + 4 > mac.length) throw StateError('bad hmac offset');
  var full =
      ((mac[offset] & 0x7f) << 24) |
      (mac[offset + 1] << 16) |
      (mac[offset + 2] << 8) |
      mac[offset + 3];
  final out = StringBuffer();
  for (var i = 0; i < 5; i++) {
    out.write(steamAlphabet[full % 26]);
    full ~/= 26;
  }
  return out.toString();
}

String codeForAccount(Account account, {required int unixSeconds}) {
  final secret = account.secretBytes;
  switch (account.kind) {
    case OtpKind.steam:
      return generateSteam(
        secret: secret,
        unixSeconds: unixSeconds,
        period: account.period,
      );
    case OtpKind.hotp:
      return generateHotp(
        secret: secret,
        counter: account.counter,
        digits: account.digits,
        algorithm: account.algorithm,
      );
    case OtpKind.totp:
      return generateTotp(
        secret: secret,
        unixSeconds: unixSeconds,
        period: account.period,
        digits: account.digits,
        algorithm: account.algorithm,
      );
  }
}

int remainingSeconds(int unixSeconds, int period) {
  if (period <= 0) return 0;
  final mod = unixSeconds % period;
  if (mod == 0) return period;
  return period - mod;
}

String formatCode(String code) {
  if (code.length == 6 || code.length == 7) {
    return '${code.substring(0, 3)} ${code.substring(3)}';
  }
  if (code.length == 8) return '${code.substring(0, 4)} ${code.substring(4)}';
  return code;
}

Hash _hash(OtpAlgorithm algorithm) => switch (algorithm) {
  OtpAlgorithm.sha1 => sha1,
  OtpAlgorithm.sha256 => sha256,
  OtpAlgorithm.sha512 => sha512,
};
