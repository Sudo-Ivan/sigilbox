import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/import/scrypt.dart';

void main() {
  test('scrypt RFC 7914 empty vector', () async {
    final key = await scryptKeySync(
      password: '',
      salt: Uint8List(0),
      n: 16,
      r: 1,
      p: 1,
      length: 64,
    );
    expect(
      key.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
      '77d6576238657b203b19ca42c18a0497f16b4844e3074ae8dfdffa3fede21442fcd0069ded0948f8326a753a0fc81f17e8d3e0fb2e0d3628cf35e20c38d18906',
    );
  });
  test('scrypt RFC 7914 password/NaCl vector', () async {
    final key = await scryptKeySync(
      password: 'password',
      salt: Uint8List.fromList(utf8.encode('NaCl')),
      n: 1024,
      r: 8,
      p: 16,
      length: 64,
    );
    expect(
      key.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
      'fdbabe1c9d3472007856e7190d01e9fe7c6ad7cbc8237830e77376634b3731622eaf30d92e22a3886ff109279d9830dac727afb94a83ee6d8360cbdfa2cc0640',
    );
  });
}
