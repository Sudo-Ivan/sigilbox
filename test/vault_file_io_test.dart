import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/services/byte_writer_io.dart';
import 'package:sigilbox/services/vault_file_io.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('vaulttest');
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  String mode(String path) =>
      (FileStat.statSync(path).mode & 0xfff).toRadixString(8);

  test('write then read round trips with private permissions', () async {
    final file = IoVaultFile(directory: dir.path);
    expect(await file.exists(), isFalse);
    expect(await file.read(), isNull);
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    await file.write(bytes);
    expect(await file.exists(), isTrue);
    expect(await file.read(), bytes);
    if (!Platform.isWindows) {
      expect(mode('${dir.path}/vault.sgx'), '600');
      expect(mode(dir.path), '700');
    }
  });

  test('a missing vault is restored from the backup copy', () async {
    final file = IoVaultFile(directory: dir.path);
    final first = Uint8List.fromList([9, 9, 9]);
    await file.write(first);
    // simulate an interrupted write: main file gone, .bak still there
    final main = File('${dir.path}/vault.sgx');
    final bak = File('${dir.path}/vault.sgx.bak');
    await main.rename(bak.path);
    expect(await main.exists(), isFalse);
    expect(await file.exists(), isTrue);
    expect(await File('${dir.path}/vault.sgx').readAsBytes(), first);
  });

  test('delete removes the vault and every sibling artifact', () async {
    final file = IoVaultFile(directory: dir.path);
    await file.write(Uint8List.fromList([1]));
    await File('${dir.path}/vault.sgx.tmp').writeAsBytes([2]);
    await File('${dir.path}/vault.sgx.bak').writeAsBytes([3]);
    await file.delete();
    expect(await file.exists(), isFalse);
    expect(await File('${dir.path}/vault.sgx.tmp').exists(), isFalse);
    expect(await File('${dir.path}/vault.sgx.bak').exists(), isFalse);
  });

  test('a rewrite keeps working after many cycles', () async {
    final file = IoVaultFile(directory: dir.path);
    for (var i = 0; i < 5; i++) {
      await file.write(Uint8List.fromList([i]));
      expect(await file.read(), [i]);
    }
    // no leftover artifacts after a clean write
    expect(await File('${dir.path}/vault.sgx.bak').exists(), isFalse);
    expect(await File('${dir.path}/vault.sgx.tmp').exists(), isFalse);
  });

  test('byte writer creates parents and writes privately', () async {
    final path = '${dir.path}/nested/deep/out.bin';
    await writeBytesAtPath(path, Uint8List.fromList([7, 7]));
    expect(await File(path).readAsBytes(), [7, 7]);
    if (!Platform.isWindows) {
      expect(mode(path), '600');
    }
  });

  test('byte writer refuses url like paths', () async {
    await writeBytesAtPath('https://example.com/x', Uint8List(0));
    expect(await File('https:/example.com/x').exists(), isFalse);
  });
}
