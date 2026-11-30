import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/services/clipboard_guard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String? clipboard;
  final log = <String>[];

  setUp(() {
    clipboard = null;
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
            log.add('set:${clipboard == '' ? 'empty' : 'value'}');
            return null;
          }
          if (call.method == 'Clipboard.getData') {
            return clipboard == null ? null : {'text': clipboard};
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('clipboard is cleared when it still holds the copied value', () async {
    final guard = ClipboardGuard();
    await guard.copy('123456', const Duration(milliseconds: 50));
    expect(clipboard, '123456');
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(clipboard, '');
    guard.dispose();
  });

  test('clipboard is left alone when the user copied something else', () async {
    final guard = ClipboardGuard();
    await guard.copy('123456', const Duration(milliseconds: 50));
    // the user copies their own text over ours before the timer fires
    clipboard = 'user text';
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(clipboard, 'user text');
    guard.dispose();
  });

  test('a new copy cancels the pending clear of the old value', () async {
    final guard = ClipboardGuard();
    await guard.copy('first', const Duration(milliseconds: 80));
    await Future<void>.delayed(const Duration(milliseconds: 40));
    await guard.copy('second', const Duration(milliseconds: 200));
    // at 80+ ms the first timer would fire: it must not wipe 'second'
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(clipboard, 'second');
    guard.dispose();
  });

  test('no timer means the clipboard is never cleared', () async {
    final guard = ClipboardGuard();
    await guard.copy('stays', null);
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(clipboard, 'stays');
    guard.dispose();
  });

  test('dispose cancels a pending clear', () async {
    final guard = ClipboardGuard();
    await guard.copy('123456', const Duration(milliseconds: 50));
    guard.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(clipboard, '123456');
  });
}
