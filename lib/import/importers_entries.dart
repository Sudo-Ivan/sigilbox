part of 'importers.dart';

List<Account> _aegis(List<dynamic> entries, {Object? groups}) {
  final groupNames = <String, String>{};
  if (groups is List) {
    for (final item in groups) {
      if (item is Map) {
        groupNames[item['uuid']?.toString() ?? ''] =
            item['name']?.toString() ?? '';
      }
    }
  }
  final accounts = <Account>[];
  for (final item in entries) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final info = map['info'];
    if (info is! Map) continue;
    final infoMap = Map<String, Object?>.from(info);
    final type = map['type']?.toString().toLowerCase() ?? 'totp';
    if (type == 'motp' || type == 'yandex') continue;
    final kind = type == 'hotp'
        ? OtpKind.hotp
        : type == 'steam'
        ? OtpKind.steam
        : OtpKind.totp;
    var group = '';
    final entryGroups = map['groups'];
    if (entryGroups is List && entryGroups.isNotEmpty) {
      group = groupNames[entryGroups.first?.toString() ?? ''] ?? '';
    }
    accounts.add(
      normalizeDraft(
        issuer: map['issuer']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        secret: infoMap['secret']?.toString() ?? '',
        kind: kind,
        algorithm: _algo(infoMap['algo']),
        digits: kind == OtpKind.steam ? 5 : _asInt(infoMap['digits'], 6),
        period: kind == OtpKind.steam ? 30 : _asInt(infoMap['period'], 30),
        counter: _asInt(infoMap['counter'], 0),
        group: group,
        sort: accounts.length,
        note: map['note']?.toString() ?? '',
        favorite: map['favorite'] == true,
      ),
    );
  }
  return accounts;
}

List<Account> _twoFas(List<dynamic> services, {Object? groups}) {
  final groupNames = <String, String>{};
  if (groups is List) {
    for (final item in groups) {
      if (item is Map) {
        groupNames[item['id']?.toString() ?? ''] =
            item['name']?.toString() ?? '';
      }
    }
  }
  final accounts = <Account>[];
  for (final item in services) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final otp = map['otp'];
    if (otp is! Map) continue;
    final otpMap = Map<String, Object?>.from(otp);
    final token = otpMap['tokenType']?.toString().toUpperCase() ?? 'TOTP';
    final kind = token == 'HOTP' ? OtpKind.hotp : OtpKind.totp;
    accounts.add(
      normalizeDraft(
        issuer: otpMap['issuer']?.toString() ?? map['name']?.toString() ?? '',
        name: otpMap['account']?.toString() ?? '',
        secret: otpMap['secret']?.toString() ?? map['secret']?.toString() ?? '',
        kind: kind,
        algorithm: _algo(otpMap['algorithm']),
        digits: _asInt(otpMap['digits'], 6),
        period: _asInt(otpMap['period'], 30),
        counter: _asInt(otpMap['counter'], 0),
        group: groupNames[map['groupId']?.toString() ?? ''] ?? '',
        sort: accounts.length,
        note: '',
      ),
    );
  }
  return accounts;
}

List<Account> _bitwarden(List<dynamic> items) {
  final accounts = <Account>[];
  for (final item in items) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final login = map['login'];
    if (login is! Map) continue;
    final totp = login['totp']?.toString() ?? '';
    if (totp.isEmpty) continue;
    if (totp.startsWith('otpauth://')) {
      accounts.addAll(_fromUri(totp));
      continue;
    }
    accounts.add(
      normalizeDraft(
        issuer: map['name']?.toString() ?? '',
        name: login['username']?.toString() ?? '',
        secret: totp,
        kind: OtpKind.totp,
        algorithm: OtpAlgorithm.sha1,
        digits: 6,
        period: 30,
        counter: 0,
        group: '',
        sort: accounts.length,
        note: '',
      ),
    );
  }
  return accounts;
}

