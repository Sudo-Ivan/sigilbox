import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:sigilbox/crypto/base32.dart';
import 'package:sigilbox/models/service_icons.dart';

enum OtpKind { totp, hotp, steam }

enum OtpAlgorithm { sha1, sha256, sha512 }

enum SecretEncoding { base32, base64 }

class Account {
  const Account({
    required this.id,
    required this.issuer,
    required this.name,
    required this.secret,
    required this.encoding,
    required this.kind,
    required this.algorithm,
    required this.digits,
    required this.period,
    required this.counter,
    required this.group,
    required this.sort,
    required this.note,
    this.favorite = false,
    this.steamId,
    this.revocationCode,
    this.identitySecret,
    this.deviceId,
    this.serial,
    this.accessToken,
    this.refreshToken,
    this.sessionId,
    this.activationPending = false,
    this.icon,
  });

  final String id;
  final String issuer;
  final String name;
  final String secret;
  final SecretEncoding encoding;
  final OtpKind kind;
  final OtpAlgorithm algorithm;
  final int digits;
  final int period;
  final int counter;
  final String group;
  final int sort;
  final String note;
  final bool favorite;
  final String? steamId;
  final String? revocationCode;
  final String? identitySecret;
  final String? deviceId;
  final String? serial;
  final String? accessToken;
  final String? refreshToken;
  final String? sessionId;
  final bool activationPending;
  final String? icon;

  bool get canConfirm =>
      kind == OtpKind.steam &&
      (identitySecret?.isNotEmpty ?? false) &&
      (deviceId?.isNotEmpty ?? false) &&
      (steamId?.isNotEmpty ?? false);

  String get label {
    if (issuer.isEmpty) return name;
    if (name.isEmpty) return issuer;
    return '$issuer · $name';
  }

  Uint8List get secretBytes {
    if (encoding == SecretEncoding.base64) return decodeBase64Loose(secret);
    return decodeBase32(secret);
  }

  Account copyWith({
    String? issuer,
    String? name,
    String? secret,
    SecretEncoding? encoding,
    OtpKind? kind,
    OtpAlgorithm? algorithm,
    int? digits,
    int? period,
    int? counter,
    String? group,
    int? sort,
    String? note,
    bool? favorite,
    String? steamId,
    String? revocationCode,
    String? identitySecret,
    String? deviceId,
    String? serial,
    String? accessToken,
    String? refreshToken,
    String? sessionId,
    bool? activationPending,
    String? icon,
    bool clearSteamId = false,
    bool clearRevocation = false,
    bool clearIdentity = false,
    bool clearSession = false,
  }) {
    return Account(
      id: id,
      issuer: issuer ?? this.issuer,
      name: name ?? this.name,
      secret: secret ?? this.secret,
      encoding: encoding ?? this.encoding,
      kind: kind ?? this.kind,
      algorithm: algorithm ?? this.algorithm,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      counter: counter ?? this.counter,
      group: group ?? this.group,
      sort: sort ?? this.sort,
      note: note ?? this.note,
      favorite: favorite ?? this.favorite,
      steamId: clearSteamId ? null : (steamId ?? this.steamId),
      revocationCode: clearRevocation
          ? null
          : (revocationCode ?? this.revocationCode),
      identitySecret: clearIdentity
          ? null
          : (identitySecret ?? this.identitySecret),
      deviceId: clearIdentity ? null : (deviceId ?? this.deviceId),
      serial: serial ?? this.serial,
      accessToken: clearSession ? null : (accessToken ?? this.accessToken),
      refreshToken: clearSession ? null : (refreshToken ?? this.refreshToken),
      sessionId: clearSession ? null : (sessionId ?? this.sessionId),
      activationPending: activationPending ?? this.activationPending,
      icon: icon ?? this.icon,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'issuer': issuer,
      'name': name,
      'secret': secret,
      'encoding': encoding.name,
      'kind': kind.name,
      'algorithm': algorithm.name,
      'digits': digits,
      'period': period,
      'counter': counter,
      'group': group,
      'sort': sort,
      'note': note,
      if (favorite) 'favorite': true,
      if (steamId != null) 'steamId': steamId,
      if (revocationCode != null) 'revocationCode': revocationCode,
      if (identitySecret != null) 'identitySecret': identitySecret,
      if (deviceId != null) 'deviceId': deviceId,
      if (serial != null) 'serial': serial,
      if (accessToken != null) 'accessToken': accessToken,
      if (refreshToken != null) 'refreshToken': refreshToken,
      if (sessionId != null) 'sessionId': sessionId,
      if (activationPending) 'activationPending': true,
      if (icon != null) 'icon': icon,
    };
  }

