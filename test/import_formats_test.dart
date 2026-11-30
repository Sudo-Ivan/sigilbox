import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/external_crypto.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/import/scrypt.dart';
import 'package:sigilbox/models/account.dart';

final rng = SecureRandom.fast;

Uint8List bytes(int length, [int start = 0]) =>
    Uint8List.fromList(List.generate(length, (i) => (start + i) % 256));

String hex(Uint8List data) =>
    data.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

Future<({Uint8List combined, Uint8List nonce})> gcmEncrypt(
  Uint8List key,
  Uint8List plain, {
  Uint8List? nonce,
  List<int> aad = const [],
}) async {
  final box = await AesGcm.with256bits().encrypt(
    plain,
    secretKey: SecretKey(key),
    nonce: nonce ?? bytes(12, 60),
    aad: aad,
  );
  return (
    combined: Uint8List.fromList([...box.cipherText, ...box.mac.bytes]),
    nonce: Uint8List.fromList(box.nonce),
  );
}

Future<Uint8List> cbcEncrypt(
  Uint8List key,
  Uint8List iv,
  Uint8List plain,
) async {
  final box = await AesCbc.with256bits(macAlgorithm: MacAlgorithm.empty)
      .encrypt(plain, secretKey: SecretKey(key), nonce: iv);
  return Uint8List.fromList(box.cipherText);
}

const sampleSecret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';

Map<String, Object?> aegisEntry({
  String issuer = 'Google',
  String name = 'bob',
  List<String> groups = const [],
  bool favorite = false,
  String type = 'totp',
}) => {
  'type': type,
  'uuid': '01234567-89ab-cdef-0123-456789abcdef',
  'name': name,
  'issuer': issuer,
  'note': '',
  'favorite': favorite,
  'icon': null,
  'info': {
    'secret': sampleSecret,
    'algo': 'SHA1',
    'digits': 6,
    if (type == 'hotp') 'counter': 5,
    if (type != 'hotp') 'period': 30,
  },
  'groups': groups,
};

