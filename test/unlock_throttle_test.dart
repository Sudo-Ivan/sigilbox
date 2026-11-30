import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/state/unlock_throttle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no lock before the fifth failure', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final throttle = UnlockThrottle()..load(prefs);
    for (var i = 0; i < 4; i++) {
      await throttle.registerFail();
      expect(throttle.lockoutSeconds, 0);
    }
  });

  test('lock starts at the fifth failure and the delay grows', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final throttle = UnlockThrottle()..load(prefs);
    var previous = 0;
    for (var i = 0; i < 5; i++) {
      await throttle.registerFail();
    }
    final first = throttle.lockoutSeconds;
    expect(first, greaterThan(0));
    previous = first;
    await throttle.registerFail();
    final second = throttle.lockoutSeconds;
    expect(second, greaterThan(previous));
  });

  test('the delay clamps at the maximum shift', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final throttle = UnlockThrottle()..load(prefs);
    for (var i = 0; i < 30; i++) {
      await throttle.registerFail();
    }
    // shift clamps at 6: 1000 << 6 milliseconds is 64 seconds
    expect(throttle.lockoutSeconds, lessThanOrEqualTo(64));
    expect(throttle.lockoutSeconds, greaterThan(60));
  });

  test('reset clears the lock', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final throttle = UnlockThrottle()..load(prefs);
    for (var i = 0; i < 6; i++) {
      await throttle.registerFail();
    }
    expect(throttle.lockoutSeconds, greaterThan(0));
    await throttle.resetFails();
    expect(throttle.lockoutSeconds, 0);
  });

  test('values persist across a reload from the same prefs', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final throttle = UnlockThrottle()..load(prefs);
    for (var i = 0; i < 5; i++) {
      await throttle.registerFail();
    }
    final before = throttle.lockoutSeconds;
    expect(before, greaterThan(0));
    final reloaded = UnlockThrottle()..load(prefs);
    expect(reloaded.lockoutSeconds, greaterThan(0));
  });
}
