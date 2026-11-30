import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Scans lib/ui and lib/state for plain English string literals in
/// user-facing positions. New violations fail the test. Files that are
/// not extracted yet are listed here and G2 must empty this list.
const notYetExtracted = <String>{};

/// Brand names, technical tokens, and strings never shown to users.
const allowlist = {
  'Sigilbox',
  'Steam',
  'Steam Guard',
  'YubiKey',
  'Inter',
  'ERASE',
  'EXPORT',
  'WIPE',
  'OK',
  'HOTP',
  'TOTP',
};

final userFacing = RegExp(
  r'(Text\(|labelText:|hintText:|tooltip:|title:|subtitle:|semanticsLabel:|label:)\s*'
  r"'([A-Z][a-z]+(?:[a-z]+ )+[a-z]+[a-z.!?]*)'",
);

final plainTextCtor = RegExp(r"Text\(\s*'([A-Z][a-z][a-zA-Z ]{6,})'");

/// Interpolated or lowercase-starting literals in the positions the narrow
/// patterns above miss: dialog bodies, confirm labels, content, messages,
/// hints, snack bars, and Text() with an interpolated sentence.
final widened = RegExp(
  r"(?:body:|confirm:|content:|message:|hint:|labelText:|hintText:|title:|subtitle:)\s*"
  r"'((?:[^'\\]|\\.)*?[a-z](?:[^'\\]|\\.){10,})'",
);

final interpolatedText = RegExp(r"Text\(\s*'([^']*\\\$[^']*)'");

void main() {
  test('no unextracted English strings in user-facing positions', () {
    final violations = <String>[];
    for (final dir in ['lib/ui', 'lib/state']) {
      for (final entity in Directory(dir).listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        if (notYetExtracted.contains(entity.path)) continue;
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trim().startsWith('//')) continue;
          for (final match in plainTextCtor.allMatches(line)) {
            final text = match.group(1)!;
            if (allowlist.contains(text)) continue;
            if (!text.contains(' ')) continue;
            violations.add('${entity.path}:${i + 1}: Text(\'$text\')');
          }
          for (final match in userFacing.allMatches(line)) {
            final text = match.group(2)!;
            if (allowlist.contains(text)) continue;
            violations.add('${entity.path}:${i + 1}: \'$text\'');
          }
          for (final match in widened.allMatches(line)) {
            var text = match.group(1)!;
            if (!text.contains(' ')) continue;
            if (text.contains(r'$')) {
              final stripped = text.replaceAll(
                RegExp(r'\$\{[^}]*\}|\$[a-zA-Z_]+'),
                '',
              );
              if (!stripped.contains(RegExp(r'[a-z] [a-z]'))) continue;
            }
            if (allowlist.contains(text)) continue;
            if (RegExp(r'[a-z0-9_-]+\.(arb|json|png|ttf|xml|txt|dart)')
                .hasMatch(text)) {
              continue;
            }
            if (text.startsWith('host:port')) continue;
            violations.add('${entity.path}:${i + 1}: \'$text\'');
          }
          for (final match in interpolatedText.allMatches(line)) {
            final text = match.group(1)!;
            final stripped = text.replaceAll(
              RegExp(r'\$\{[^}]*\}|\$[a-zA-Z_]+'),
              '',
            );
            if (!stripped.contains(RegExp(r'[A-Za-z] [a-z]'))) continue;
            violations.add(
              '${entity.path}:${i + 1}: Text(interpolated) \'$text\'',
            );
          }
        }
      }
    }
    expect(
      violations,
      isEmpty,
      reason: 'unextracted English strings:\n${violations.join('\n')}',
    );
  });
}
