import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:sigilbox/services/file_mode.dart';
import 'package:sigilbox/services/vault_backend.dart';

VaultFile createVaultFile() => IoVaultFile();

class IoVaultFile implements VaultFile {
  Future<File> _target() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}vault.sgx');
  }

  @override
  Future<bool> exists() async => (await _target()).exists();

  @override
  Future<Uint8List?> read() async {
    final file = await _target();
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> write(Uint8List bytes) async {
    final file = await _target();
    await file.parent.create(recursive: true);
    await chmodPrivateDir(file.parent.path);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await chmodPrivateFile(tmp.path);
    try {
      await tmp.rename(file.path);
    } catch (_) {
      if (await file.exists()) await file.delete();
      await tmp.rename(file.path);
    }
  }

  @override
  Future<void> delete() async {
    final file = await _target();
    if (await file.exists()) await file.delete();
    final tmp = File('${file.path}.tmp');
    if (await tmp.exists()) await tmp.delete();
  }
}
