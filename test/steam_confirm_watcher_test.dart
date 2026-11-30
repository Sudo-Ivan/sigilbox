import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/state/steam_confirm_watcher.dart';

void main() {
  SteamConfirmWatcher make() => SteamConfirmWatcher(
    accounts: () => [],
    vaultOpen: () => true,
    sessionUnlocked: () => true,
    confirmAlertsEnabled: () => true,
    l10n: () => AppLocalizationsEn(),
    saveAccount: (_) async {},
    notify: () {},
  );

  test('polls every 30 seconds while visible and every 2 minutes hidden', () {
    final watcher = make();
    addTearDown(watcher.stop);
    expect(watcher.period, const Duration(seconds: 30));
    watcher.setVisible(false);
    expect(watcher.period, const Duration(minutes: 2));
    watcher.setVisible(true);
    expect(watcher.period, const Duration(seconds: 30));
  });

  test('changing visibility while running keeps one timer going', () {
    final watcher = make();
    addTearDown(watcher.stop);
    watcher.start();
    watcher.setVisible(false);
    expect(watcher.period, const Duration(minutes: 2));
    watcher.setVisible(true);
    expect(watcher.period, const Duration(seconds: 30));
    watcher.stop();
    watcher.setVisible(false);
    expect(watcher.period, const Duration(minutes: 2));
  });
}
