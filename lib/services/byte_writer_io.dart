import 'dart:io';
import 'dart:typed_data';

import 'package:sigilbox/services/file_mode.dart';

Future<void> writeBytesAtPath(String path, Uint8List bytes) async {
  if (path.contains('://')) return;
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes, flush: true);
  await chmodPrivateFile(path);
}
