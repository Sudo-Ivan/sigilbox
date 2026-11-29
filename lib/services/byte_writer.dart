import 'dart:typed_data';

import 'package:sigilbox/services/byte_writer_stub.dart'
    if (dart.library.io) 'package:sigilbox/services/byte_writer_io.dart'
    as writer;

Future<void> writeBytesAtPath(String path, Uint8List bytes) {
  return writer.writeBytesAtPath(path, bytes);
}
