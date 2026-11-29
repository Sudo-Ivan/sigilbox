import 'dart:typed_data';

abstract class VaultFile {
  Future<bool> exists();
  Future<Uint8List?> read();
  Future<void> write(Uint8List bytes);
  Future<void> delete();
}
