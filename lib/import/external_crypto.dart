import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

// Shared decryption helpers for the encrypted backup formats of other
// authenticator apps. Every function throws FormatException on bad input so
// the importer boundary can map failures to one clean error type.

Uint8List hexDecode(String hex) {
  final clean = hex.trim();
  if (clean.length % 2 != 0 || !RegExp(r'^[0-9a-fA-F]*$').hasMatch(clean)) {
    throw const FormatException('bad hex');
  }
  final out = Uint8List(clean.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(clean.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

Future<Uint8List> aesGcmOpen({
  required Uint8List key,
  required Uint8List nonce,
  required Uint8List ciphertext,
  required Uint8List tag,
  List<int> aad = const [],
}) async {
  if (key.length != 32) throw const FormatException('bad key length');
  final plain = await AesGcm.with256bits().decrypt(
    SecretBox(ciphertext, nonce: nonce, mac: Mac(tag)),
    secretKey: SecretKey(key),
    aad: aad,
  );
  return Uint8List.fromList(plain);
}

// AES-GCM where the tag rides at the end of the ciphertext, as in 2FAS,
// andOTP, Stratum and Proton files.
Future<Uint8List> aesGcmOpenCombined({
  required Uint8List key,
  required Uint8List nonce,
  required Uint8List combined,
  List<int> aad = const [],
}) async {
  if (combined.length < 16) throw const FormatException('truncated');
  final tag = Uint8List.sublistView(combined, combined.length - 16);
  final ciphertext = Uint8List.sublistView(combined, 0, combined.length - 16);
  return aesGcmOpen(
    key: key,
    nonce: nonce,
    ciphertext: Uint8List.fromList(ciphertext),
    tag: Uint8List.fromList(tag),
    aad: aad,
  );
}

Future<Uint8List> aesCbcOpen({
  required Uint8List key,
  required Uint8List iv,
  required Uint8List ciphertext,
}) async {
  if (key.length != 32) throw const FormatException('bad key length');
  if (iv.length != 16) throw const FormatException('bad iv length');
  if (ciphertext.isEmpty || ciphertext.length % 16 != 0) {
    throw const FormatException('bad ciphertext length');
  }
  final plain = await AesCbc.with256bits(macAlgorithm: MacAlgorithm.empty)
      .decrypt(
        SecretBox(ciphertext, nonce: iv, mac: Mac.empty),
        secretKey: SecretKey(key),
      );
  return Uint8List.fromList(plain);
}

Future<Uint8List> pbkdf2Key({
  required Uint8List password,
  required Uint8List salt,
  required int iterations,
  required int bits,
  bool sha1 = false,
}) async {
  if (iterations < 1 || iterations > 5000000) {
    throw ArgumentError('pbkdf2 iterations out of range');
  }
  final kdf = Pbkdf2(
    macAlgorithm: sha1 ? Hmac.sha1() : Hmac.sha256(),
    iterations: iterations,
    bits: bits,
  );
  final key = await kdf.deriveKey(secretKey: SecretKey(password), nonce: salt);
  return Uint8List.fromList(await key.extractBytes());
}

// HKDF-Expand-only SHA256 as Bitwarden uses it to stretch the export key.
Future<Uint8List> hkdfExpandSha256({
  required Uint8List key,
  required String info,
  int length = 32,
}) async {
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: length);
  final out = await hkdf.deriveKey(
    secretKey: SecretKey(key),
    nonce: const <int>[],
    info: utf8.encode(info),
  );
  return Uint8List.fromList(await out.extractBytes());
}

Future<Uint8List> sha256Bytes(List<int> data) async {
  final digest = await Sha256().hash(data);
  return Uint8List.fromList(digest.bytes);
}
