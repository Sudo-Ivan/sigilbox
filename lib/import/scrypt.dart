import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

// Pure Dart scrypt from RFC 7914, so encrypted Aegis backups can be read
// everywhere including the web build. Heavy parameter sets run in an isolate.
Future<Uint8List> scryptKey({
  required String password,
  required Uint8List salt,
  required int n,
  required int r,
  required int p,
  int length = 32,
}) async {
  if (n < 2 || n & (n - 1) != 0 || n > 1 << 20) {
    throw ArgumentError('scrypt N out of range');
  }
  if (r < 1 || r > 16 || p < 1 || p > 16) {
    throw ArgumentError('scrypt r/p out of range');
  }
  if ((n * r * 128) > 1 << 28) {
    throw ArgumentError('scrypt memory cost too high');
  }
  final args = <Object>[password, salt, n, r, p, length];
  try {
    return await Isolate.run(() => _scryptJob(args));
  } on UnsupportedError {
    return _scryptJob(args);
  }
}

Future<Uint8List> _scryptJob(List<Object> args) {
  return scryptKeySync(
    password: args[0] as String,
    salt: args[1] as Uint8List,
    n: args[2] as int,
    r: args[3] as int,
    p: args[4] as int,
    length: args[5] as int,
  );
}

Future<Uint8List> scryptKeySync({
  required String password,
  required Uint8List salt,
  required int n,
  required int r,
  required int p,
  int length = 32,
}) async {
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 1,
    bits: p * 128 * r * 8,
  );
  final passwordBytes = Uint8List.fromList(utf8.encode(password));
  final first = await pbkdf2.deriveKey(
    secretKey: SecretKey(passwordBytes),
    nonce: salt,
  );
  final b = Uint8List.fromList(await first.extractBytes());
  final blockSize = 128 * r;
  for (var i = 0; i < p; i++) {
    final block = Uint8List.sublistView(b, i * blockSize, (i + 1) * blockSize);
    _romix(block, n, r);
  }
  final second = await Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 1,
    bits: length * 8,
  ).deriveKey(secretKey: SecretKey(passwordBytes), nonce: b);
  final out = Uint8List.fromList(await second.extractBytes());
  for (var i = 0; i < passwordBytes.length; i++) {
    passwordBytes[i] = 0;
  }
  return out;
}

// ROMix(B, N) from RFC 7914 section 4, operating in place.
void _romix(Uint8List block, int n, int r) {
  final blockSize = 128 * r;
  final x = Uint8List.fromList(block);
  final v = Uint8List(blockSize * n);
  for (var i = 0; i < n; i++) {
    v.setRange(i * blockSize, (i + 1) * blockSize, x);
    _blockMix(x, r);
  }
  for (var i = 0; i < n; i++) {
    final j = _integerify(x, r) & (n - 1);
    final offset = j * blockSize;
    for (var k = 0; k < blockSize; k++) {
      x[k] ^= v[offset + k];
    }
    _blockMix(x, r);
  }
  block.setRange(0, blockSize, x);
}

int _integerify(Uint8List x, int r) {
  final offset = (2 * r - 1) * 64;
  return x[offset] |
      (x[offset + 1] << 8) |
      (x[offset + 2] << 16) |
      (x[offset + 3] << 24);
}

// BlockMix with the Salsa20/8 core, in place on a 128*r byte block.
void _blockMix(Uint8List b, int r) {
  final x = Uint8List(64);
  x.setRange(0, 64, b, (2 * r - 1) * 64);
  final y = Uint8List(128 * r);
  for (var i = 0; i < 2 * r; i++) {
    for (var k = 0; k < 64; k++) {
      x[k] ^= b[i * 64 + k];
    }
    _salsa208(x);
    final half = i.isEven ? i ~/ 2 : r + (i - 1) ~/ 2;
    y.setRange(half * 64, half * 64 + 64, x);
  }
  b.setRange(0, 128 * r, y);
}

int _rotl(int value, int shift) =>
    ((value << shift) | (value >>> (32 - shift))) & 0xFFFFFFFF;

void _salsa208(Uint8List block) {
  final input = Uint32List(16);
  for (var i = 0; i < 16; i++) {
    input[i] =
        block[i * 4] |
        (block[i * 4 + 1] << 8) |
        (block[i * 4 + 2] << 16) |
        (block[i * 4 + 3] << 24);
  }
  final x = Uint32List.fromList(input);
  void quarter(int a, int b, int c, int d) {
    x[b] ^= _rotl((x[a] + x[d]) & 0xFFFFFFFF, 7);
    x[c] ^= _rotl((x[b] + x[a]) & 0xFFFFFFFF, 9);
    x[d] ^= _rotl((x[c] + x[b]) & 0xFFFFFFFF, 13);
    x[a] ^= _rotl((x[d] + x[c]) & 0xFFFFFFFF, 18);
  }

  for (var round = 0; round < 8; round += 2) {
    quarter(0, 4, 8, 12);
    quarter(5, 9, 13, 1);
    quarter(10, 14, 2, 6);
    quarter(15, 3, 7, 11);
    quarter(0, 1, 2, 3);
    quarter(5, 6, 7, 4);
    quarter(10, 11, 8, 9);
    quarter(15, 12, 13, 14);
  }
  for (var i = 0; i < 16; i++) {
    final value = (x[i] + input[i]) & 0xFFFFFFFF;
    block[i * 4] = value & 0xFF;
    block[i * 4 + 1] = (value >>> 8) & 0xFF;
    block[i * 4 + 2] = (value >>> 16) & 0xFF;
    block[i * 4 + 3] = (value >>> 24) & 0xFF;
  }
}
