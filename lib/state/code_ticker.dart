import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/account.dart';

int unixNow() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

/// Recomputes the displayed codes once a second and whenever they fall out of
/// step, so the list always shows live values without re-rendering needlessly.
class CodeTicker {
  CodeTicker({required this.accounts, required this.onTick});

  final List<Account> Function() accounts;
  final VoidCallback onTick;

  final Map<String, String> _codes = {};
  final Map<String, int> _codeStep = {};
  Timer? _clock;
  bool _wanted = false;
  bool _visible = true;

  bool get ticking => _clock != null;

  void start() {
    _wanted = true;
    _clock?.cancel();
    _clock = null;
    recompute();
    if (_visible) _startTimer();
  }

  void stop() {
    _wanted = false;
    _clock?.cancel();
    _clock = null;
  }

  /// Pauses the one second clock while the app is hidden and resumes it when
  /// the app is visible again.
  void setVisible(bool visible) {
    if (visible == _visible) return;
    _visible = visible;
    if (!_wanted) return;
    if (visible) {
      recompute();
      _startTimer();
      onTick();
    } else {
      _clock?.cancel();
      _clock = null;
    }
  }

  void _startTimer() {
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      recompute();
      onTick();
    });
  }

  void clear() {
    _codes.clear();
    _codeStep.clear();
  }

  String? codeFor(String id) => _codes[id];

  void recompute({bool force = false}) {
    final unix = unixNow();
    if (!force && _codesCurrent(unix)) return;
    _codeStep
      ..clear()
      ..addEntries(
        accounts().map(
          (account) => MapEntry(account.id, _codeStepFor(account, unix)),
        ),
      );
    _codes
      ..clear()
      ..addEntries(
        accounts().map(
          (account) => MapEntry(account.id, _safeCode(account, unix)),
        ),
      );
  }

  String _safeCode(Account account, int unix) {
    try {
      return codeForAccount(account, unixSeconds: unix);
    } catch (_) {
      return '------';
    }
  }

  bool _codesCurrent(int unix) {
    final list = accounts();
    if (_codeStep.length != list.length) return false;
    for (final account in list) {
      if (_codeStep[account.id] != _codeStepFor(account, unix)) return false;
    }
    return true;
  }

  int _codeStepFor(Account account, int unix) {
    if (account.kind == OtpKind.hotp) return account.counter;
    final period = account.period <= 0 ? 30 : account.period;
    return unix ~/ period;
  }
}