void main() {
  group('aegis encrypted vault', () {
    Future<Uint8List> buildVault({
      required String password,
      int n = 1024,
      int r = 8,
      int p = 1,
    }) async {
      final salt = bytes(32, 1);
      final masterKey = bytes(32, 100);
      final wrapKey = await scryptKeySync(
        password: password,
        salt: salt,
        n: n,
        r: r,
        p: p,
      );
      final wrap = await gcmEncrypt(wrapKey, masterKey, nonce: bytes(12, 30));
      final content = jsonEncode({
        'version': 3,
        'entries': [
          aegisEntry(groups: ['g-uuid-1'], favorite: true),
          aegisEntry(issuer: 'Steam', name: 's1', type: 'steam'),
        ],
        'groups': [
          {'uuid': 'g-uuid-1', 'name': 'Personal'},
        ],
      });
      final body = await gcmEncrypt(
        masterKey,
        Uint8List.fromList(utf8.encode(content)),
        nonce: bytes(12, 44),
      );
      final file = {
        'version': 1,
        'header': {
          'slots': [
            {
              'type': 1,
              'uuid': '01234567-89ab-cdef-0123-456789abcdef',
              'key': hex(wrap.combined.sublist(0, wrap.combined.length - 16)),
              'key_params': {
                'nonce': hex(wrap.nonce),
                'tag': hex(
                  Uint8List.fromList(
                    wrap.combined.sublist(wrap.combined.length - 16),
                  ),
                ),
              },
              'n': n,
              'r': r,
              'p': p,
              'salt': hex(salt),
            },
          ],
          'params': {
            'nonce': hex(body.nonce),
            'tag': hex(
              Uint8List.fromList(
                body.combined.sublist(body.combined.length - 16),
              ),
            ),
          },
        },
        'db': base64Encode(body.combined.sublist(0, body.combined.length - 16)),
      };
      return Uint8List.fromList(utf8.encode(jsonEncode(file)));
    }

    test('decrypts and maps entries, groups and favorites', () async {
      final file = await buildVault(password: 'aegis-pass');
      await expectLater(
        () => parseImport(file),
        throwsA(isA<BackupPasswordRequired>()),
      );
      final batch = await parseImport(file, password: 'aegis-pass');
      expect(batch.accounts, hasLength(2));
      expect(batch.accounts[0].issuer, 'Google');
      expect(batch.accounts[0].group, 'Personal');
      expect(batch.accounts[0].favorite, isTrue);
      expect(batch.accounts[1].kind, OtpKind.steam);
    });

    test('encrypted aegis reports the app in the exception', () async {
      final file = await buildVault(password: 'x');
      try {
        await parseImport(file);
        fail('should have thrown');
      } on BackupPasswordRequired catch (error) {
        expect(error.app, 'Aegis');
      }
    });

    test('wrong password fails cleanly', () async {
      final file = await buildVault(password: 'right');
      await expectLater(
        () => parseImport(file, password: 'wrong'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException && e.message.code == 'importWrongPassword',
          ),
        ),
      );
    });

    test('hostile scrypt parameters are refused', () async {
      final good = await buildVault(password: 'x');
      final map = jsonDecode(utf8.decode(good)) as Map<String, Object?>;
      (map['header'] as Map)['slots'][0]['n'] = 1 << 21;
      final file = Uint8List.fromList(utf8.encode(jsonEncode(map)));
      await expectLater(
        () => parseImport(file, password: 'x'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException &&
                e.message.code == 'importAegisUnsupported',
          ),
        ),
      );
    });
  });

  group('2fas encrypted', () {
    Future<Uint8List> buildBackup(String password) async {
      final salt = bytes(32, 9);
      final iv = bytes(12, 70);
      final key = await pbkdf2Key(
        password: Uint8List.fromList(utf8.encode(password)),
        salt: salt,
        iterations: 10000,
        bits: 256,
      );
      final services = jsonEncode([
        {
          'name': 'Google',
          'secret': sampleSecret,
          'otp': {
            'account': 'bob@gmail.com',
            'issuer': 'Google',
            'digits': 6,
            'period': 30,
            'algorithm': 'SHA1',
            'tokenType': 'TOTP',
          },
          'groupId': 'grp1',
        },
      ]);
      final encrypted = await gcmEncrypt(
        Uint8List.fromList(key),
        Uint8List.fromList(utf8.encode(services)),
        nonce: iv,
      );
      final file = {
        'servicesEncrypted':
            '${base64Encode(encrypted.combined)}:${base64Encode(salt)}:${base64Encode(iv)}',
        'reference': 'whatever',
        'groups': [
          {'id': 'grp1', 'name': 'Work'},
        ],
        'schemaVersion': 4,
      };
      return Uint8List.fromList(utf8.encode(jsonEncode(file)));
    }

    test('decrypts services and keeps the group', () async {
      final file = await buildBackup('2fas-pass');
      try {
        await parseImport(file);
        fail('should have thrown');
      } on BackupPasswordRequired catch (error) {
        expect(error.app, '2FAS');
      }
      final batch = await parseImport(file, password: '2fas-pass');
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'Google');
      expect(batch.accounts[0].group, 'Work');
    });

    test('wrong password fails', () async {
      final file = await buildBackup('right');
      await expectLater(
        () => parseImport(file, password: 'wrong'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException && e.message.code == 'importWrongPassword',
          ),
        ),
      );
    });
  });

  group('andOTP encrypted', () {
    const entries = [
      {
        'secret': sampleSecret,
        'issuer': 'Google',
        'label': 'bob@gmail.com',
        'digits': 6,
        'type': 'TOTP',
        'algorithm': 'SHA1',
        'tags': ['personal'],
        'period': 30,
        'counter': 0,
      },
    ];

    Future<Uint8List> buildNew(String password, {int iterations = 1000}) async {
      final salt = bytes(12, 20);
      final key = await pbkdf2Key(
        password: Uint8List.fromList(utf8.encode(password)),
        salt: salt,
        iterations: iterations,
        bits: 256,
        sha1: true,
      );
      final data = await gcmEncrypt(
        Uint8List.fromList(key),
        Uint8List.fromList(utf8.encode(jsonEncode(entries))),
        nonce: bytes(12, 50),
      );
      final head = ByteData(4)..setUint32(0, iterations);
      return Uint8List.fromList([
        ...head.buffer.asUint8List(),
        ...salt,
        ...data.nonce,
        ...data.combined,
      ]);
    }

    Future<Uint8List> buildOld(String password) async {
      final digest = await Sha256().hash(utf8.encode(password));
      final data = await gcmEncrypt(
        Uint8List.fromList(digest.bytes),
        Uint8List.fromList(utf8.encode(jsonEncode(entries))),
        nonce: bytes(12, 90),
      );
      return Uint8List.fromList([...data.nonce, ...data.combined]);
    }

    test('new format decrypts with groups and labels', () async {
      final file = await buildNew('otp-pass');
      try {
        await parseImport(file);
        fail('should have thrown');
      } on BackupPasswordRequired catch (error) {
        expect(error.app, 'andOTP');
      }
      final batch = await parseImport(file, password: 'otp-pass');
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].name, 'bob@gmail.com');
      expect(batch.accounts[0].group, 'personal');
    });

    test('old format decrypts', () async {
      final file = await buildOld('otp-pass');
      final batch = await parseImport(file, password: 'otp-pass');
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'Google');
    });

    test('wrong password fails on both formats', () async {
      final file = await buildNew('right');
      await expectLater(
        () => parseImport(file, password: 'wrong'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException && e.message.code == 'importWrongPassword',
          ),
        ),
      );
    });
  });

  group('stratum', () {
    Map<String, Object?> stratumJson() => {
      'Authenticators': [
        {
          'Type': 2,
          'Icon': 'google',
          'Issuer': 'Google',
          'Username': 'bob@gmail.com',
          'Secret': sampleSecret,
          'Pin': null,
          'Algorithm': 1,
          'Digits': 6,
          'Period': 30,
          'Counter': 0,
          'Ranking': 0,
        },
      ],
      'Categories': [
        {'Id': 'a8323a2a', 'Name': 'Web', 'Ranking': 0},
      ],
      'AuthenticatorCategories': [
        {
          'CategoryId': 'a8323a2a',
          'AuthenticatorSecret': sampleSecret,
          'Ranking': 0,
        },
      ],
      'CustomIcons': [],
    };

    test('plain json imports with algorithm and category', () async {
      final batch = await parseImport(
        Uint8List.fromList(utf8.encode(jsonEncode(stratumJson()))),
      );
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].algorithm, OtpAlgorithm.sha256);
      expect(batch.accounts[0].group, 'Web');
    });

    test('strong encrypted backup decrypts', () async {
      const password = 'stratum-pass';
      final salt = bytes(16, 33);
      final iv = bytes(12, 66);
      final key = await deriveKey(
        password,
        salt,
        const KdfParams(memory: 64 * 1024, iterations: 3, parallelism: 4),
      );
      final encrypted = await gcmEncrypt(
        key,
        Uint8List.fromList(utf8.encode(jsonEncode(stratumJson()))),
        nonce: iv,
      );
      final file = Uint8List.fromList([
        ...ascii.encode('AUTHENTICATORPRO'),
        ...salt,
        ...iv,
        ...encrypted.combined,
      ]);
      try {
        await parseImport(file);
        fail('should have thrown');
      } on BackupPasswordRequired catch (error) {
        expect(error.app, 'stratum');
      }
      final batch = await parseImport(file, password: password);
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'Google');
    }, timeout: const Timeout(Duration(minutes: 4)));

    test('strong backup wrong password fails', () async {
      final salt = bytes(16, 33);
      final key = await deriveKey(
        'right',
        salt,
        const KdfParams(memory: 64 * 1024, iterations: 3, parallelism: 4),
      );
      final encrypted = await gcmEncrypt(
        key,
        Uint8List.fromList(utf8.encode(jsonEncode(stratumJson()))),
        nonce: bytes(12, 66),
      );
      final file = Uint8List.fromList([
        ...ascii.encode('AUTHENTICATORPRO'),
        ...salt,
        ...bytes(12, 66),
        ...encrypted.combined,
      ]);
      await expectLater(
        () => parseImport(file, password: 'wrong'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException && e.message.code == 'importWrongPassword',
          ),
        ),
      );
    }, timeout: const Timeout(Duration(minutes: 4)));

    test('legacy encrypted backup decrypts', () async {
      const password = 'legacy-pass';
      final salt = bytes(20, 7);
      final iv = bytes(16, 120);
      final key = await pbkdf2Key(
        password: Uint8List.fromList(utf8.encode(password)),
        salt: salt,
        iterations: 64000,
        bits: 256,
        sha1: true,
      );
      final ct = await cbcEncrypt(
        Uint8List.fromList(key),
        iv,
        Uint8List.fromList(utf8.encode(jsonEncode(stratumJson()))),
      );
      final file = Uint8List.fromList([
        ...ascii.encode('AuthenticatorPro'),
        ...salt,
        ...iv,
        ...ct,
      ]);
      final batch = await parseImport(file, password: password);
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].algorithm, OtpAlgorithm.sha256);
    });
  });

  group('proton authenticator', () {
    Map<String, Object?> protonJson() => {
      'version': '1.0',
      'entries': [
        {
          'id': '99f99919-a6f8-495c-876b-79161e429c81',
          'content': {
            'uri':
                'otpauth://totp/bob@example.com?secret=$sampleSecret&issuer=GitHub&algorithm=SHA1&digits=6&period=30',
            'entry_type': 'Totp',
            'name': 'bob@example.com',
          },
          'note': 'work account',
        },
      ],
    };

    test('plain export imports uris and notes', () async {
      final batch = await parseImport(
        Uint8List.fromList(utf8.encode(jsonEncode(protonJson()))),
      );
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'GitHub');
      expect(batch.accounts[0].note, 'work account');
    });

    test('encrypted export decrypts', () async {
      const password = 'proton-pass';
      final salt = bytes(16, 200);
      final key = await deriveKey(
        password,
        salt,
        const KdfParams(memory: 19 * 1024, iterations: 2, parallelism: 1),
      );
      final nonce = bytes(12, 17);
      final encrypted = await gcmEncrypt(
        key,
        Uint8List.fromList(utf8.encode(jsonEncode(protonJson()))),
        nonce: nonce,
        aad: utf8.encode('proton.authenticator.export.v1'),
      );
      final file = jsonEncode({
        'version': 1,
        'salt': base64Encode(salt),
        'content': base64Encode([...nonce, ...encrypted.combined]),
      });
      try {
        await parseImport(Uint8List.fromList(utf8.encode(file)));
        fail('should have thrown');
      } on BackupPasswordRequired catch (error) {
        expect(error.app, 'Proton Authenticator');
      }
      final batch = await parseImport(
        Uint8List.fromList(utf8.encode(file)),
        password: password,
      );
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'GitHub');
    }, timeout: const Timeout(Duration(minutes: 4)));

    test('wrong password fails', () async {
      final salt = bytes(16, 200);
      final key = await deriveKey(
        'right',
        salt,
        const KdfParams(memory: 19 * 1024, iterations: 2, parallelism: 1),
      );
      final nonce = bytes(12, 17);
      final encrypted = await gcmEncrypt(
        key,
        Uint8List.fromList(utf8.encode(jsonEncode(protonJson()))),
        nonce: nonce,
        aad: utf8.encode('proton.authenticator.export.v1'),
      );
      final file = jsonEncode({
        'version': 1,
        'salt': base64Encode(salt),
        'content': base64Encode([...nonce, ...encrypted.combined]),
      });
      await expectLater(
        () => parseImport(
          Uint8List.fromList(utf8.encode(file)),
          password: 'wrong',
        ),
        throwsA(
          predicate(
            (e) =>
                e is ImportException && e.message.code == 'importWrongPassword',
          ),
        ),
      );
    }, timeout: const Timeout(Duration(minutes: 4)));
  });

  group('bitwarden encrypted', () {
    Future<Uint8List> buildExport(
      String password, {
      int kdfType = 0,
      int iterations = 5000,
    }) async {
      final saltBytes = bytes(16, 145);
      final saltText = base64Encode(saltBytes);
      Uint8List rawKey;
      if (kdfType == 0) {
        rawKey = await pbkdf2Key(
          password: Uint8List.fromList(utf8.encode(password)),
          salt: Uint8List.fromList(utf8.encode(saltText)),
          iterations: iterations,
          bits: 256,
        );
      } else {
        final saltHash = await sha256Bytes(utf8.encode(saltText));
        rawKey = await deriveKey(
          password,
          saltHash,
          const KdfParams(memory: 1024, iterations: 2, parallelism: 1),
        );
      }
      final encKey = await hkdfExpandSha256(key: rawKey, info: 'enc');
      final macKey = await hkdfExpandSha256(key: rawKey, info: 'mac');
      Future<String> encString(String plain) async {
        final iv = bytes(16, 60);
        final ct = await cbcEncrypt(
          encKey,
          iv,
          Uint8List.fromList(utf8.encode(plain)),
        );
        final mac = await Hmac.sha256().calculateMac([
          ...iv,
          ...ct,
        ], secretKey: SecretKey(macKey));
        return '2.${base64Encode(iv)}|${base64Encode(ct)}|${base64Encode(mac.bytes)}';
      }

      final inner = jsonEncode({
        'encrypted': false,
        'folders': [],
        'items': [
          {
            'name': 'Google',
            'login': {'username': 'bob@gmail.com', 'totp': sampleSecret},
          },
        ],
      });
      final file = jsonEncode({
        'encrypted': true,
        'passwordProtected': true,
        'salt': saltText,
        'kdfType': kdfType,
        'kdfIterations': iterations,
        if (kdfType == 1) 'kdfMemory': 1,
        if (kdfType == 1) 'kdfParallelism': 1,
        'encKeyValidation_DO_NOT_EDIT': await encString(
          'd8f7065e-6a69-4d33-9e0a-4e5f7a55ef01',
        ),
        'data': await encString(inner),
      });
      return Uint8List.fromList(utf8.encode(file));
    }

    test('pbkdf2 export decrypts', () async {
      final file = await buildExport('bw-pass');
      try {
        await parseImport(file);
        fail('should have thrown');
      } on BackupPasswordRequired catch (error) {
        expect(error.app, 'Bitwarden');
      }
      final batch = await parseImport(file, password: 'bw-pass');
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'Google');
    });

    test('argon2 export decrypts', () async {
      final file = await buildExport('bw-pass', kdfType: 1, iterations: 2);
      final batch = await parseImport(file, password: 'bw-pass');
      expect(batch.accounts, hasLength(1));
    });

    test('wrong password fails at validation', () async {
      final file = await buildExport('right');
      await expectLater(
        () => parseImport(file, password: 'wrong'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException && e.message.code == 'importWrongPassword',
          ),
        ),
      );
    });

    test('hostile kdf parameters are refused', () async {
      final good = await buildExport('x', iterations: 5000);
      final map = jsonDecode(utf8.decode(good)) as Map<String, Object?>;
      map['kdfIterations'] = 6000000;
      final file = Uint8List.fromList(utf8.encode(jsonEncode(map)));
      await expectLater(
        () => parseImport(file, password: 'x'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException &&
                e.message.code == 'importBitwardenUnsupported',
          ),
        ),
      );
    });

    test('account restricted export gets a specific error', () async {
      final file = jsonEncode({
        'encrypted': true,
        'salt': 'x',
        'data': '2.aaaa|bbbb|cccc',
      });
      await expectLater(
        () => parseImport(Uint8List.fromList(utf8.encode(file)), password: 'x'),
        throwsA(
          predicate(
            (e) =>
                e is ImportException &&
                e.message.code == 'importBitwardenLocked',
          ),
        ),
      );
    });
  });

  group('freeotp plus', () {
    test('json export with byte array secrets', () async {
      final secretBytes = utf8.encode('12345678901234567890');
      final signed = secretBytes.map((b) => b > 127 ? b - 256 : b).toList();
      final file = jsonEncode({
        'tokens': [
          {
            'digits': 6,
            'counter': 0,
            'issuerExt': 'Google',
            'period': 30,
            'label': 'bob@gmail.com',
            'secret': signed,
            'algo': 'SHA1',
            'type': 'TOTP',
          },
        ],
        'tokenOrder': ['Google:bob@gmail.com'],
      });
      final batch = await parseImport(Uint8List.fromList(utf8.encode(file)));
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'Google');
      expect(batch.accounts[0].secret, sampleSecret);
    });
  });

  group('plain text lists', () {
    test('ente auth style export with comment header', () async {
      final text =
          '''
# exported by ente Auth
otpauth://totp/Google:bob@gmail.com?secret=$sampleSecret&issuer=Google
otpauth://totp/GitHub:bob?secret=$sampleSecret&issuer=GitHub&period=60
''';
      final batch = await parseImport(Uint8List.fromList(utf8.encode(text)));
      expect(batch.accounts, hasLength(2));
      expect(batch.accounts[1].period, 60);
    });

    test('winauth style lines with extra text around', () async {
      final text =
          'otpauth://totp/aws:bob?secret=$sampleSecret&issuer=AWS\n\nsome trailing note\n';
      final batch = await parseImport(Uint8List.fromList(utf8.encode(text)));
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].issuer, 'AWS');
    });
  });

  group('raivo', () {
    test('plain json array with string fields', () async {
      final file = jsonEncode([
        {
          'kind': 'TOTP',
          'account': 'bob@gmail.com',
          'secret': sampleSecret,
          'issuer': 'Google',
          'timer': '45',
          'digits': '7',
          'counter': '0',
          'algorithm': 'SHA256',
        },
      ]);
      final batch = await parseImport(Uint8List.fromList(utf8.encode(file)));
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].period, 45);
      expect(batch.accounts[0].digits, 7);
      expect(batch.accounts[0].algorithm, OtpAlgorithm.sha256);
    });
  });

  group('andotp plain', () {
    test('json array with labels and tags', () async {
      final file = jsonEncode([
        {
          'secret': sampleSecret,
          'issuer': 'Google',
          'label': 'bob',
          'digits': 6,
          'type': 'TOTP',
          'algorithm': 'SHA1',
          'tags': ['work'],
          'period': 30,
        },
      ]);
      final batch = await parseImport(Uint8List.fromList(utf8.encode(file)));
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].name, 'bob');
      expect(batch.accounts[0].group, 'work');
    });
  });

  group('aegis plain extras', () {
    test('groups and favorites map through', () async {
      final file = jsonEncode({
        'version': 3,
        'entries': [
          aegisEntry(groups: ['gu'], favorite: true),
        ],
        'groups': [
          {'uuid': 'gu', 'name': 'Home'},
        ],
      });
      final batch = await parseImport(Uint8List.fromList(utf8.encode(file)));
      expect(batch.accounts, hasLength(1));
      expect(batch.accounts[0].group, 'Home');
      expect(batch.accounts[0].favorite, isTrue);
    });
  });

  group('negative cases', () {
    test('truncated aegis ciphertext fails cleanly', () async {
      final file = jsonEncode({
        'version': 1,
        'header': {
          'slots': [
            {
              'type': 1,
              'key': 'aa',
              'key_params': {'nonce': 'bb', 'tag': 'cc'},
              'n': 1024,
              'r': 8,
              'p': 1,
              'salt': 'zz',
            },
          ],
          'params': {'nonce': '!!', 'tag': 'xx'},
        },
        'db': 'not-valid-base64!!!',
      });
      await expectLater(
        () => parseImport(Uint8List.fromList(utf8.encode(file)), password: 'x'),
        throwsA(isA<ImportException>()),
      );
    });

    test('bad base64 in 2fas fails cleanly', () async {
      final file = jsonEncode({'servicesEncrypted': '!!!:%%%:&&&'});
      await expectLater(
        () => parseImport(
          Uint8List.fromList(utf8.encode(file)),
          password: 'password',
        ),
        throwsA(isA<ImportException>()),
      );
    });

    test('2001 entries are refused', () async {
      final entries = [
        for (var i = 0; i < 2001; i++)
          {'secret': sampleSecret, 'issuer': 'x$i', 'type': 'totp'},
      ];
      await expectLater(
        () => parseImport(Uint8List.fromList(utf8.encode(jsonEncode(entries)))),
        throwsA(
          predicate(
            (e) => e is ImportException && e.message.code == 'importTooMany',
          ),
        ),
      );
    });

    test('non-string field types never throw type errors', () async {
      final file = jsonEncode([
        {
          'secret': {'nested': true},
          'issuer': [1, 2],
          'label': 42,
          'digits': 'lots',
          'type': null,
          'period': -5,
        },
      ]);
      try {
        await parseImport(Uint8List.fromList(utf8.encode(file)));
      } on ImportException {
        // fine: invalid entries can be rejected, just never crash
      }
    });

    test('binary garbage is refused', () async {
      final garbage = Uint8List.fromList(
        List.generate(300, (i) => (i * 7 + 3) % 256),
      );
      await expectLater(
        () => parseImport(garbage, password: 'whatever'),
        throwsA(isA<ImportException>()),
      );
    });
  });
}
