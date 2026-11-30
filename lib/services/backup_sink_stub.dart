import 'dart:typed_data';

import 'backup_sink.dart';

class StubBackupSink extends BackupSink {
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

BackupSink openBackupSink() => StubBackupSink();
