import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/vault_codec.dart';

// Seals a vault exactly the way format version 1 did: no AAD anywhere.
Future<Uint8List> sealV1Legacy({
  required Uint8List dek,
  required Uint8List payload,
  required String purpose,
  String? passphrase,
  String factor = 'none',
  KdfParams params = KdfParams.standard,
  DuressRecord? duress,
  Uint8List? padSalt,
}) async {
  Future<({Uint8List nonce, Uint8List box})> encrypt(
    List<int> key,
    List<int> clear,
  ) async {
    final algorithm = AesGcm.with256bits();
    final secret = await algorithm.newSecretKeyFromBytes(key);
    final box = await algorithm.encrypt(clear, secretKey: secret);
    final packed = Uint8List(box.cipherText.length + box.mac.bytes.length);
    packed.setAll(0, box.cipherText);
    packed.setAll(box.cipherText.length, box.mac.bytes);
    return (nonce: Uint8List.fromList(box.nonce), box: packed);
  }

  final data = await encrypt(dek, payload);
  final header = <String, Object?>{
    'version': 1,
    'purpose': purpose,
    'kdf': passphrase == null ? 'none' : 'argon2id',
    'factor': passphrase == null ? 'none' : factor,
    'padSalt': base64Encode(padSalt ?? randomBytes(16)),
    if (duress != null) 'duress': duress.toJson(),
  };
  if (passphrase != null) {
    final salt = randomBytes(16);
    final kek = await deriveKey(passphrase, salt, params);
    final wrap = await encrypt(kek, dek);
    wipeBytes(kek);
    header.addAll(params.toJson());
    header['salt'] = base64Encode(salt);
    header['wrapNonce'] = base64Encode(wrap.nonce);
    header['wrappedKey'] = base64Encode(wrap.box);
  }
  final headerBytes = utf8.encode(jsonEncode(header));
  final out = BytesBuilder(copy: false)
    ..add(vaultMagic)
    ..add((ByteData(4)..setUint32(0, headerBytes.length)).buffer.asUint8List())
    ..add(headerBytes)
    ..add(data.nonce)
    ..add(data.box);
  return out.toBytes();
}

// Seals a duress record the way version 1 did, without the AAD.
Future<DuressRecord> sealDuressV1(String passphrase, KdfParams params) async {
  final salt = randomBytes(16);
  final kek = await deriveKey(passphrase, salt, params);
  final algorithm = AesGcm.with256bits();
  final secret = await algorithm.newSecretKeyFromBytes(kek);
  final box = await algorithm.encrypt(
    utf8.encode(duressMarker),
    secretKey: secret,
  );
  wipeBytes(kek);
  final packed = Uint8List(box.cipherText.length + box.mac.bytes.length);
  packed.setAll(0, box.cipherText);
  packed.setAll(box.cipherText.length, box.mac.bytes);
  return DuressRecord(
    params: params,
    salt: salt,
    wrapNonce: Uint8List.fromList(box.nonce),
    wrapped: packed,
  );
}

Uint8List editHeader(Uint8List file, Map<String, Object?> edits) {
  final parsed = unpackVault(file);
  final header = parsed.header.toJson()..addAll(edits);
  final headerBytes = utf8.encode(jsonEncode(header));
  final len = ByteData.sublistView(file).getUint32(4);
  final tail = file.sublist(8 + len);
  final out = BytesBuilder(copy: false)
    ..add(vaultMagic)
    ..add((ByteData(4)..setUint32(0, headerBytes.length)).buffer.asUint8List())
    ..add(headerBytes)
    ..add(tail);
  return Uint8List.fromList(out.toBytes());
}

