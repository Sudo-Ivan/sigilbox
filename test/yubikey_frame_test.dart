import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/yubikey_frame.dart';

void main() {
  test('challenge frame carries slot 2 and a matching crc', () {
    final challenge = Uint8List(64);
    challenge[0] = 0x11;
    challenge[63] = 0x22;
    final frame = challengeFrame(challenge, 2);
    expect(frame.length, frameSize);
    expect(frame[0], 0x11);
    expect(frame[63], 0x22);
    expect(frame[64], hmacSlot2);
    final crc = yubicoCrc16(frame.sublist(0, 64));
    expect(frame[65], crc & 0xff);
    expect(frame[66], (crc >> 8) & 0xff);
  });

  test('feature reports cover the frame and the response assembles', () {
    final frame = challengeFrame(Uint8List.fromList([1, 2, 3, 4]), 1);
    final reports = featureReports(frame);
    expect(reports.first[7] & sequenceMask, 0);
    expect(reports.last[7] & slotWriteFlag, slotWriteFlag);
    final mac = Uint8List.fromList(
      List<int>.generate(20, (index) => index + 3),
    );
    final stored = yubicoCrc16(mac) ^ 0xffff;
    final response = Uint8List(22);
    response.setAll(0, mac);
    response[20] = stored & 0xff;
    response[21] = (stored >> 8) & 0xff;
    expect(crcResidualMatches(response), isTrue);
    final reads = <Uint8List>[
      _chunk(response.sublist(0, 7), 0),
      _chunk(response.sublist(7, 14), 1),
      _chunk(response.sublist(14, 20), 2),
    ];
    expect(assembleHmac(reads), mac);
  });
}

Uint8List _chunk(List<int> bytes, int sequence) {
  final report = Uint8List(featureReportSize);
  report.setAll(0, bytes);
  report[7] = responsePendingFlag | sequence;
  return report;
}
