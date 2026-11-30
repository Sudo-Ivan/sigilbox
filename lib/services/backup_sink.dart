import 'dart:typed_data';

import 'backup_sink_stub.dart'
    if (dart.library.io) 'backup_sink_io.dart'
    as backend;

enum BackupErrorKind {
  folderMissing,
  permissionLost,
  writeFailed,
  verifyFailed,
}

class BackupException implements Exception {
  const BackupException(this.kind, [this.detail = '']);

  final BackupErrorKind kind;
  final String detail;

  @override
  String toString() => 'BackupException($kind)';
}

class BackupEntry {
  const BackupEntry({required this.name, required this.ref, this.size = 0});

  final String name;
  final String ref;
  final int size;
}

class PickedFolder {
  const PickedFolder({required this.ref, required this.displayName});

  final String ref;
  final String displayName;
}

abstract class BackupSink {
  /// true when this platform can write backups to a user-chosen folder.
  bool get supported;

  /// opens the platform folder picker, or null when cancelled. a validation
  /// error (for example a folder outside the sandbox allow-list) is thrown
  /// as a BackupException.
  Future<PickedFolder?> pickFolder();

  Future<void> write(String folder, String fileName, Uint8List bytes);
  Future<Uint8List> read(String folder, BackupEntry entry);
  Future<List<BackupEntry>> list(String folder);
  Future<void> delete(String folder, BackupEntry entry);

  /// throws BackupException(permissionLost) or (folderMissing) when the
  /// folder can no longer be written.
  Future<void> check(String folder);
}

BackupSink openBackupSink() => backend.openBackupSink();
