import 'dart:convert';
import 'dart:typed_data';

import 'package:sigilbox/crypto/base32.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/models/account.dart';

class ImportException implements Exception {
  const ImportException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BackupPasswordRequired implements Exception {
  const BackupPasswordRequired();
}

class ImportBatch {
  const ImportBatch(this.accounts, this.notes);
  final List<Account> accounts;
  final List<String> notes;
}

Future<ImportBatch> parseImport(Uint8List bytes, {String? password}) async {
  try {
    final batch = await _parseImport(bytes, password: password);
    if (batch.accounts.length > 2000) {
      throw const ImportException('That file has too many accounts');
    }
    return batch;
  } on ImportException {
    rethrow;
  } on BackupPasswordRequired {
    rethrow;
  } on FormatException {
    throw const ImportException('That file could not be read');
  } on RangeError {
    throw const ImportException('That file could not be read');
  } on TypeError {
    throw const ImportException('That file could not be read');
  } on ArgumentError {
    throw const ImportException('That file could not be read');
  } on StateError {
    throw const ImportException('That file could not be read');
  }
}

Future<ImportBatch> _parseImport(Uint8List bytes, {String? password}) async {
  if (bytes.length > maxVaultBytes) {
    throw const ImportException('That file is too large');
  }
  if (looksLikeVault(bytes)) {
    if (password == null || password.isEmpty) {
      throw const BackupPasswordRequired();
    }
    final opened = await openWithPassphrase(bytes, password);
    if (opened is! OpenOk) {
      throw const ImportException('That password did not open the backup');
    }
    try {
      return _accountsFromPayload(opened.payload);
    } finally {
      wipeBytes(opened.dek);
      wipeBytes(opened.payload);
    }
  }
  final text = utf8
      .decode(bytes, allowMalformed: true)
      .replaceFirst('\uFEFF', '')
      .trim();
  if (text.isEmpty) throw const ImportException('That file is empty');
  if (text.startsWith('{') || text.startsWith('[')) {
    final decoded = jsonDecode(text);
    return _fromJson(decoded);
  }
  return _fromText(text);
}

ImportBatch _accountsFromPayload(Uint8List payload) {
  final decoded = jsonDecode(utf8.decode(payload));
  if (decoded is! Map) throw const ImportException('Backup has no accounts');
  return _fromJson(decoded);
}

ImportBatch _fromText(String text) {
  final accounts = <Account>[];
  final notes = <String>[];
  final matches = RegExp(
    r'otpauth(?:-migration)?://\S+',
    caseSensitive: false,
  ).allMatches(text);
  if (matches.isEmpty) {
    throw const ImportException('That file format is not supported');
  }
  for (final match in matches) {
    try {
      accounts.addAll(_fromUri(match.group(0)!));
    } on ImportException catch (error) {
      notes.add(error.message);
    } on FormatException {
      notes.add('Skipped a link that could not be read');
    }
  }
  if (accounts.isEmpty) {
    throw const ImportException('No account links were found');
  }
  return ImportBatch(accounts, notes);
}

ImportBatch _fromJson(Object? decoded) {
  if (decoded is List) {
    final accounts = <Account>[];
    for (final item in decoded) {
      if (item is Map) {
        accounts.addAll(_fromMap(Map<String, Object?>.from(item)));
      }
    }
    if (accounts.isEmpty) throw const ImportException('No accounts were found');
    return ImportBatch(accounts, const []);
  }
  if (decoded is Map) {
    final map = Map<String, Object?>.from(decoded);
    if (map['db'] is String) {
      throw const ImportException(
        'This Aegis file is encrypted. Export an unencrypted JSON from Aegis first',
      );
    }
    final accounts = _fromMap(map);
    if (accounts.isEmpty) throw const ImportException('No accounts were found');
    return ImportBatch(accounts, const []);
  }
  throw const ImportException('No accounts were found');
}

List<Account> _fromMap(Map<String, Object?> map) {
  if (map['kind']?.toString() == 'sigilbox-seeds' && map['accounts'] is List) {
    return _accountList(map['accounts'] as List);
  }
  final db = map['db'];
  if (db is Map && db['entries'] is List) return _aegis(db['entries'] as List);
  if (map['services'] is List) return _twoFas(map['services'] as List);
  if (map['items'] is List) return _bitwarden(map['items'] as List);
  if (map['shared_secret'] != null && map['account_name'] != null) {
    return [_maFile(map)];
  }
  if (map['entries'] is List) return _aegis(map['entries'] as List);
  if (map['accounts'] is List) return _accountList(map['accounts'] as List);
  if (map['secret'] != null || map['otpauth'] != null) {
    final one = _looseAccount(map);
    return one == null ? const [] : [one];
  }
  return const [];
}

List<Account> _accountList(List<dynamic> raw) {
  final accounts = <Account>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    if (map['kind'] != null &&
        map['secret'] != null &&
        map['encoding'] != null) {
      accounts.add(Account.fromJson(map));
      continue;
    }
    final loose = _looseAccount(map);
    if (loose != null) accounts.add(loose);
  }
  return accounts;
}

