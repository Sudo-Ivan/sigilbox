import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:sigilbox/crypto/yubikey_frame.dart';

Future<List<int>> linuxHardwareHmac(List<int> challenge, int slot) async {
  final path = _yubicoHidraw();
  if (path == null) {
    throw StateError('No hardware key was found');
  }
  final frame = challengeFrame(Uint8List.fromList(challenge), slot);
  final fd = _libcOpen(path);
  if (fd < 0) {
    throw StateError('The hardware key could not be opened');
  }
  try {
    await _send(fd, _dummyReport());
    for (final report in featureReports(frame)) {
      await _send(fd, report);
      if ((report[7] & sequenceMask) != 9) {
        await _waitWriteClear(fd);
      }
    }
    final reads = <Uint8List>[];
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (DateTime.now().isBefore(deadline)) {
      final report = Uint8List(featureReportSize);
      if (_ioctl(fd, _getFeature(featureReportSize), report) < 0) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
        continue;
      }
      reads.add(Uint8List.fromList(report));
      final mac = assembleHmac(reads);
      if (mac != null) return mac;
      final pause = HidRead(report[7]).waitingForTouch ? 80 : 20;
      await Future<void>.delayed(Duration(milliseconds: pause));
    }
    throw StateError('The hardware key did not answer');
  } finally {
    _libcClose(fd);
  }
}

bool hidUeventIsYubico(String uevent) {
  for (final line in uevent.split('\n')) {
    if (!line.startsWith('HID_ID=')) continue;
    final fields = line.substring('HID_ID='.length).trim().split(':');
    if (fields.length < 3) continue;
    if (int.tryParse(fields[1], radix: 16) == 0x1050) return true;
  }
  return false;
}

String? _yubicoHidraw() {
  final root = Directory('/sys/class/hidraw');
  if (!root.existsSync()) return null;
  for (final entry in root.listSync()) {
    final uevent = File('${entry.path}/device/uevent');
    if (!uevent.existsSync()) continue;
    if (!hidUeventIsYubico(uevent.readAsStringSync())) continue;
    return '/dev/${entry.uri.pathSegments.last}';
  }
  return null;
}

Future<void> _send(int fd, Uint8List report) async {
  if (_ioctl(fd, _setFeature(report.length), report) < 0) {
    throw StateError('The hardware key rejected the challenge');
  }
}

Uint8List _dummyReport() {
  final report = Uint8List(featureReportSize);
  report[7] = 0x8f;
  return report;
}

Future<void> _waitWriteClear(int fd) async {
  final deadline = DateTime.now().add(const Duration(milliseconds: 800));
  final report = Uint8List(featureReportSize);
  while (DateTime.now().isBefore(deadline)) {
    if (_ioctl(fd, _getFeature(featureReportSize), report) >= 0 &&
        (report[7] & slotWriteFlag) == 0) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 15));
  }
}

int _setFeature(int length) => _ioc(3, 0x48, 0x06, length);

int _getFeature(int length) => _ioc(3, 0x48, 0x07, length);

int _ioc(int dir, int type, int nr, int size) {
  return (dir << 30) | (size << 16) | (type << 8) | nr;
}

final DynamicLibrary _libc = DynamicLibrary.open('libc.so.6');

final int Function(Pointer<Uint8>, int) _open = _libc
    .lookup<NativeFunction<Int32 Function(Pointer<Uint8>, Int32)>>('open')
    .asFunction();

final int Function(int) _close = _libc
    .lookup<NativeFunction<Int32 Function(Int32)>>('close')
    .asFunction();

final int Function(int, int, Pointer<Uint8>) _ioctlNative = _libc
    .lookup<NativeFunction<Int32 Function(Int32, Uint64, Pointer<Uint8>)>>(
      'ioctl',
    )
    .asFunction();

final Pointer<Uint8> Function(int) _malloc = _libc
    .lookup<NativeFunction<Pointer<Uint8> Function(IntPtr)>>('malloc')
    .asFunction();

final void Function(Pointer<Uint8>) _free = _libc
    .lookup<NativeFunction<Void Function(Pointer<Uint8>)>>('free')
    .asFunction();

Pointer<Uint8> _bytes(List<int> data, {int extra = 0}) {
  final buffer = _malloc(data.length + extra);
  if (buffer == nullptr) {
    throw StateError('The hardware key could not be opened');
  }
  final view = buffer.asTypedList(data.length + extra);
  view.setAll(0, data);
  for (var index = data.length; index < view.length; index++) {
    view[index] = 0;
  }
  return buffer;
}

int _libcOpen(String path) {
  final buffer = _bytes(utf8.encode(path), extra: 1);
  try {
    return _open(buffer, 2);
  } finally {
    _free(buffer);
  }
}

void _libcClose(int fd) => _close(fd);

int _ioctl(int fd, int request, Uint8List data) {
  final buffer = _bytes(data);
  try {
    final result = _ioctlNative(fd, request, buffer);
    if (result >= 0) {
      data.setAll(0, buffer.asTypedList(data.length));
    }
    return result;
  } finally {
    _free(buffer);
  }
}
