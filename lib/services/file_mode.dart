import 'dart:io';

Future<void> chmodPrivateFile(String path) async {
  if (Platform.isWindows) return;
  try {
    await Process.run('chmod', ['600', path]);
  } catch (_) {}
}

Future<void> chmodPrivateDir(String path) async {
  if (Platform.isWindows) return;
  try {
    await Process.run('chmod', ['700', path]);
  } catch (_) {}
}