List<Account> _aegis(List<dynamic> entries) {
  final accounts = <Account>[];
  for (final item in entries) {
    if (item is! Map) continue;
    final map = Map<String, Object?>.from(item);
    final info = map['info'];
    if (info is! Map) continue;
    final infoMap = Map<String, Object?>.from(info);
    final type = map['type']?.toString().toLowerCase() ?? 'totp';
    final kind = type == 'hotp'
        ? OtpKind.hotp
        : type == 'steam'
        ? OtpKind.steam
        : OtpKind.totp;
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
        group: '',
        sort: accounts.length,
        note: map['note']?.toString() ?? '',
      ),
    );
  }
  return accounts;
}

List<Account> _twoFas(List<dynamic> services) {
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
        secret: otpMap['secret']?.toString() ?? '',
        kind: kind,
        algorithm: _algo(otpMap['algorithm']),
        digits: _asInt(otpMap['digits'], 6),
        period: _asInt(otpMap['period'], 30),
        counter: _asInt(otpMap['counter'], 0),
        group: '',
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
  return normalizeDraft(
    issuer: map['issuer']?.toString() ?? '',
    name: map['name']?.toString() ?? map['account']?.toString() ?? '',
    secret: secret,
    kind: kind,
    algorithm: _algo(map['algorithm'] ?? map['algo']),
    digits: kind == OtpKind.steam ? 5 : _asInt(map['digits'], 6),
    period: kind == OtpKind.steam ? 30 : _asInt(map['period'], 30),
    counter: _asInt(map['counter'], 0),
    group: map['group']?.toString() ?? '',
    sort: 0,
    note: map['note']?.toString() ?? '',
  );
}

List<Account> _fromUri(String raw) {
  final uri = Uri.parse(raw.trim());
  if (uri.scheme.toLowerCase() == 'otpauth-migration') {
    final data = uri.queryParameters['data'] ?? '';
    if (data.isEmpty) throw const ImportException('Migration link had no data');
    return _migration(decodeBase64Loose(data));
  }
  if (uri.scheme.toLowerCase() != 'otpauth') {
    throw const ImportException('Link is not an otpauth link');
  }
  final secret = uri.queryParameters['secret'] ?? '';
  if (secret.isEmpty) throw const ImportException('Link has no secret');
  final host = uri.host.toLowerCase();
  final label = Uri.decodeComponent(
    uri.path.startsWith('/') ? uri.path.substring(1) : uri.path,
  );
  final parts = label.split(':');
  final pathIssuer = parts.length > 1 ? parts.first : '';
  final pathName = parts.length > 1 ? parts.sublist(1).join(':') : parts.first;
  final issuer = uri.queryParameters['issuer'] ?? pathIssuer;
  final encoder = uri.queryParameters['encoder']?.toLowerCase();
  final explicitDigits = uri.queryParameters['digits'];
  final steam =
      host == 'steam' ||
      encoder == 'steam' ||
      (issuer.toLowerCase() == 'steam' &&
          (explicitDigits == null || explicitDigits == '5'));
  final kind = host == 'hotp'
      ? OtpKind.hotp
      : steam
      ? OtpKind.steam
      : OtpKind.totp;
  return [
    normalizeDraft(
      issuer: issuer,
      name: pathName,
      secret: secret,
      kind: kind,
      algorithm: _algo(uri.queryParameters['algorithm']),
      digits: kind == OtpKind.steam
          ? 5
          : _asInt(uri.queryParameters['digits'], 6),
      period: kind == OtpKind.steam
          ? 30
          : _asInt(uri.queryParameters['period'], 30),
      counter: _asInt(uri.queryParameters['counter'], 0),
      group: '',
      sort: 0,
      note: '',
    ),
  ];
}

List<Account> _migration(Uint8List data) {
  final reader = _Proto(data);
  final accounts = <Account>[];
  while (!reader.done) {
    if (accounts.length >= 2000) {
      throw const FormatException('too many entries');
    }
    final key = reader.varint();
    final field = key >> 3;
    final wire = key & 7;
    if (field == 1 && wire == 2) {
      accounts.add(_otpParameters(reader.bytes()));
    } else {
      reader.skip(wire);
    }
  }
  if (accounts.isEmpty) {
    throw const ImportException('Migration link had no accounts');
  }
  return accounts;
}

