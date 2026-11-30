import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/state/settings_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults with empty prefs', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsStore().load(prefs);
    expect(settings.blockScreenshots, isTrue);
    expect(settings.clipboard, ClipboardPolicy.s30);
    expect(settings.hideCodes, isFalse);
    expect(settings.biometric, isFalse);
    expect(settings.autoLock, AutoLock.m1);
    expect(settings.launcher, LauncherStyle.sigil);
    expect(settings.duressScreen, LauncherStyle.calculator);
    expect(settings.duressWipe, isFalse);
    expect(settings.sort, SortMode.issuer);
    expect(settings.keepAwake, isFalse);
    expect(settings.confirmAlerts, isTrue);
  });

  test('full round trip', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore();
    final written = AppSettings.defaults.copyWith(
      hideCodes: true,
      biometric: true,
      keepAwake: true,
      confirmAlerts: false,
      sort: SortMode.name,
      launcher: LauncherStyle.calendar,
    );
    await store.save(prefs, written);
    final read = store.load(prefs);
    expect(read.hideCodes, isTrue);
    expect(read.biometric, isTrue);
    expect(read.keepAwake, isTrue);
    expect(read.confirmAlerts, isFalse);
    expect(read.sort, SortMode.name);
    expect(read.launcher, LauncherStyle.calendar);
  });

  test('unknown enum string falls back to the default', () async {
    SharedPreferences.setMockInitialValues({'sort': 'not-a-sort'});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsStore().load(prefs);
    expect(settings.sort, SortMode.issuer);
  });

  test('duressScreen sigil is normalized to calculator', () async {
    SharedPreferences.setMockInitialValues({'duress_screen': 'sigil'});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsStore().load(prefs);
    expect(settings.duressScreen, LauncherStyle.calculator);
  });
}
