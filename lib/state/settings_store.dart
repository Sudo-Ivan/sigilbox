import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/models/settings.dart';

/// Reads and writes the app settings in shared preferences. Key names are
/// stable; changing one is a migration, not a rename.
class SettingsStore {
  AppSettings load(SharedPreferences prefs) {
    var settings = AppSettings(
      blockScreenshots: prefs.getBool('block_screenshots') ?? true,
      clipboard: _enum(
        ClipboardPolicy.values,
        prefs.getString('clipboard'),
        ClipboardPolicy.s30,
      ),
      hideCodes: prefs.getBool('hide_codes') ?? false,
      biometric: prefs.getBool('biometric') ?? false,
      autoLock: _enum(
        AutoLock.values,
        prefs.getString('auto_lock'),
        AutoLock.m1,
      ),
      launcher: _enum(
        LauncherStyle.values,
        prefs.getString('launcher'),
        LauncherStyle.sigil,
      ),
      duressScreen: _enum(
        LauncherStyle.values,
        prefs.getString('duress_screen'),
        LauncherStyle.calculator,
      ),
      duressWipe: prefs.getBool('duress_wipe') ?? false,
      sort: _enum(SortMode.values, prefs.getString('sort'), SortMode.issuer),
      keepAwake: prefs.getBool('keep_awake') ?? false,
      confirmAlerts: prefs.getBool('confirm_alerts') ?? true,
    );
    if (settings.duressScreen == LauncherStyle.sigil) {
      settings = settings.copyWith(duressScreen: LauncherStyle.calculator);
    }
    return settings;
  }

  Future<void> save(SharedPreferences prefs, AppSettings settings) async {
    await prefs.setBool('block_screenshots', settings.blockScreenshots);
    await prefs.setString('clipboard', settings.clipboard.name);
    await prefs.setBool('hide_codes', settings.hideCodes);
    await prefs.setBool('biometric', settings.biometric);
    await prefs.setString('auto_lock', settings.autoLock.name);
    await prefs.setString('launcher', settings.launcher.name);
    await prefs.setString('duress_screen', settings.duressScreen.name);
    await prefs.setBool('duress_wipe', settings.duressWipe);
    await prefs.setString('sort', settings.sort.name);
    await prefs.setBool('keep_awake', settings.keepAwake);
    await prefs.setBool('confirm_alerts', settings.confirmAlerts);
  }
}

T _enum<T extends Enum>(List<T> values, String? raw, T fallback) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return fallback;
}
