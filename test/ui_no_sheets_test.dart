import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const allowlist = <String>{};

const tokens = [
  'showModalBottomSheet',
  'showBottomSheet',
  'BottomSheet(',
  'DraggableScrollableSheet',
];

void main() {
  test('no bottom sheets outside the allowlist', () {
    final offenders = <String>{};
    final dir = Directory('lib');
    for (final file in dir.listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      if (tokens.any(text.contains)) offenders.add(file.path);
    }
    expect(
      offenders.difference(allowlist),
      isEmpty,
      reason: 'new files using bottom sheets must be redesigned, not added',
    );
    expect(
      allowlist.difference(offenders),
      isEmpty,
      reason: 'these files no longer use sheets, shrink the allowlist',
    );
  });
}
