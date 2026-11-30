import 'package:sigilbox/bridge/bridge_model.dart';

enum BridgeVerdict { allow, prompt, deny }

class BridgeDecision {
  const BridgeDecision(this.verdict, [this.reason]);
  final BridgeVerdict verdict;
  final BridgeDenyReason? reason;

  static const allow = BridgeDecision(BridgeVerdict.allow);
  static const prompt = BridgeDecision(BridgeVerdict.prompt);
  const BridgeDecision.deny(BridgeDenyReason this.reason)
    : verdict = BridgeVerdict.deny;
}

class BridgeRequest {
  const BridgeRequest({
    required this.host,
    required this.scheme,
    required this.linked,
    required this.isHotp,
  });
  final String host;
  final String scheme;
  final bool linked;
  final bool isHotp;
}

class BridgeState {
  const BridgeState({
    required this.comfort,
    required this.vaultUnlocked,
    required this.appActive,
    required this.rateLimited,
  });
  final Comfort comfort;
  final bool vaultUnlocked;
  final bool appActive;
  final bool rateLimited;
}

BridgeDecision decide(BridgeRequest request, BridgeState state) {
  if (!state.vaultUnlocked) {
    return const BridgeDecision.deny(BridgeDenyReason.locked);
  }
  if (!request.linked) {
    return const BridgeDecision.deny(BridgeDenyReason.unlinked);
  }
  if (!schemeAllowed(request.scheme, request.host)) {
    return const BridgeDecision.deny(BridgeDenyReason.unlinked);
  }
  if (state.rateLimited) {
    return const BridgeDecision.deny(BridgeDenyReason.rate);
  }
  if (request.isHotp) return BridgeDecision.prompt;
  switch (state.comfort) {
    case Comfort.ask:
      return BridgeDecision.prompt;
    case Comfort.active:
      return state.appActive
          ? BridgeDecision.allow
          : const BridgeDecision.deny(BridgeDenyReason.inactive);
    case Comfort.unlocked:
      return BridgeDecision.allow;
  }
}

bool schemeAllowed(String scheme, String host) {
  if (scheme == 'https') return true;
  if (scheme == 'http') {
    return host == 'localhost' ||
        host == '127.0.0.1' ||
        host.endsWith('.localhost');
  }
  return false;
}

bool hostMatches(String linked, String host) {
  final needle = normalizeHost(linked);
  final hay = normalizeHost(host);
  if (needle.isEmpty || hay.isEmpty) return false;
  return hay == needle || hay.endsWith('.$needle');
}

String normalizeHost(String raw) {
  var host = raw.trim().toLowerCase();
  if (host.endsWith('.')) host = host.substring(0, host.length - 1);
  if (host.startsWith('[') && host.endsWith(']')) {
    host = host.substring(1, host.length - 1);
  }
  if (host.length > 253) return '';
  return host;
}

({String scheme, String host})? parseOrigin(String raw) {
  final uri = Uri.tryParse(raw.trim());
  if (uri == null) return null;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'https' && scheme != 'http') return null;
  final host = normalizeHost(uri.host);
  if (host.isEmpty) return null;
  return (scheme: scheme, host: host);
}

bool isValidLinkedHost(String raw) {
  final host = normalizeHost(raw);
  if (host.isEmpty || host.length > 100) return false;
  if (host.contains('/') || host.contains(' ') || host.contains('@')) {
    return false;
  }
  if (host.contains(':')) {
    return RegExp(r'^[0-9a-f:]+$').hasMatch(host);
  }
  final labels = host.split('.');
  if (labels.any((l) => l.isEmpty || l.length > 63)) return false;
  return labels.every(
    (l) => RegExp(r'^[a-z0-9]([a-z0-9\-]*[a-z0-9])?$').hasMatch(l),
  );
}

bool hostNeedsLookalikeWarning(String unicodeHost) {
  // any host that needed punycode encoding gets the warning: the user
  // approves the raw ascii form, so non-ascii or mixed-script names are
  // worth a second look
  for (final rune in unicodeHost.runes) {
    if (rune > 127) return true;
  }
  return false;
}

// RFC 3492 punycode, enough for host labels.
const int _base = 36;
const int _tmin = 1;
const int _tmax = 26;
const int _skew = 38;
const int _damp = 700;
const int _initialBias = 72;
const int _initialN = 128;

