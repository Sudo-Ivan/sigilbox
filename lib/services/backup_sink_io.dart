import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/services/backup_sink.dart';
import 'package:sigilbox/services/file_mode.dart';
import 'package:sigilbox/services/sandbox_status.dart';

BackupSink openBackupSink() {
  if (Platform.isAndroid) return AndroidBackupSink();
  if (Platform.isIOS) return UnsupportedBackupSink();
  return IoBackupSink();
}

class UnsupportedBackupSink extends BackupSink {
  @override
  bool get supported => false;
  @override
  Future<PickedFolder?> pickFolder() async => null;
  @override
  Future<void> write(String folder, String fileName, Uint8List bytes) =>
      throw const BackupException(BackupErrorKind.writeFailed);
  @override
  Future<Uint8List> read(String folder, BackupEntry entry) =>
      throw const BackupException(BackupErrorKind.folderMissing);
  @override
  Future<List<BackupEntry>> list(String folder) async => const [];
  @override
  Future<void> delete(String folder, BackupEntry entry) async {}
  @override
  Future<void> check(String folder) =>
      throw const BackupException(BackupErrorKind.folderMissing);
}

// mirrors the writable user locations in linux/runner/sandbox.cc: the XDG
// user dirs (or the Desktop/Documents/Downloads fallback), /media, /mnt and
// /run/media/<user>. used to refuse folders the sandbox could not write to.
Future<bool> sandboxAllowsFolder(String path) async {
  if (!Platform.isLinux) return true;
  final status = await readSandboxStatus();
  if (status == null || !status.landlock) return true;
  final home = Platform.environment['HOME'] ?? '';
  final user = Platform.environment['USER'] ?? '';
  final roots = <String>['/media', '/mnt'];
  if (user.isNotEmpty) roots.add('/run/media/$user');
  roots.addAll(_xdgUserDirs(home));
  final normalized = path.endsWith('/') ? path : '$path/';
  for (final root in roots) {
    if (root.isEmpty) continue;
    final r = root.endsWith('/') ? root : '$root/';
    if (normalized.startsWith(r) || path == root) return true;
  }
  return false;
}

List<String> _xdgUserDirs(String home) {
  final dirs = <String>[];
  try {
    final config = File('$home/.config/user-dirs.dirs');
    if (config.existsSync()) {
      for (final line in config.readAsLinesSync()) {
        final match = RegExp(r'^XDG_\w+_DIR="?(.+?)"?\s*$').firstMatch(line);
        if (match == null) continue;
        var value = match.group(1)!;
        if (value.startsWith('\$HOME')) value = home + value.substring(5);
        if (value.startsWith('/') && !dirs.contains(value)) dirs.add(value);
      }
    }
  } catch (_) {}
  if (dirs.isEmpty && home.isNotEmpty) {
    for (final leaf in ['Desktop', 'Documents', 'Downloads']) {
      dirs.add('$home/$leaf');
    }
  }
  return dirs;
}

class IoBackupSink extends BackupSink {
  @override
  bool get supported => true;

  @override
  Future<PickedFolder?> pickFolder() async {
    // ignore: deprecated_member_use
    final path = await FilePicker.getDirectoryPath(
      dialogTitle: 'Choose a backup folder',
    );
    if (path == null) return null;
    if (!await sandboxAllowsFolder(path)) {
      throw const BackupException(
        BackupErrorKind.permissionLost,
        'sandboxed-folder',
      );
    }
    final name = path.split(Platform.pathSeparator).last;
    return PickedFolder(ref: path, displayName: name.isEmpty ? path : name);
  }

  Directory _dir(String folder) {
    final dir = Directory(folder);
    if (!dir.existsSync()) {
      throw const BackupException(BackupErrorKind.folderMissing);
    }
    return dir;
  }

