import 'dart:async';

import 'package:flutter/services.dart';
import 'package:sigilbox/services/platform_guard.dart';

class ClipboardGuard {
  Timer? _timer;
  String? _token;

  Future<void> copy(String value, Duration? clearAfter) async {
    final marked = await PlatformGuard.copySensitive(value);
    if (!marked) await Clipboard.setData(ClipboardData(text: value));
    _timer?.cancel();
    _token = null;
    if (clearAfter == null) return;
    final token = value;
    _token = token;
    _timer = Timer(clearAfter, () => _clear(token));
  }

  Future<void> _clear(String token) async {
    if (_token != token) return;
    try {
      final current = await Clipboard.getData(Clipboard.kTextPlain);
      if (current?.text == token) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
    } catch (_) {}
    if (_token == token) _token = null;
  }

  void dispose() {
    _timer?.cancel();
    _token = null;
  }
}

bool clipboardStillHolds(String? current, String expected) =>
    current == expected;
