import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/crypto/vault_codec.dart';

Future<List<String>> loadPairingWordlist() async {
  final text = await rootBundle.loadString('assets/sync/wordlist.txt');
  final words = text
      .split('\n')
      .map((w) => w.trim())
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.length != 2048) throw StateError('bad wordlist');
  return words;
}

Uint8List generatePairingSecret() {
  final bytes = randomBytes(9);
  bytes[0] = bytes[0] & 0x03;
  return bytes;
}

List<String> encodePairingWords(Uint8List secret, List<String> wordlist) {
  if (secret.length != 9 || secret[0] > 0x03) {
    throw ArgumentError('bad pairing secret');
  }
  var value = BigInt.zero;
  for (final byte in secret) {
    value = (value << 8) | BigInt.from(byte);
  }
  final words = <String>[];
  for (var i = 5; i >= 0; i--) {
    final index = (value >> (11 * i)) & BigInt.from(0x7ff);
    words.add(wordlist[index.toInt()]);
  }
  return words;
}

List<String> generatePairingWords(List<String> wordlist) {
  return encodePairingWords(generatePairingSecret(), wordlist);
}

Uint8List decodePairingWords(List<String> words, List<String> wordlist) {
  if (words.length != 6) throw const FormatException('need six words');
  final index = <String, int>{};
  for (var i = 0; i < wordlist.length; i++) {
    index[wordlist[i]] = i;
  }
  var value = BigInt.zero;
  for (final word in words) {
    final at = index[word];
    if (at == null) throw const FormatException('unknown word');
    value = (value << 11) | BigInt.from(at);
  }
  final out = Uint8List(9);
  for (var i = 8; i >= 0; i--) {
    out[i] = (value & BigInt.from(0xff)).toInt();
    value = value >> 8;
  }
  if (value != BigInt.zero) throw const FormatException('bad words');
  return out;
}

Future<Uint8List> pairingPsk(Uint8List secret) async {
  if (secret.length != 9) throw ArgumentError('bad pairing secret');
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  final key = await hkdf.deriveKey(
    secretKey: SecretKey(secret),
    nonce: const [],
    info: utf8Bytes('sigilbox-pair-psk'),
  );
  return Uint8List.fromList(await key.extractBytes());
}

Uint8List utf8Bytes(String text) {
  return Uint8List.fromList(utf8.encode(text));
}

class PairingPayload {
  const PairingPayload({
    required this.words,
    required this.secret,
    required this.addresses,
  });

  final List<String> words;
  final Uint8List secret;
  final List<({String host, int port})> addresses;
}

String buildPairingUri(
  List<String> words,
  List<({String host, int port})> addresses,
) {
  final joined = words.join('-');
  final where = addresses.map((a) => '${a.host}:${a.port}').join(',');
  return 'sigilbox-pair://v1?w=$joined&a=${Uri.encodeComponent(where)}';
}

PairingPayload parsePairingUri(String raw, List<String> wordlist) {
  final uri = Uri.parse(raw.trim());
  if (uri.scheme != 'sigilbox-pair' ||
      uri.host != 'v1' ||
      uri.path.isNotEmpty && uri.path != '/') {
    throw const FormatException('not a pairing link');
  }
  if (!uri.hasQuery || uri.queryParameters.keys.length > 2) {
    throw const FormatException('not a pairing link');
  }
  final joined = uri.queryParameters['w'] ?? '';
  final words = joined.split('-');
  if (words.length != 6 ||
      words.any(
        (w) =>
            w.isEmpty ||
            w != w.toLowerCase() ||
            !RegExp(r'^[a-z]+$').hasMatch(w),
      )) {
    throw const FormatException('bad pairing words');
  }
  final secret = decodePairingWords(words, wordlist);
  final addresses = <({String host, int port})>[];
  final where = uri.queryParameters['a'] ?? '';
  if (where.isNotEmpty) {
    for (final part in where.split(',')) {
      final match = RegExp(r'^([A-Za-z0-9.\-]+):([0-9]{1,5})$')
          .firstMatch(part);
      if (match == null) throw const FormatException('bad pairing address');
      final port = int.parse(match.group(2)!);
      if (port < 1 || port > 65535) {
        throw const FormatException('bad pairing address');
      }
      addresses.add((host: match.group(1)!, port: port));
    }
  }
  return PairingPayload(words: words, secret: secret, addresses: addresses);
}
