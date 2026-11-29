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
    final sealed = await sealVault(
      dek: dek,
      payload: payload,
      purpose: 'vault',
    );
    final clear = await openWithDek(sealed, dek);
    expect(utf8.decode(clear), '{"accounts":[]}');
    final header = unpackVault(sealed).header;
    expect(header.hasPassphrase, isFalse);
    expect(header.params.memory, defaultKdfMemory);
    expect(header.params.iterations, defaultKdfIterations);
  });

  test('hardware mac is required with the passphrase', () async {
    final dek = randomBytes(32);
    final mac = Uint8List.fromList(
      List<int>.generate(20, (index) => index + 1),
    );
    final sealed = await sealVault(
      dek: dek,
      payload: payload,
      purpose: 'vault',
      passphrase: '1234',
      factor: 'pin',
      params: tiny,
      hardware: HardwareFactor(slot: 2, challenge: Uint8List(64)),
      hardwareMac: mac,
    );
    final waiting = await openWithPassphrase(sealed, '1234');
    expect(waiting, isA<OpenNeedsHardware>());
    final opened = await openWithPassphrase(sealed, '1234', hardwareMac: mac);
    expect(opened, isA<OpenOk>());
    final wrongMac = Uint8List.fromList(mac);
    wrongMac[0] ^= 0xff;
    final denied = await openWithPassphrase(
      sealed,
      '1234',
      hardwareMac: wrongMac,
    );
    expect(denied, isA<OpenFailed>());
  });

  test('rejects a truncated file', () {
    expect(
      () => unpackVault(Uint8List.fromList([0x53, 0x47, 0x58, 0x31])),
      throwsFormatException,
    );
  });

  group('hostile headers throw only FormatException', () {
    Future<Uint8List> patched(Map<String, Object?> edits) async {
      final dek = randomBytes(32);
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        passphrase: '1234',
        factor: 'pin',
        params: tiny,
      );
      final parsed = unpackVault(sealed);
      final header = parsed.header.toJson()..addAll(edits);
      final headerBytes = utf8.encode(jsonEncode(header));
      final len = ByteData.sublistView(Uint8List.fromList(sealed)).getUint32(4);
      final tail = sealed.sublist(8 + len);
      final out = BytesBuilder(copy: false)
        ..add([0x53, 0x47, 0x58, 0x31])
        ..add(
          (ByteData(4)..setUint32(0, headerBytes.length)).buffer.asUint8List(),
        )
        ..add(headerBytes)
        ..add(tail);
      return Uint8List.fromList(out.toBytes());
    }

    test('huge kdf memory is rejected', () async {
      final file = await patched({'memory': 99999999});
      expect(() => unpackVault(file), throwsFormatException);
    });

    test('non-integer kdf values are rejected', () async {
      final file = await patched({'iterations': 'lots'});
      expect(() => unpackVault(file), throwsFormatException);
    });

    test('out of range iterations and parallelism are rejected', () async {
      for (final edits in [
        {'iterations': 0},
        {'iterations': 99},
        {'parallelism': 0},
        {'parallelism': 64},
        {'memory': 4},
      ]) {
        final file = await patched(edits);
        expect(() => unpackVault(file), throwsFormatException);
      }
    });

    test('bad salt and nonce sizes are rejected', () async {
      for (final edits in [
        {'salt': base64Encode(Uint8List(4))},
        {'wrapNonce': base64Encode(Uint8List(11))},
        {'wrappedKey': base64Encode(Uint8List(47))},
        {'padSalt': base64Encode(Uint8List(100))},
      ]) {
        final file = await patched(edits);
        expect(() => unpackVault(file), throwsFormatException);
      }
    });

    test('bad hardware slots are rejected', () async {
      final file = await patched({
        'hardware': {'slot': 3, 'challenge': base64Encode(Uint8List(32))},
      });
      expect(() => unpackVault(file), throwsFormatException);
    });

    test('not-json and junk base64 throw FormatException', () async {
      final headerBytes = utf8.encode('{not json');
      final dek = randomBytes(32);
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
      );
      final len = ByteData.sublistView(Uint8List.fromList(sealed)).getUint32(4);
      final tail = sealed.sublist(8 + len);
      final out = BytesBuilder(copy: false)
        ..add([0x53, 0x47, 0x58, 0x31])
        ..add(
          (ByteData(4)..setUint32(0, headerBytes.length)).buffer.asUint8List(),
        )
        ..add(headerBytes)
        ..add(tail);
      expect(
        () => unpackVault(Uint8List.fromList(out.toBytes())),
        throwsFormatException,
      );
      final file = await patched({'salt': '!!!not-base64!!!'});
      expect(() => unpackVault(file), throwsFormatException);
    });
  });
}