void main() {
  const tiny = KdfParams(memory: 32, iterations: 1, parallelism: 1);
  final payload = Uint8List.fromList(utf8.encode('{"accounts":[]}'));

  Future<Uint8List> sealV2({String? passphrase, String factor = 'pin'}) {
    return sealVault(
      dek: randomBytes(32),
      payload: payload,
      purpose: 'vault',
      passphrase: passphrase,
      factor: passphrase == null ? 'none' : factor,
      params: tiny,
    );
  }

  test('v2 round trip uses authenticated encryption', () async {
    final sealed = await sealV2(passphrase: '123456');
    final header = unpackVault(sealed).header;
    expect(header.version, vaultFormatVersion);
    final opened = await openWithPassphrase(sealed, '123456');
    expect(opened, isA<OpenOk>());
    expect((opened as OpenOk).kek, isNotNull);
    wipeBytes(opened.dek);
    wipeBytes(opened.payload);
  });

  test('v1 file opens and upgrades to v2', () async {
    final dek = randomBytes(32);
    final v1 = await sealV1Legacy(
      dek: dek,
      payload: payload,
      purpose: 'vault',
      passphrase: '123456',
      factor: 'pin',
      params: tiny,
    );
    expect(unpackVault(v1).header.version, 1);
    final opened = await openWithPassphrase(v1, '123456');
    expect(opened, isA<OpenOk>());
    final ok = opened as OpenOk;
    final upgraded = await rewrapV2(
      header: ok.header,
      dek: ok.dek,
      payload: ok.payload,
      kek: ok.kek,
    );
    final header = unpackVault(upgraded).header;
    expect(header.version, vaultFormatVersion);
    expect(header.kdf, 'argon2id');
    final reopened = await openWithPassphrase(upgraded, '123456');
    expect(reopened, isA<OpenOk>());
    expect(utf8.decode((reopened as OpenOk).payload), '{"accounts":[]}');
    final wrong = await openWithPassphrase(upgraded, '654321');
    expect(wrong, isA<OpenFailed>());
  });

  test('kdf none v1 file upgrades without a kek', () async {
    final dek = randomBytes(32);
    final v1 = await sealV1Legacy(dek: dek, payload: payload, purpose: 'vault');
    final opened = await openWithDek(v1, dek);
    expect(utf8.decode(opened), '{"accounts":[]}');
    final upgraded = await rewrapV2(
      header: unpackVault(v1).header,
      dek: dek,
      payload: payload,
    );
    expect(unpackVault(upgraded).header.version, vaultFormatVersion);
    final clear = await openWithDek(upgraded, dek);
    expect(utf8.decode(clear), '{"accounts":[]}');
  });

  group('header tampering fails to open', () {
    Future<void> expectTamperFails(Map<String, Object?> edits) async {
      final dek = randomBytes(32);
      final sealed = await sealVault(
        dek: dek,
        payload: payload,
        purpose: 'vault',
        passphrase: '123456',
        factor: 'pin',
        params: tiny,
        hardware: HardwareFactor(slot: 2, challenge: Uint8List(64)),
        hardwareMac: Uint8List(20),
      );
      final tampered = editHeader(sealed, edits);
      final result = await openWithPassphrase(
        tampered,
        '123456',
        hardwareMac: Uint8List(20),
      );
      expect(
        result,
        isNot(isA<OpenOk>()),
        reason: 'edits $edits must not open',
      );
      final dekOnly = await openWithDek(
        tampered,
        dek,
      ).then((_) => true, onError: (_) => false);
      expect(dekOnly, isFalse, reason: 'payload decrypt must fail for $edits');
    }

    test('memory', () => expectTamperFails({'memory': 33}));
    test('iterations', () => expectTamperFails({'iterations': 2}));
    test('parallelism', () => expectTamperFails({'parallelism': 2}));
    test('factor', () => expectTamperFails({'factor': 'none'}));
    test('kdf', () => expectTamperFails({'kdf': 'none'}));
    test('purpose', () => expectTamperFails({'purpose': 'backup'}));
    test(
      'hardware slot',
      () => expectTamperFails({
        'hardware': {'slot': 1, 'challenge': base64Encode(Uint8List(64))},
      }),
    );
    test('hardware removed', () => expectTamperFails({'hardware': null}));
    test('version downgrade', () => expectTamperFails({'version': 1}));
    test('version bump', () => expectTamperFails({'version': 3}));
  });

  test('duress still matches after upgrade and replaceHeader', () async {
    final dek = randomBytes(32);
    final legacyDuress = await sealDuressV1('987654', tiny);
    final v1 = await sealV1Legacy(
      dek: dek,
      payload: payload,
      purpose: 'vault',
      passphrase: '123456',
      factor: 'pin',
      params: tiny,
      duress: legacyDuress,
    );
    final hitV1 = await openWithPassphrase(v1, '987654');
    expect(hitV1, isA<OpenDuress>());
    final opened = await openWithPassphrase(v1, '123456') as OpenOk;
    final upgraded = await rewrapV2(
      header: opened.header,
      dek: opened.dek,
      payload: opened.payload,
      kek: opened.kek,
    );
    final hitV2 = await openWithPassphrase(upgraded, '987654');
    expect(hitV2, isA<OpenDuress>(), reason: 'legacy duress must survive');
    final real = await openWithPassphrase(upgraded, '123456');
    expect(real, isA<OpenOk>());

    // replaceHeader swaps in a fresh v2-sealed duress record
    final header = unpackVault(upgraded).header;
    final fresh = await sealDuress('555555', tiny);
    final replaced = replaceHeader(upgraded, header.copy(duress: fresh));
    final hitNew = await openWithPassphrase(replaced, '555555');
    expect(hitNew, isA<OpenDuress>());
    final missOld = await openWithPassphrase(replaced, '987654');
    expect(missOld, isA<OpenFailed>());
    final stillOpens = await openWithPassphrase(replaced, '123456');
    expect(stillOpens, isA<OpenOk>());
  });

  test('backup purpose seals and opens as v2', () async {
    final sealed = await sealVault(
      dek: randomBytes(32),
      payload: payload,
      purpose: 'backup',
      passphrase: 'backup password',
      factor: 'password',
      params: tiny,
    );
    expect(unpackVault(sealed).header.purpose, 'backup');
    expect(unpackVault(sealed).header.version, vaultFormatVersion);
    final opened = await openWithPassphrase(sealed, 'backup password');
    expect(opened, isA<OpenOk>());
  });

  test('resealPayload keeps v2 authentication', () async {
    final dek = randomBytes(32);
    final sealed = await sealVault(
      dek: dek,
      payload: payload,
      purpose: 'vault',
    );
    final updated = Uint8List.fromList(utf8.encode('{"accounts":[1]}'));
    final resealed = await resealPayload(sealed, dek, updated);
    final clear = await openWithDek(resealed, dek);
    expect(utf8.decode(clear), '{"accounts":[1]}');
    final tampered = editHeader(resealed, {'version': 1});
    await expectLater(openWithDek(tampered, dek), throwsA(anything));
  });
}
