import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/bridge_vectors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const encoder = JsonEncoder.withIndent('  ');

  test('bridge vectors match the committed file', () async {
    final vectors = await generateBridgeVectors();
    final text = '${encoder.convert(vectors)}\n';
    final file = File('extension/test/vectors/handshake.json');
    if (const bool.fromEnvironment('WRITE_VECTORS') ||
        Platform.environment['WRITE_VECTORS'] == '1') {
      await file.parent.create(recursive: true);
      await file.writeAsString(text);
    }
    expect(
      file.existsSync(),
      isTrue,
      reason: 'run with WRITE_VECTORS=1 to generate the vectors file',
    );
    expect(
      await file.readAsString(),
      text,
      reason:
          'the committed vectors drifted from the Dart channel code; refresh '
          'with WRITE_VECTORS=1 flutter test test/bridge_vectors_test.dart',
    );
  });

  test('vectors carry both modes and the negative case', () async {
    final vectors = await generateBridgeVectors();
    for (final mode in ['pinned', 'pairing']) {
      final scenario = vectors[mode] as Map<String, Object?>;
      expect(scenario['transcript'], hasLength(64));
      expect(scenario['keyI2R'], hasLength(64));
      expect(scenario['keyR2I'], hasLength(64));
      expect(scenario['keyI2R'], isNot(scenario['keyR2I']));
      final dataI = scenario['dataI2R'] as List;
      final dataR = scenario['dataR2I'] as List;
      expect(dataI, hasLength(2));
      expect(dataR, hasLength(2));
    }
    final pairing = vectors['pairing'] as Map<String, Object?>;
    expect(pairing['confirmation'], matches(r'^[0-9]{4}$'));
    final code = vectors['pairingCode'] as Map<String, Object?>;
    expect(code['words'], hasLength(6));
    expect(code['roomId'], hasLength(32));
  });
}
