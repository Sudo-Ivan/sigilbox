import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/alerts.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_types.dart';

const _visiblePeriod = Duration(seconds: 30);
const _hiddenPeriod = Duration(minutes: 2);

/// Polls Steam for waiting confirmations while the vault is unlocked, keeps
/// per-account counts for the UI, and raises a system notification when new
/// confirmations appear. All network use is off the UI path and every step
/// re-checks that the vault is still open before touching state.
class SteamConfirmWatcher {
  SteamConfirmWatcher({
    required this.accounts,
    required this.vaultOpen,
    required this.sessionUnlocked,
    required this.confirmAlertsEnabled,
    required this.l10n,
    required this.saveAccount,
    required this.notify,
  });

  final List<Account> Function() accounts;
  final bool Function() vaultOpen;
  final bool Function() sessionUnlocked;
  final bool Function() confirmAlertsEnabled;
  final AppLocalizations Function() l10n;
  final Future<void> Function(Account account) saveAccount;
  final VoidCallback notify;

  Timer? _confirmTimer;
  Duration _period = _visiblePeriod;
  bool _confirmBusy = false;
  bool _alertsAsked = false;
  bool _alertsGranted = false;
  final _steam = SteamApi();
  final Map<String, Set<String>> _seenConfirms = {};
  Map<String, int> confirmCounts = {};

  void forget(String accountId) {
    _seenConfirms.remove(accountId);
    confirmCounts.remove(accountId);
  }

  void start() {
    _confirmTimer?.cancel();
    if (kIsWeb || !sessionUnlocked() || !confirmAlertsEnabled()) {
      confirmCounts = {};
      notify();
      return;
    }
    _pollConfirms();
    _confirmTimer = Timer.periodic(_period, (_) {
      _pollConfirms();
    });
  }

  @visibleForTesting
  Duration get period => _period;

  /// Polls less often while the app is hidden. Alerts still arrive, a little
  /// later, and the radio wakes far less.
  void setVisible(bool visible) {
    final next = visible ? _visiblePeriod : _hiddenPeriod;
    if (next == _period) return;
    _period = next;
    if (_confirmTimer == null) return;
    _confirmTimer!.cancel();
    _confirmTimer = Timer.periodic(_period, (_) {
      _pollConfirms();
    });
    if (visible) _pollConfirms();
  }

  void stop() {
    _confirmTimer?.cancel();
    _confirmTimer = null;
    confirmCounts = {};
  }

  Future<void> _pollConfirms() async {
    if (_confirmBusy || kIsWeb || !vaultOpen() || !confirmAlertsEnabled()) {
      return;
    }
    _confirmBusy = true;
    try {
      final counts = <String, int>{};
      final names = <String>[];
      var added = 0;
      for (final account in List<Account>.from(accounts())) {
        if (!account.canConfirm || account.activationPending) continue;
        final token = account.accessToken ?? '';
        if (token.isEmpty) continue;
        List<SteamConfirmation> items;
        try {
          items = await _fetchConfirms(account);
        } catch (_) {
          final previous = confirmCounts[account.id];
          if (previous != null) counts[account.id] = previous;
          continue;
        }
        if (!vaultOpen()) return;
        counts[account.id] = items.length;
        final ids = items.map((item) => item.id).toSet();
        final prior = _seenConfirms[account.id];
        final fresh = prior == null ? ids.length : ids.difference(prior).length;
        if (fresh > 0) {
          names.add(account.name);
          added += fresh;
        }
        _seenConfirms[account.id] = ids;
      }
      if (!vaultOpen()) return;
      confirmCounts = counts;
      notify();
      if (added == 0 || !vaultOpen()) return;
      final granted = await _ensureAlerts();
      if (!granted || !vaultOpen()) return;
      final who = names.first.trim().isEmpty ? 'Steam' : names.first.trim();
      final strings = l10n();
      final body = added == 1
          ? strings.steamConfirmationWaiting(who)
          : strings.steamConfirmationsWaiting(added);
      await showAlert(title: strings.steamConfirmationTitle, body: body);
    } finally {
      _confirmBusy = false;
    }
  }

  Future<bool> _ensureAlerts() async {
    if (_alertsAsked) return _alertsGranted;
    _alertsAsked = true;
    _alertsGranted = await requestAlerts();
    return _alertsGranted;
  }

  Future<List<SteamConfirmation>> _fetchConfirms(Account account) async {
    final identity = decodeSteamSecret(account.identitySecret!);
    try {
      return await _steam.confirmations(
        steamId: account.steamId!,
        deviceId: account.deviceId!,
        accessToken: account.accessToken!,
        sessionId: account.sessionId ?? newSteamSessionId(),
        identitySecret: identity,
      );
    } on SteamException {
      final refresh = account.refreshToken ?? '';
      if (refresh.isEmpty) rethrow;
      final access = await _steam.refreshAccess(
        refreshToken: refresh,
        steamId: account.steamId!,
      );
      final updated = account.copyWith(
        accessToken: access,
        sessionId: account.sessionId ?? newSteamSessionId(),
      );
      await saveAccount(updated);
      return _steam.confirmations(
        steamId: updated.steamId!,
        deviceId: updated.deviceId!,
        accessToken: access,
        sessionId: updated.sessionId ?? newSteamSessionId(),
        identitySecret: identity,
      );
    }
  }
}
