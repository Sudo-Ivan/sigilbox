import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/sync/sync_transport_io.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dev.quad4.sigilbox/guard');
  var calls = 0;

  setUp(() {
    calls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls++;
          return {
            'transport': 'wifi',
            'gateway': '192.168.1.1',
            'prefix': 24,
            'address': '192.168.1.20',
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('the probe polls every five seconds in the foreground', () {
    final probe = ChannelNetworkProbe();
    addTearDown(probe.dispose);
    expect(probe.pollInterval, foregroundProbeInterval);
    expect(foregroundProbeInterval, const Duration(seconds: 5));
  });

  test('hiding the app slows the poll and showing it checks at once', () async {
    final probe = ChannelNetworkProbe();
    addTearDown(probe.dispose);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 1);
    probe.setBackground(true);
    expect(probe.pollInterval, backgroundProbeInterval);
    expect(backgroundProbeInterval, const Duration(seconds: 30));
    probe.setBackground(true);
    expect(probe.pollInterval, backgroundProbeInterval);
    probe.setBackground(false);
    await Future<void>.delayed(Duration.zero);
    expect(probe.pollInterval, foregroundProbeInterval);
    expect(calls, 2);
  });
}