  @override
  Future<void> write(String folder, String fileName, Uint8List bytes) async {
    final dir = Directory(folder);
    try {
      if (!dir.existsSync()) await dir.create(recursive: true);
    } catch (_) {
      throw const BackupException(BackupErrorKind.folderMissing);
    }
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    try {
      await file.writeAsBytes(bytes, flush: true);
      await chmodPrivateFile(file.path);
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException(BackupErrorKind.writeFailed);
    }
  }

  @override
  Future<Uint8List> read(String folder, BackupEntry entry) async {
    try {
      return await File(entry.ref).readAsBytes();
    } catch (_) {
      throw const BackupException(BackupErrorKind.folderMissing);
    }
  }

  @override
  Future<List<BackupEntry>> list(String folder) async {
    final dir = _dir(folder);
    try {
      final entries = <BackupEntry>[];
      await for (final item in dir.list()) {
        if (item is! File) continue;
        final name = item.path.split(Platform.pathSeparator).last;
        int size = 0;
        try {
          size = await item.length();
        } catch (_) {}
        entries.add(BackupEntry(name: name, ref: item.path, size: size));
      }
      return entries;
    } catch (_) {
      throw const BackupException(BackupErrorKind.folderMissing);
    }
  }

  @override
  Future<void> delete(String folder, BackupEntry entry) async {
    try {
      await File(entry.ref).delete();
    } catch (_) {}
  }

  @override
  Future<void> check(String folder) async {
    final dir = Directory(folder);
    if (!dir.existsSync()) {
      throw const BackupException(BackupErrorKind.folderMissing);
    }
    if (Platform.isLinux && !await sandboxAllowsFolder(folder)) {
      throw const BackupException(BackupErrorKind.permissionLost);
    }
  }
}

class AndroidBackupSink extends BackupSink {
  static const _channel = MethodChannel('dev.quad4.sigilbox/guard');

  @override
  bool get supported => true;

  BackupException _mapError(Object error) {
    if (error is PlatformException) {
      if (error.code == 'permissionLost') {
        return const BackupException(BackupErrorKind.permissionLost);
      }
      if (error.code == 'folderMissing') {
        return const BackupException(BackupErrorKind.folderMissing);
      }
    }
    return const BackupException(BackupErrorKind.writeFailed);
  }

  @override
  Future<PickedFolder?> pickFolder() async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(
        'pickBackupFolder',
      );
      if (result == null) return null;
      return PickedFolder(
        ref: result['uri']?.toString() ?? '',
        displayName: result['name']?.toString() ?? 'Backup folder',
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String folder, String fileName, Uint8List bytes) async {
    try {
      await _channel.invokeMethod<void>('writeBackup', {
        'treeUri': folder,
        'fileName': fileName,
        'bytes': bytes,
      });
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<Uint8List> read(String folder, BackupEntry entry) async {
    try {
      final bytes = await _channel.invokeMethod<Uint8List>('readBackup', {
        'docUri': entry.ref,
      });
      if (bytes == null) {
        throw const BackupException(BackupErrorKind.folderMissing);
      }
      return bytes;
    } on BackupException {
      rethrow;
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<List<BackupEntry>> list(String folder) async {
    try {
      final result = await _channel.invokeListMethod<Object?>('listBackups', {
        'treeUri': folder,
      });
      if (result == null) return const [];
      return [
        for (final item in result)
          if (item is Map)
            BackupEntry(
              name: item['name']?.toString() ?? '',
              ref: item['uri']?.toString() ?? '',
              size: item['size'] is int ? item['size'] as int : 0,
            ),
      ];
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> delete(String folder, BackupEntry entry) async {
    try {
      await _channel.invokeMethod<void>('deleteBackup', {'docUri': entry.ref});
    } catch (_) {}
  }

  @override
  Future<void> check(String folder) async {
    try {
      final ok = await _channel.invokeMethod<bool>('checkBackupFolder', {
        'treeUri': folder,
      });
      if (ok != true) {
        throw const BackupException(BackupErrorKind.permissionLost);
      }
    } on BackupException {
      rethrow;
    } catch (error) {
      throw _mapError(error);
    }
  }
}