int _adapt(int delta, int points, bool first) {
  delta = first ? delta ~/ _damp : delta ~/ 2;
  delta += delta ~/ points;
  var k = 0;
  while (delta > ((_base - _tmin) * _tmax) ~/ 2) {
    delta ~/= _base - _tmin;
    k += _base;
  }
  return k + (((_base - _tmin + 1) * delta) ~/ (delta + _skew));
}

int _digit(int code) => code < 26 ? 97 + code : 48 + code - 26;

String punycodeEncodeLabel(String input) {
  final output = StringBuffer();
  var n = _initialN;
  var delta = 0;
  var bias = _initialBias;
  final runes = input.runes.toList();
  final basic = runes.where((r) => r < 128).length;
  for (final rune in runes) {
    if (rune < 128) output.writeCharCode(rune);
  }
  var handled = basic;
  if (basic > 0 && handled < runes.length) output.write('-');
  while (handled < runes.length) {
    var m = 0x7fffffff;
    for (final rune in runes) {
      if (rune >= n && rune < m) m = rune;
    }
    delta += (m - n) * (handled + 1);
    n = m;
    for (final rune in runes) {
      if (rune < n) delta++;
      if (rune == n) {
        var q = delta;
        for (var k = _base; ; k += _base) {
          final t = k <= bias ? _tmin : (k >= bias + _tmax ? _tmax : k - bias);
          if (q < t) break;
          output.writeCharCode(_digit(t + ((q - t) % (_base - t))));
          q = (q - t) ~/ (_base - t);
        }
        output.writeCharCode(_digit(q));
        bias = _adapt(delta, handled + 1, handled == basic);
        delta = 0;
        handled++;
      }
    }
    delta++;
    n++;
  }
  return output.toString();
}

int _decodeDigit(int code) {
  if (code >= 97 && code <= 122) return code - 97;
  if (code >= 48 && code <= 57) return code - 48 + 26;
  return _base;
}

String punycodeDecodeLabel(String input) {
  final output = <int>[];
  var n = _initialN;
  var i = 0;
  var bias = _initialBias;
  final lastDash = input.lastIndexOf('-');
  var index = 0;
  if (lastDash > 0) {
    for (var j = 0; j < lastDash; j++) {
      output.add(input.codeUnitAt(j));
    }
    index = lastDash + 1;
  }
  while (index < input.length) {
    var oldi = i;
    var w = 1;
    for (var k = _base; ; k += _base) {
      if (index >= input.length) return input;
      final digit = _decodeDigit(input.codeUnitAt(index++));
      if (digit >= _base) return input;
      i += digit * w;
      final t = k <= bias ? _tmin : (k >= bias + _tmax ? _tmax : k - bias);
      if (digit < t) break;
      w *= _base - t;
    }
    final outLen = output.length + 1;
    bias = _adapt(i - oldi, outLen, oldi == 0);
    n += i ~/ outLen;
    i = i % outLen;
    output.insert(i, n);
    i++;
  }
  return String.fromCharCodes(output);
}

String hostToAscii(String host) {
  final labels = normalizeHost(host).split('.');
  return labels
      .map((label) {
        var needs = false;
        for (final rune in label.runes) {
          if (rune > 127) needs = true;
        }
        if (!needs) return label;
        if (label.startsWith('xn--')) return label;
        return 'xn--${punycodeEncodeLabel(label)}';
      })
      .join('.');
}

String hostToUnicode(String asciiHost) {
  final labels = normalizeHost(asciiHost).split('.');
  return labels
      .map((label) {
        if (!label.startsWith('xn--')) return label;
        return punycodeDecodeLabel(label.substring(4));
      })
      .join('.');
}

class BridgeRateLimiter {
  BridgeRateLimiter({
    int Function()? nowMs,
    this.limit = 5,
    this.windowMs = 60000,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final int Function() _nowMs;
  final int limit;
  final int windowMs;
  final Map<String, List<int>> _hits = {};

  bool allow(String key) {
    final now = _nowMs();
    final list = _hits.putIfAbsent(key, () => []);
    list.removeWhere((t) => now - t >= windowMs);
    if (list.length >= limit) return false;
    list.add(now);
    return true;
  }

  bool limited(String key) {
    final now = _nowMs();
    final list = _hits[key] ?? [];
    list.removeWhere((t) => now - t >= windowMs);
    return list.length >= limit;
  }

  void clear(String key) => _hits.remove(key);
}
