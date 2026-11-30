import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/services/platform_guard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dev.quad4.sigilbox/guard');
  final calls = <MethodCall>[];
  Object? Function(MethodCall)? responder;

  setUp(() {
    calls.clear();
    responder = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return responder?.call(call);
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('platform errors are swallowed instead of escaping', () async {
    responder = (call) =>
        throw PlatformException(code: 'fail', message: 'broken channel');
    await PlatformGuard.setSecure(true);
    await PlatformGuard.setLauncher('calc');
    await PlatformGuard.setAwake(true);
    final copied = await PlatformGuard.copySensitive('secret');
    expect(copied, isFalse);
  });

  test('a missing plugin implementation is swallowed', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await PlatformGuard.setSecure(true);
    await PlatformGuard.setAwake(false);
    expect(await PlatformGuard.copySensitive('x'), isFalse);
  });

  test('copy sensitive returns what the platform reports', () async {
    // flutter test pretends to run on android, so the channel is used
    responder = (call) => true;
    expect(await PlatformGuard.copySensitive('code'), isTrue);
    final call = calls.last;
    expect(call.method, 'copySensitive');
    expect((call.arguments as Map)['text'], 'code');
    responder = (call) => false;
    expect(await PlatformGuard.copySensitive('code'), isFalse);
    responder = (call) => null;
    expect(await PlatformGuard.copySensitive('code'), isFalse);
  });

  test('set secure and set launcher send the expected arguments', () async {
    responder = (call) => null;
    await PlatformGuard.setSecure(true);
    expect(calls.last.method, 'setSecure');
    expect((calls.last.arguments as Map)['on'], isTrue);
    await PlatformGuard.setLauncher('calc');
    expect(calls.last.method, 'setLauncher');
    expect((calls.last.arguments as Map)['which'], 'calc');
  });

  test('support gates follow the android test host', () {
    expect(PlatformGuard.supportsSecureFlag, isTrue);
    expect(PlatformGuard.supportsLauncherSwitch, isTrue);
    expect(PlatformGuard.supportsHardwareKey, isTrue);
    expect(PlatformGuard.supportsBiometric, isTrue);
    expect(PlatformGuard.supportsCamera, isTrue);
  });
}
