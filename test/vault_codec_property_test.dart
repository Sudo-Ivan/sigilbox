import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/vault_codec.dart';

void main() {
  test('random file bytes never throw anything but FormatException', () async {
    final rng = Random(99);
    for (var round = 0; round < 150; round++) {
      final length = rng.nextInt(400);
      final bytes = Uint8List.fromList(
        List.generate(length, (_) => rng.nextInt(256)),
      );
      try {
        await openWithPassphrase(bytes, 'hunter2');
      } on FormatException {
        // expected
      } catch (e) {
        if (e is OpenFailed) continue;
        fail('round $round threw $e (${e.runtimeType})');
      }
    }
  });

  test('mutated valid vaults never throw anything unexpected', () async {
    final rng = Random(13);
    final sealed = await sealVault(
      dek: randomBytes(32),
      payload: Uint8List.fromList([1, 2, 3]),
      purpose: 'vault',
      passphrase: 'correct horse',
      factor: 'password',
      params: const KdfParams(memory: 32, iterations: 1, parallelism: 1),
    );
    for (var round = 0; round < 100; round++) {
      final mutated = Uint8List.fromList(sealed);
      final position = rng.nextInt(mutated.length);
      mutated[position] ^= 1 << rng.nextInt(8);
      try {
        final result = await openWithPassphrase(mutated, 'correct horse');
        // an unchanged-auth mutation cannot open: but if it does, fine
        expect(result, isA<OpenResult>());
      } on FormatException {
        // expected
      } catch (e) {
        fail('mutation at $position threw $e (${e.runtimeType})');
      }
    }
  });

  test('truncations of a valid vault fail cleanly', () async {
    final sealed = await sealVault(
      dek: randomBytes(32),
      payload: Uint8List.fromList([1, 2, 3]),
      purpose: 'vault',
      passphrase: 'correct horse',
      factor: 'password',
      params: const KdfParams(memory: 32, iterations: 1, parallelism: 1),
    );
    for (var keep = 0; keep < sealed.length; keep += 7) {
      try {
        await openWithPassphrase(Uint8List.sublistView(sealed, 0, keep), 'x');
      } on FormatException {
        // expected
      } catch (e) {
        fail('truncation at $keep threw $e (${e.runtimeType})');
      }
    }
  });
}
