import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Scans lib/ui and lib/state for plain English string literals in
/// user-facing positions. New violations fail the test. Files that are
/// not extracted yet are listed here and G2 must empty this list.
const notYetExtracted = {
  'lib/ui/sync_screen.dart',
  'lib/ui/bridge_screen.dart',
  'lib/ui/bridge_prompts.dart',
  'lib/ui/bridge_prompt.dart',
  'lib/ui/steam_flow_screen.dart',
  'lib/ui/steam_confirm_screen.dart',
  'lib/ui/steam_qr_screen.dart',
  'lib/ui/disguise.dart',
  // group 4 (non-UI strings) is not done yet
  'lib/state/vault_controller.dart',
};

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