Account _maFile(Map<String, Object?> map) {
  final session = map['Session'];
  return normalizeDraft(
    issuer: 'Steam',
    name: map['account_name']?.toString() ?? '',
    secret: map['shared_secret']?.toString() ?? '',
    kind: OtpKind.steam,
    algorithm: OtpAlgorithm.sha1,
    digits: 5,
    period: 30,
    counter: 0,
    group: '',
    sort: 0,
    note: '',
    steamId:
        _steamId(map['steamid']) ??
        (session is Map ? _steamId(session['SteamID']) : null),
    revocationCode: map['revocation_code']?.toString(),
    identitySecret: _optionalSteamSecret(map['identity_secret']),
    deviceId: _optionalDevice(map['device_id']),
    serial: _optionalSerial(map['serial_number']),
  );
}

String? _optionalSerial(Object? value) {
  final text = value?.toString().trim() ?? '';
  if (!RegExp(r'^[0-9]{1,32}$').hasMatch(text)) return null;
  return text;
}

String? _optionalSteamSecret(Object? value) {
  final text = value?.toString().trim() ?? '';
  if (text.isEmpty) return null;
  try {
    final bytes = decodeSteamSecret(text);
    if (bytes.isEmpty || bytes.length > 128) return null;
    return base64Encode(bytes);
  } on FormatException {
    return null;
  }
}

String? _optionalDevice(Object? value) {
  final text = value?.toString().trim() ?? '';
  if (!RegExp(r'^[A-Za-z0-9:._-]{1,80}$').hasMatch(text)) return null;
  return text;
}

Account? _looseAccount(Map<String, Object?> map) {
  final direct = map['otpauth']?.toString() ?? '';
  if (direct.startsWith('otpauth://')) {
    final parsed = _fromUri(direct);
    return parsed.isEmpty ? null : parsed.first;
  }
  final secret = map['secret']?.toString() ?? '';
  if (secret.isEmpty) return null;
  final type =
      map['type']?.toString().toLowerCase() ??
      map['kind']?.toString().toLowerCase() ??
      'totp';
  final kind = type == 'hotp'
      ? OtpKind.hotp
      : type == 'steam'
      ? OtpKind.steam
      : OtpKind.totp;
  var group = map['group']?.toString() ?? '';
  final tags = map['tags'];
  if (group.isEmpty && tags is List && tags.isNotEmpty) {
    group = tags.first.toString();
  }
  return normalizeDraft(
    issuer: map['issuer']?.toString() ?? '',
    name:
        map['name']?.toString() ??
        map['account']?.toString() ??
        map['label']?.toString() ??
        '',
    secret: secret,
    kind: kind,
    algorithm: _algo(map['algorithm'] ?? map['algo']),
    digits: kind == OtpKind.steam ? 5 : _asInt(map['digits'], 6),
    period: kind == OtpKind.steam
        ? 30
        : _asInt(map['period'] ?? map['timer'], 30),
    counter: _asInt(map['counter'], 0),
    group: group,
    sort: 0,
    note: map['note']?.toString() ?? '',
  );
}

// andOTP plain entries: label is the account name, tags carry grouping.
List<Account> _andotpEntries(List<dynamic> raw) {
  final accounts = <Account>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final tags = map['tags'];
    final group = tags is List && tags.isNotEmpty ? tags.first.toString() : '';
    accounts.add(
      normalizeDraft(
        issuer: map['issuer']?.toString() ?? '',
        name: map['label']?.toString() ?? map['name']?.toString() ?? '',
        secret: map['secret']?.toString() ?? '',
        kind: map['type']?.toString().toUpperCase() == 'HOTP'
            ? OtpKind.hotp
            : map['type']?.toString().toUpperCase() == 'STEAM'
            ? OtpKind.steam
            : OtpKind.totp,
        algorithm: _algo(map['algorithm']),
        digits: _asInt(map['digits'], 6),
        period: _asInt(map['period'], 30),
        counter: _asInt(map['counter'], 0),
        group: group,
        sort: accounts.length,
        note: '',
      ),
    );
  }
  return accounts;
}

