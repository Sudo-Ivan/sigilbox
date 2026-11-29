import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:sigilbox/services/file_mode.dart';
import 'package:sigilbox/services/vault_backend.dart';

VaultFile createVaultFile() => IoVaultFile();

class IoVaultFile implements VaultFile {
  // ignore: prefer_initializing_formals, public parameter name is clearer
  IoVaultFile({String? directory}) : _directory = directory;

  final String? _directory;

  Future<File> _target() async {
    final path = _directory ?? (await getApplicationSupportDirectory()).path;
    return File('$path${Platform.pathSeparator}vault.sgx');
  }

  Future<void> _restoreBackup(File file) async {
    final bak = File('${file.path}.bak');
    if (!await file.exists() && await bak.exists()) {
      try {
        await bak.rename(file.path);
      } catch (_) {
        // best effort: a failed restore leaves the .bak in place
      }
    }
  }

  @override
  Future<bool> exists() async {
    final file = await _target();
    await _restoreBackup(file);
    return file.exists();
  }

  @override
  Future<Uint8List?> read() async {
    final file = await _target();
    await _restoreBackup(file);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> write(Uint8List bytes) async {
    final file = await _target();
    await file.parent.create(recursive: true);
    await chmodPrivateDir(file.parent.path);
    final tmp = File('${file.path}.tmp');
    final bak = File('${file.path}.bak');
    await tmp.writeAsBytes(bytes, flush: true);
    await chmodPrivateFile(tmp.path);
    final hadOriginal = await file.exists();
    if (hadOriginal) {
      try {
        await file.rename(bak.path);
      } catch (_) {
        // could not preserve the old copy: keep it in place and try a
        // direct replace rather than deleting it first
        try {
          await tmp.rename(file.path);
        } catch (_) {
          if (await tmp.exists()) await tmp.delete();
        }
        return;
      }
    }
    try {
      await tmp.rename(file.path);
    } catch (_) {
      if (hadOriginal && await bak.exists() && !await file.exists()) {
        try {
          await bak.rename(file.path);
        } catch (_) {
          // original stays as .bak, read() will restore it next time
        }
      }
      if (await tmp.exists()) await tmp.delete();
      rethrow;
    }
    if (await bak.exists()) {
      try {
        await bak.delete();
      } catch (_) {
        // a stale .bak only matters if the vault goes missing
      }
    }
  }

  @override
  Future<void> delete() async {
    final file = await _target();
    if (await file.exists()) await file.delete();
    final tmp = File('${file.path}.tmp');
    if (await tmp.exists()) await tmp.delete();
    final bak = File('${file.path}.bak');
    if (await bak.exists()) await bak.delete();
  }
}
