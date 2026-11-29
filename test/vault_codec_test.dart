import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/vault_codec.dart';

void main() {
  const tiny = KdfParams(memory: 32, iterations: 1, parallelism: 1);
  final payload = Uint8List.fromList(utf8.encode('{"accounts":[]}'));

  test('passphrase round trip and a wrong passphrase fails', () async {
    final dek = randomBytes(32);
    final sealed = await sealVault(
      dek: dek,
      payload: payload,
      purpose: 'vault',
      passphrase: 'correct horse',
      factor: 'password',
      params: tiny,
    );
    final opened = await openWithPassphrase(sealed, 'correct horse');
    expect(opened, isA<OpenOk>());
    final ok = opened as OpenOk;
    expect(utf8.decode(ok.payload), '{"accounts":[]}');
    expect(ok.header.kdf, 'argon2id');
    wipeBytes(ok.dek);
    wipeBytes(ok.payload);

    final wrong = await openWithPassphrase(sealed, 'nope nope');
    expect(wrong, isA<OpenFailed>());
  });

  test('duress passphrase does not return the vault', () async {
    final dek = randomBytes(32);
    final duress = await sealDuress('9876', tiny);
    final sealed = await sealVault(
      dek: dek,
      payload: payload,
      purpose: 'vault',
      passphrase: '1234',
      factor: 'pin',
      params: tiny,
      duress: duress,
    );
    final decoy = await openWithPassphrase(sealed, '9876');
    expect(decoy, isA<OpenDuress>());
    final real = await openWithPassphrase(sealed, '1234');
    expect(real, isA<OpenOk>());
  });

  test('raw key opens a vault with no passphrase', () async {
    final dek = randomBytes(32);
    final sealed = await sealVault(dek: dek, payload: payload, purpose: 'vault');
    final clear = await openWithDek(sealed, dek);
    expect(utf8.decode(clear), '{"accounts":[]}');
    final header = unpackVault(sealed).header;
    expect(header.hasPassphrase, isFalse);
    expect(header.params.memory, defaultKdfMemory);
    expect(header.params.iterations, defaultKdfIterations);
  });

  test('rejects a truncated file', () {
    expect(() => unpackVault(Uint8List.fromList([0x53, 0x47, 0x58, 0x31])), throwsFormatException);
  });
}