// Stratum plain export. Types: 1 hotp, 2 totp, 4 steam. Categories bind to
// authenticators through AuthenticatorCategories pairs.
List<Account> _stratum(
  List<dynamic> raw,
  Object? categories,
  Object? bindings,
) {
  final categoryNames = <String, String>{};
  if (categories is List) {
    for (final item in categories) {
      if (item is Map) {
        categoryNames[item['Id']?.toString() ?? ''] =
            item['Name']?.toString() ?? '';
      }
    }
  }
  final groupBySecret = <String, String>{};
  if (bindings is List) {
    for (final item in bindings) {
      if (item is Map) {
        final name = categoryNames[item['CategoryId']?.toString() ?? ''];
        if (name != null && name.isNotEmpty) {
          groupBySecret[item['AuthenticatorSecret']?.toString() ?? ''] = name;
        }
      }
    }
  }
  final accounts = <Account>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final type = _asInt(map['Type'], 2);
    if (type == 3 || type == 5) {
      continue; // mobile-otp and yandex have no secret use here
    }
    final kind = type == 1
        ? OtpKind.hotp
        : type == 4
        ? OtpKind.steam
        : OtpKind.totp;
    final secret = map['Secret']?.toString() ?? '';
    accounts.add(
      normalizeDraft(
        issuer: map['Issuer']?.toString() ?? '',
        name: map['Username']?.toString() ?? '',
        secret: secret,
        kind: kind,
        algorithm: switch (_asInt(map['Algorithm'], 0)) {
          1 => OtpAlgorithm.sha256,
          2 => OtpAlgorithm.sha512,
          _ => OtpAlgorithm.sha1,
        },
        digits: kind == OtpKind.steam ? 5 : _asInt(map['Digits'], 6),
        period: kind == OtpKind.steam ? 30 : _asInt(map['Period'], 30),
        counter: _asInt(map['Counter'], 0),
        group: groupBySecret[secret] ?? '',
        sort: _asInt(map['Ranking'], accounts.length),
        note: '',
      ),
    );
  }
  return accounts;
}

// FreeOTP+ JSON export: tokens with the secret as a list of byte values.
List<Account> _freeotpPlus(List<dynamic> raw) {
  final accounts = <Account>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final secretBytes = map['secret'];
    String secret;
    if (secretBytes is List) {
      final bytes = <int>[];
      var valid = true;
      for (final value in secretBytes) {
        if (value is int && value >= -128 && value <= 255) {
          bytes.add(value & 0xFF);
        } else {
          valid = false;
          break;
        }
      }
      if (!valid || bytes.isEmpty) continue;
      secret = encodeBase32(Uint8List.fromList(bytes));
    } else if (secretBytes is String && secretBytes.isNotEmpty) {
      secret = secretBytes;
    } else {
      continue;
    }
    accounts.add(
      normalizeDraft(
        issuer: map['issuerExt']?.toString() ?? '',
        name: map['label']?.toString() ?? '',
        secret: secret,
        kind: map['type']?.toString().toUpperCase() == 'HOTP'
            ? OtpKind.hotp
            : OtpKind.totp,
        algorithm: _algo(map['algo']),
        digits: _asInt(map['digits'], 6),
        period: _asInt(map['period'], 30),
        counter: _asInt(map['counter'], 0),
        group: '',
        sort: accounts.length,
        note: '',
      ),
    );
  }
  return accounts;
}

// Proton Authenticator plain export: entries wrap otpauth uris.
List<Account> _protonEntries(Map<String, Object?> map) {
  final entries = map['entries'];
  if (entries is! List) return const [];
  final accounts = <Account>[];
  final notes = <UiMessage>[];
  for (final item in entries) {
    if (item is! Map) continue;
    final content = item['content'];
    if (content is! Map) continue;
    final uri = content['uri']?.toString() ?? '';
    final note = item['note']?.toString() ?? '';
    try {
      if (uri.startsWith('steam://')) {
        accounts.add(
          normalizeDraft(
            issuer: 'Steam',
            name: content['name']?.toString() ?? '',
            secret: uri.substring('steam://'.length),
            kind: OtpKind.steam,
            algorithm: OtpAlgorithm.sha1,
            digits: 5,
            period: 30,
            counter: 0,
            group: '',
            sort: accounts.length,
            note: note,
          ),
        );
        continue;
      }
      final parsed = _fromUri(uri);
      if (parsed.isNotEmpty) {
        final account = parsed.first;
        accounts.add(
          note.isEmpty ? account : account.copyWith(note: note.trim()),
        );
      }
    } on ImportException catch (error) {
      notes.add(error.message);
    } on FormatException {
      notes.add(const UiMessage('importLinkSkipped'));
    }
  }
  return accounts;
}
