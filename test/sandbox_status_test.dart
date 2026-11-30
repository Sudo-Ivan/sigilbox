import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/services/sandbox_status.dart';

void main() {
  test('describe renders on and off states plainly', () {
    const on = SandboxStatus(
      landlock: true,
      abi: 5,
      noNewPrivs: true,
      dumpable: false,
      reason: '',
    );
    expect(on.describe(), 'on (Landlock ABI 5)');
    const off = SandboxStatus(
      landlock: false,
      abi: 0,
      noNewPrivs: true,
      dumpable: false,
      reason: 'running inside Flatpak',
    );
    expect(off.describe(), 'off (running inside Flatpak)');
    const silent = SandboxStatus(
      landlock: false,
      abi: 0,
      noNewPrivs: false,
      dumpable: true,
      reason: '',
    );
    expect(silent.describe(), 'off');
  });

  test('the stub backend reads as unavailable off Linux', () async {
    // In the test runner there is no platform channel, so the io backend
    // swallows the error and reports null rather than throwing.
    final status = await readSandboxStatus();
    expect(status, isNull);
  });
}
