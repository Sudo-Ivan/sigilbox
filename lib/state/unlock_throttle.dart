import 'package:shared_preferences/shared_preferences.dart';

/// Counts failed unlock attempts and locks further attempts out for a growing
/// delay. Persisted in shared preferences so a restart cannot dodge the delay.
class UnlockThrottle {
  int _fails = 0;
  int _lockUntil = 0;
  SharedPreferences? _prefs;

  void load(SharedPreferences prefs) {
    _prefs = prefs;
    _fails = prefs.getInt('lock_fails') ?? 0;
    _lockUntil = prefs.getInt('lock_until') ?? 0;
  }

  int get lockoutSeconds {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lockUntil <= now) return 0;
    return ((_lockUntil - now) / 1000).ceil();
  }

  Future<void> registerFail() async {
    _fails += 1;
    if (_fails >= 5) {
      final shift = (_fails - 4).clamp(1, 6).toInt();
      _lockUntil = DateTime.now().millisecondsSinceEpoch + (1000 << shift);
    }
    await _prefs?.setInt('lock_fails', _fails);
    await _prefs?.setInt('lock_until', _lockUntil);
  }

  Future<void> resetFails() async {
    _fails = 0;
    _lockUntil = 0;
    await _prefs?.setInt('lock_fails', 0);
    await _prefs?.setInt('lock_until', 0);
  }
}