  Map<String, Object?> toSeedJson() {
    final json = toJson();
    json.remove('identitySecret');
    json.remove('deviceId');
    json.remove('accessToken');
    json.remove('refreshToken');
    json.remove('sessionId');
    return json;
  }

  static Account fromJson(Map<String, Object?> json) {
    return Account(
      id: _text(json['id'], fallback: newAccountId()),
      issuer: _text(json['issuer']),
      name: _text(json['name']),
      secret: _text(json['secret']),
      encoding: _encoding(json['encoding']),
      kind: _kind(json['kind']),
      algorithm: _algorithm(json['algorithm']),
      digits: _int(json['digits'], 6),
      period: _int(json['period'], 30),
      counter: _int(json['counter'], 0),
      group: _text(json['group']),
      sort: _int(json['sort'], 0),
      note: _text(json['note']),
      favorite: json['favorite'] == true,
      steamId: _optional(json['steamId']),
      revocationCode: _optional(json['revocationCode']),
      identitySecret: _optional(json['identitySecret']),
      deviceId: _optional(json['deviceId']),
      serial: _optional(json['serial']),
      accessToken: _optional(json['accessToken']),
      refreshToken: _optional(json['refreshToken']),
      sessionId: _optional(json['sessionId']),
      activationPending: json['activationPending'] == true,
      icon: storedIcon(_optional(json['icon'])),
    );
  }
}

String newAccountId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

String? validateDraft({
  required String issuer,
  required String name,
  required String secret,
  required OtpKind kind,
  required int digits,
  required int period,
  required int counter,
}) {
  if (issuer.trim().isEmpty && name.trim().isEmpty) {
    return 'Add an issuer or an account name';
  }
  if (issuer.trim().length > 200 || name.trim().length > 200) {
    return 'Name is too long';
  }
  if (period < 1 || period > 86400) return 'Period is not valid';
  if (counter < 0) return 'Counter is not valid';
  if (kind != OtpKind.steam && (digits < 6 || digits > 8)) {
    return 'Digits must be 6, 7, or 8';
  }
  try {
    final bytes = kind == OtpKind.steam
        ? decodeSteamSecret(secret)
        : decodeBase32(secret);
    if (bytes.isEmpty || bytes.length > 128) {
      return 'Secret length is not valid';
    }
  } on FormatException {
    return kind == OtpKind.steam
        ? 'Secret must be base32 or base64'
        : 'Secret must be base32';
  }
  return null;
}

