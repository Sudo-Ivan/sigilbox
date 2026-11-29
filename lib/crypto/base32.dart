import 'dart:convert';
import 'dart:typed_data';

const base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

Uint8List decodeBase32(String input) {
  final cleaned = input
      .toUpperCase()
      .replaceAll(RegExp(r'[\s-]'), '')
      .replaceAll('=', '');
  if (cleaned.isEmpty) throw const FormatException('empty secret');
  var buffer = 0;
  var bits = 0;
  final out = <int>[];
  for (final unit in cleaned.codeUnits) {
    final value = base32Alphabet.indexOf(String.fromCharCode(unit));
    if (value < 0) throw const FormatException('bad base32');
    buffer = (buffer << 5) | value;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      out.add((buffer >> bits) & 0xff);
    }
  }
  return Uint8List.fromList(out);
}

String encodeBase32(List<int> data) {
  var buffer = 0;
  var bits = 0;
  final out = StringBuffer();
  for (final byte in data) {
    buffer = (buffer << 8) | (byte & 0xff);
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.write(base32Alphabet[(buffer >> bits) & 31]);
    }
  }
  if (bits > 0) {
    out.write(base32Alphabet[(buffer << (5 - bits)) & 31]);
  }
  return out.toString();
}

Uint8List decodeBase64Loose(String input) {
  var trimmed = input.trim();
  if (trimmed.isEmpty) throw const FormatException('empty secret');
  final remainder = trimmed.length % 4;
  if (remainder != 0) {
    trimmed = trimmed.padRight(trimmed.length + (4 - remainder), '=');
  }
  try {
    return Uint8List.fromList(base64.decode(trimmed));
  } on FormatException {
    throw const FormatException('bad base64');
  }
}