Account _otpParameters(Uint8List data) {
  final reader = _Proto(data);
  Uint8List? secret;
  var name = '';
  var issuer = '';
  var algorithm = OtpAlgorithm.sha1;
  var digits = 6;
  var hotp = false;
  var counter = 0;
  while (!reader.done) {
    final key = reader.varint();
    final field = key >> 3;
    final wire = key & 7;
    if (field == 1 && wire == 2) {
      secret = reader.bytes();
    } else if (field == 2 && wire == 2) {
      name = utf8.decode(reader.bytes());
    } else if (field == 3 && wire == 2) {
      issuer = utf8.decode(reader.bytes());
    } else if (field == 4 && wire == 0) {
      algorithm = switch (reader.varint()) {
        2 => OtpAlgorithm.sha256,
        3 => OtpAlgorithm.sha512,
        _ => OtpAlgorithm.sha1,
      };
    } else if (field == 5 && wire == 0) {
      digits = reader.varint() == 2 ? 8 : 6;
    } else if (field == 6 && wire == 0) {
      hotp = reader.varint() == 1;
    } else if (field == 7 && wire == 0) {
      counter = reader.varint();
    } else {
      reader.skip(wire);
    }
  }
  if (secret == null || secret.isEmpty) {
    throw const ImportException('Migration entry had no secret');
  }
  final parts = name.split(':');
  final pathIssuer = parts.length > 1 ? parts.first : '';
  final pathName = parts.length > 1 ? parts.sublist(1).join(':') : name;
  return normalizeDraft(
    issuer: issuer.isEmpty ? pathIssuer : issuer,
    name: pathName,
    secret: encodeBase32(secret),
    kind: hotp ? OtpKind.hotp : OtpKind.totp,
    algorithm: algorithm,
    digits: digits,
    period: 30,
    counter: counter,
    group: '',
    sort: 0,
    note: '',
  );
}

String? _steamId(Object? value) {
  if (value == null) return null;
  final text = value.toString().replaceAll('"', '').trim();
  if (text.isEmpty || !RegExp(r'^[0-9]{1,20}$').hasMatch(text)) return null;
  return text;
}

OtpAlgorithm _algo(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'sha256':
      return OtpAlgorithm.sha256;
    case 'sha512':
      return OtpAlgorithm.sha512;
    default:
      return OtpAlgorithm.sha1;
  }
}

int _asInt(Object? value, int fallback) {
  if (value is num) {
    if (!value.isFinite) return fallback;
    return value.toInt();
  }
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

class _Proto {
  _Proto(this.data);
  final Uint8List data;
  int index = 0;
  bool get done => index >= data.length;

  int varint() {
    var shift = 0;
    var result = 0;
    while (index < data.length && shift < 63) {
      final byte = data[index++];
      result |= (byte & 0x7f) << shift;
      if ((byte & 0x80) == 0) return result;
      shift += 7;
    }
    throw const FormatException('bad varint');
  }

  Uint8List bytes() {
    final length = varint();
    if (length < 0 || length > data.length - index) {
      throw const FormatException('bad length');
    }
    final out = Uint8List.sublistView(data, index, index + length);
    index += length;
    return Uint8List.fromList(out);
  }

  void skip(int wire) {
    switch (wire) {
      case 0:
        varint();
      case 1:
        _advance(8);
      case 2:
        _advance(varint());
      case 5:
        _advance(4);
      default:
        throw const FormatException('bad wire');
    }
  }

  void _advance(int count) {
    if (count < 0 || count > data.length - index) {
      throw const FormatException('bad length');
    }
    index += count;
  }
}

String otpauthUri(Account account) {
  final kind = account.kind == OtpKind.hotp ? 'hotp' : 'totp';
  final labelName = account.name.isEmpty ? account.issuer : account.name;
  final label = account.issuer.isEmpty
      ? labelName
      : '${account.issuer}:$labelName';
  final secret =
      account.kind == OtpKind.steam || account.encoding == SecretEncoding.base64
      ? encodeBase32(account.secretBytes)
      : account.secret;
  final query = <String, String>{
    'secret': secret,
    if (account.issuer.isNotEmpty) 'issuer': account.issuer,
    'algorithm': switch (account.algorithm) {
      OtpAlgorithm.sha1 => 'SHA1',
      OtpAlgorithm.sha256 => 'SHA256',
      OtpAlgorithm.sha512 => 'SHA512',
    },
    'digits': '${account.kind == OtpKind.steam ? 5 : account.digits}',
    'period': '${account.period}',
    if (account.kind == OtpKind.hotp) 'counter': '${account.counter}',
    if (account.kind == OtpKind.steam) 'encoder': 'steam',
  };
  return Uri(
    scheme: 'otpauth',
    host: kind,
    pathSegments: [label],
    queryParameters: query,
  ).toString();
}

bool sameAccountSecret(Account a, Account b) {
  return a.kind == b.kind && a.secret == b.secret && a.encoding == b.encoding;
}