Account normalizeDraft({
  String? id,
  required String issuer,
  required String name,
  required String secret,
  required OtpKind kind,
  required OtpAlgorithm algorithm,
  required int digits,
  required int period,
  required int counter,
  required String group,
  required int sort,
  required String note,
  bool favorite = false,
  String? steamId,
  String? revocationCode,
  String? identitySecret,
  String? deviceId,
  String? serial,
  String? accessToken,
  String? refreshToken,
  String? sessionId,
  bool activationPending = false,
  String? icon,
}) {
  final trimmedIssuer = issuer.trim();
  final trimmedName = name.trim();
  if (kind == OtpKind.steam) {
    final raw = decodeSteamSecret(secret);
    return Account(
      id: id ?? newAccountId(),
      issuer: trimmedIssuer.isEmpty ? 'Steam' : trimmedIssuer,
      name: trimmedName,
      secret: base64Encode(raw),
      encoding: SecretEncoding.base64,
      kind: OtpKind.steam,
      algorithm: OtpAlgorithm.sha1,
      digits: 5,
      period: 30,
      counter: 0,
      group: group.trim(),
      sort: sort,
      note: note.trim(),
      favorite: favorite,
      steamId: _steamId(steamId),
      revocationCode: _blankToNull(revocationCode),
      identitySecret: _canonicalSecret(identitySecret),
      deviceId: _deviceId(deviceId),
      serial: _serial(serial),
      accessToken: _token(accessToken),
      refreshToken: _token(refreshToken),
      sessionId: _sessionId(sessionId),
      activationPending: activationPending,
      icon: storedIcon(icon),
    );
  }
  final raw = decodeBase32(secret);
  return Account(
    id: id ?? newAccountId(),
    issuer: trimmedIssuer,
    name: trimmedName,
    secret: encodeBase32(raw),
    encoding: SecretEncoding.base32,
    kind: kind,
    algorithm: algorithm,
    digits: digits,
    period: period,
    counter: counter,
    group: group.trim(),
    sort: sort,
    note: note.trim(),
    favorite: favorite,
    icon: storedIcon(icon),
  );
}

Uint8List decodeSteamSecret(String raw) {
  final trimmed = raw.trim();
  if (trimmed.contains('+') || trimmed.contains('/') || trimmed.contains('=')) {
    return decodeBase64Loose(trimmed);
  }
  try {
    return decodeBase32(trimmed);
  } on FormatException {
    return decodeBase64Loose(trimmed);
  }
}

String _text(Object? value, {String fallback = ''}) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String? _optional(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String? _blankToNull(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}

String? _steamId(String? value) {
  final text = _blankToNull(value);
  if (text == null) return null;
  if (!RegExp(r'^[0-9]{1,20}$').hasMatch(text)) {
    throw const FormatException('Steam ID is not valid');
  }
  return text;
}

String? _canonicalSecret(String? value) {
  final text = _blankToNull(value);
  if (text == null) return null;
  final bytes = decodeSteamSecret(text);
  if (bytes.isEmpty || bytes.length > 128) {
    throw const FormatException('Identity secret is not valid');
  }
  return base64Encode(bytes);
}

String? _deviceId(String? value) {
  final text = _blankToNull(value);
  if (text == null) return null;
  if (!RegExp(r'^[A-Za-z0-9:._-]{1,80}$').hasMatch(text)) {
    throw const FormatException('Device id is not valid');
  }
  return text;
}

String? _serial(String? value) {
  final text = _blankToNull(value);
  if (text == null) return null;
  if (!RegExp(r'^[0-9]{1,32}$').hasMatch(text)) {
    throw const FormatException('Serial is not valid');
  }
  return text;
}

String? _token(String? value) {
  final text = _blankToNull(value);
  if (text == null) return null;
  if (text.length > 4096 || text.contains(RegExp(r'[\r\n;]'))) {
    throw const FormatException('Session is not valid');
  }
  return text;
}

String? _sessionId(String? value) {
  final text = _blankToNull(value);
  if (text == null) return null;
  if (!RegExp(r'^[A-Za-z0-9]{8,64}$').hasMatch(text)) {
    throw const FormatException('Session is not valid');
  }
  return text;
}

int _int(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

OtpKind _kind(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'hotp':
      return OtpKind.hotp;
    case 'steam':
      return OtpKind.steam;
    default:
      return OtpKind.totp;
  }
}

OtpAlgorithm _algorithm(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'sha256':
      return OtpAlgorithm.sha256;
    case 'sha512':
      return OtpAlgorithm.sha512;
    default:
      return OtpAlgorithm.sha1;
  }
}

SecretEncoding _encoding(Object? value) {
  if (value?.toString().toLowerCase() == 'base64') return SecretEncoding.base64;
  return SecretEncoding.base32;
}
