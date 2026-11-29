import 'dart:typed_data';

const yubicoVendorId = 0x1050;
const hmacSlot1 = 0x30;
const hmacSlot2 = 0x38;
const frameSize = 70;
const featureReportSize = 8;
const slotWriteFlag = 0x80;
const responsePendingFlag = 0x40;
const responseTouchFlag = 0x20;
const sequenceMask = 0x1f;
const crcResidual = 0xf0b8;

int slotCommand(int slot) {
  if (slot == 1) return hmacSlot1;
  if (slot == 2) return hmacSlot2;
  throw ArgumentError('slot');
}

int yubicoCrc16(List<int> bytes) {
  var crc = 0xffff;
  for (final byte in bytes) {
    var value = byte & 0xff;
    crc = ((crc >> 4) ^ _crcTable[(crc ^ value) & 0x0f]) & 0xffff;
    value >>= 4;
    crc = ((crc >> 4) ^ _crcTable[(crc ^ value) & 0x0f]) & 0xffff;
  }
  return crc;
}

bool crcResidualMatches(List<int> bytes) => yubicoCrc16(bytes) == crcResidual;

Uint8List challengeFrame(Uint8List challenge, int slot) {
  if (challenge.isEmpty || challenge.length > 64) {
    throw ArgumentError('challenge');
  }
  final frame = Uint8List(frameSize);
  frame.setAll(0, challenge);
  frame[64] = slotCommand(slot);
  final crc = yubicoCrc16(frame.sublist(0, 64));
  frame[65] = crc & 0xff;
  frame[66] = (crc >> 8) & 0xff;
  return frame;
}

List<Uint8List> featureReports(Uint8List frame) {
  if (frame.length != frameSize) throw ArgumentError('frame');
  final reports = <Uint8List>[];
  for (var seq = 0; seq < 10; seq++) {
    final start = seq * 7;
    final chunk = frame.sublist(start, start + 7);
    final keep = seq == 0 || seq == 9 || chunk.any((byte) => byte != 0);
    if (!keep) continue;
    final report = Uint8List(featureReportSize);
    report.setAll(0, chunk);
    report[7] = slotWriteFlag | seq;
    reports.add(report);
  }
  return reports;
}

class HidRead {
  const HidRead(this.status);

  final int status;

  bool get waitingForTouch => (status & responseTouchFlag) != 0;

  int? get responseSequence {
    if ((status & responsePendingFlag) == 0) return null;
    return status & sequenceMask;
  }
}

Uint8List? assembleHmac(List<Uint8List> reports) {
  final out = Uint8List(22);
  var filled = 0;
  var expect = 0;
  for (final report in reports) {
    if (report.length != featureReportSize) return null;
    final read = HidRead(report[7]);
    if (read.waitingForTouch) continue;
    final seq = read.responseSequence;
    if (seq == null || seq != expect) continue;
    final take = expect == 2 ? 6 : 7;
    out.setAll(filled, report.sublist(0, take));
    filled += take;
    expect += 1;
    if (expect == 3) break;
  }
  if (filled != 20 && filled != 22) return null;
  final body = filled == 22 ? out : out.sublist(0, 20);
  if (filled == 22 && !crcResidualMatches(body)) return null;
  return Uint8List.fromList(body.sublist(0, 20));
}

const _crcTable = <int>[
  0x0000,
  0x1081,
  0x2102,
  0x3183,
  0x4204,
  0x5285,
  0x6306,
  0x7387,
  0x8408,
  0x9489,
  0xa50a,
  0xb58b,
  0xc60c,
  0xd68d,
  0xe70e,
  0xf78f,
];
