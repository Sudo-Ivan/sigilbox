import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/models/appearance.dart';

class AppearanceController extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  AppearanceController({SharedPreferences? prefs}) : _prefs = prefs;

  static const _prefix = 'sigilbox.appearance.';

  SharedPreferences? _prefs;
  AppearanceSettings _settings = const AppearanceSettings();

  AppearanceSettings get settings => _settings;

  Future<void> load() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final map = <String, Object?>{};
    for (final key in _keys) {
      if (prefs.containsKey(_prefix + key)) {
        map[key] = prefs.get(_prefix + key);
      }
    }
    _settings = AppearanceSettings.fromPrefs(map);
    notifyListeners();
  }

  static const _keys = [
    'themeMode',
    'accent',
    'customAccent',
    'uiFont',
    'codeFont',
    'textScale',
    'density',
    'codeSize',
    'cornerStyle',
    'showRings',
    'reduceMotion',
    'language',
  ];

  Future<void> update(AppearanceSettings next) async {
    _settings = next;
    notifyListeners();
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final map = next.toPrefs();
    for (final key in _keys) {
      final value = map[key];
      final prefKey = _prefix + key;
      if (value == null) {
        await prefs.remove(prefKey);
      } else if (value is String) {
        await prefs.setString(prefKey, value);
      } else if (value is bool) {
        await prefs.setBool(prefKey, value);
      } else if (value is int) {
        await prefs.setInt(prefKey, value);
      } else if (value is double) {
        await prefs.setDouble(prefKey, value);
      }
    }
  }

  Future<void> reset() => update(const AppearanceSettings());
}
