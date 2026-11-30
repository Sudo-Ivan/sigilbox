import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/import/importers.dart';

void main() {
  Object? randomJson(Random rng, int depth) {
    if (depth <= 0) {
      return switch (rng.nextInt(6)) {
        0 => null,
        1 => rng.nextBool(),
        2 => rng.nextInt(1 << 31) * rng.nextInt(512),
        3 => rng.nextDouble() * 1000,
        4 => 'x' * rng.nextInt(40),
        _ => '',
      };
    }
    return switch (rng.nextInt(8)) {
      0 => null,
      1 => rng.nextBool(),
      2 => rng.nextInt(1 << 31) * rng.nextInt(512) - (1 << 30),
      3 => rng.nextDouble() - 0.5,
      4 => String.fromCharCodes(
        List.generate(rng.nextInt(30), (_) => rng.nextInt(0x3000) + 1),
      ),
      5 => List.generate(rng.nextInt(6), (_) => randomJson(rng, depth - 1)),
      6 => {
        for (var i = 0; i < rng.nextInt(6); i++)
          'k$i${rng.nextInt(100)}': randomJson(rng, depth - 1),
      },
      _ => base64Encode(
        List.generate(rng.nextInt(30), (_) => rng.nextInt(256)),
      ),
    };
  }

  test('random json structures only ever throw ImportException', () async {
    final rng = Random(42);
    for (var round = 0; round < 300; round++) {
      final doc = randomJson(rng, 3);
      final bytes = utf8.encode(jsonEncode(doc));
      try {
        await parseImport(Uint8List.fromList(bytes));
      } on ImportException {
        // expected path
      } on BackupPasswordRequired {
        // expected path
      } catch (e) {
        fail('round $round threw $e (${e.runtimeType}) for $doc');
      }
    }
  });

  test('random binary garbage only ever throws ImportException', () async {
    final rng = Random(7);
    for (var round = 0; round < 200; round++) {
      final bytes = Uint8List.fromList(
        List.generate(rng.nextInt(300), (_) => rng.nextInt(256)),
      );
      try {
        await parseImport(bytes);
      } on ImportException {
        // expected path
      } on BackupPasswordRequired {
        // expected path
      } catch (e) {
        fail('round $round threw $e (${e.runtimeType})');
      }
    }
  });

  test('truncated json and empty input fail cleanly', () async {
    await expectLater(
      parseImport(Uint8List(0)),
      throwsA(isA<ImportException>()),
    );
    await expectLater(
      parseImport(Uint8List.fromList(utf8.encode('{"accounts": ['))),
      throwsA(isA<ImportException>()),
    );
  });

  test('hostile shapes that look almost right fail cleanly', () async {
    final shapes = <Object?>[
      {'accounts': 'not a list'},
      {
        'accounts': [null, 42, 'x', []],
      },
      {
        'accounts': [
          {'secret': null},
        ],
      },
      {
        'db': {'entries': 'nope'},
      },
      {
        'services': {'a': 1},
      },
      {
        'items': [
          {
            'login': {'totp': 42},
          },
        ],
      },
      {
        'accounts': List.filled(2000, {'secret': 'AAAA'}),
      },
    ];
    for (final shape in shapes) {
      try {
        await parseImport(Uint8List.fromList(utf8.encode(jsonEncode(shape))));
      } on ImportException {
        // fine
      } on BackupPasswordRequired {
        // fine
      } catch (e) {
        fail('$shape threw $e (${e.runtimeType})');
      }
    }
  });
}
