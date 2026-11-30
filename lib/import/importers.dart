import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:sigilbox/crypto/base32.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/external_crypto.dart';
import 'package:sigilbox/import/qr_image.dart';
import 'package:sigilbox/import/scrypt.dart';
import 'package:sigilbox/models/account.dart';

class ImportException implements Exception {
  const ImportException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BackupPasswordRequired implements Exception {
  const BackupPasswordRequired({this.app});
  // which app the encrypted file came from, when detection can tell
  final String? app;
}

class ImportBatch {
  const ImportBatch(this.accounts, this.notes);
  final List<Account> accounts;
  final List<String> notes;
}

/// [hardwareMacProvider] is only needed for sigilbox vault or backup files
/// protected by a hardware key: it receives the challenge and slot and must
/// return the key's HMAC response, like unlock does.
Future<ImportBatch> parseImport(
  Uint8List bytes, {
  String? password,
  Future<Uint8List?> Function(Uint8List challenge, int slot)?
  hardwareMacProvider,
}) async {
  try {
    final batch = await _parseImport(
      bytes,
      password: password,
      hardwareMacProvider: hardwareMacProvider,
    );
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

Future<ImportBatch> _parseImport(
  Uint8List bytes, {
  String? password,
  Future<Uint8List?> Function(Uint8List challenge, int slot)?
  hardwareMacProvider,
}) async {
  final imageInput = looksLikeImage(bytes);
  if (bytes.length > maxVaultBytes &&
      !(imageInput && bytes.length <= maxImageBytes)) {
    throw const ImportException('That file is too large');
  }
  if (looksLikeVault(bytes)) {
    if (password == null || password.isEmpty) {
      throw const BackupPasswordRequired();
    }
    var opened = await openWithPassphrase(bytes, password);
    if (opened is OpenNeedsHardware) {
      final hardware = opened.header.hardware;
      Uint8List? mac;
      if (hardware != null && hardwareMacProvider != null) {
        mac = await hardwareMacProvider(hardware.challenge, hardware.slot);
      }
      if (mac == null) {
        throw const ImportException(
          'That backup needs the hardware key it was written with',
        );
      }
      opened = await openWithPassphrase(bytes, password, hardwareMac: mac);
    }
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
  if (imageInput) {
    return _fromQrImage(bytes);
  }
  final binary = _binaryKind(bytes);
  if (binary != null) {
    if (password == null || password.isEmpty) {
      throw BackupPasswordRequired(app: binary);
    }
    return _decryptBinary(bytes, password, binary);
  }
  final text = utf8
      .decode(bytes, allowMalformed: true)
      .replaceFirst('\uFEFF', '')
      .trim();
  if (text.isEmpty) throw const ImportException('That file is empty');
  if (text.startsWith('{') || text.startsWith('[')) {
    final decoded = jsonDecode(text);
    if (decoded is Map) {
      final map = Map<String, Object?>.from(decoded);
      final encrypted = await _encryptedJson(map, password);
      if (encrypted != null) return encrypted;
    }
    return _fromJson(decoded);
  }
  return _fromText(text);
}

// Binary backups carry no JSON surface. Stratum files have a magic header;
// anything else binary is treated as an andOTP backup, which has no magic
// and is validated by the GCM tag after decryption instead.
String? _binaryKind(Uint8List bytes) {
  if (bytes.length > 60) {
    final head = latin1.decode(bytes.sublist(0, 16), allowInvalid: true);
    if (head == 'AUTHENTICATORPRO') return 'stratum';
    if (head == 'AuthenticatorPro') return 'stratum-legacy';
  }
  if (bytes.length > 44) {
    try {
      utf8.decode(bytes);
    } on FormatException {
      return 'andOTP';
    }
    if (bytes.sublist(0, 32).contains(0)) return 'andOTP';
  }
  return null;
}

Future<ImportBatch> _fromQrImage(Uint8List bytes) async {
  if (bytes.length > maxImageBytes) {
    throw const ImportException('That image is too large');
  }
  final strings = await decodeQrStrings(bytes);
  if (strings.isEmpty) {
    throw const ImportException('No QR code was found in that image');
  }
  final accounts = <Account>[];
  final notes = <String>[];
  for (final text in strings) {
    final trimmed = text.trim();
    if (!trimmed.startsWith('otpauth')) continue;
    try {
      final batch = await _parseImport(
        Uint8List.fromList(utf8.encode(trimmed)),
      );
      accounts.addAll(batch.accounts);
      notes.addAll(batch.notes);
    } catch (_) {
      // a single unreadable qr in a multi-code image is skipped
    }
  }
  if (accounts.isEmpty) {
    throw const ImportException('That QR code is not an account link');
  }
  return ImportBatch(accounts, notes);
}

Future<ImportBatch> _decryptBinary(
  Uint8List bytes,
  String password,
  String kind,
) async {
  final plaintext = switch (kind) {
    'stratum' => await _stratumStrongDecrypt(bytes, password),
    'stratum-legacy' => await _stratumLegacyDecrypt(bytes, password),
    _ => await _andotpDecrypt(bytes, password),
  };
  final text = utf8.decode(plaintext, allowMalformed: true).trim();
  if (!text.startsWith('[') && !text.startsWith('{')) {
    throw const ImportException('That password did not open the backup');
  }
  final decoded = jsonDecode(text);
  if (kind == 'andOTP') {
    if (decoded is! List) {
      throw const ImportException('That password did not open the backup');
    }
    final accounts = _andotpEntries(decoded);
    if (accounts.isEmpty) {
      throw const ImportException('That password did not open the backup');
    }
    return ImportBatch(accounts, const []);
  }
  return _fromJson(decoded);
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
  if (db is Map && db['entries'] is List) {
    return _aegis(db['entries'] as List, groups: db['groups']);
  }
  if (map['services'] is List) {
    return _twoFas(map['services'] as List, groups: map['groups']);
  }
  if (map['Authenticators'] is List) {
    return _stratum(
      map['Authenticators'] as List,
      map['Categories'],
      map['AuthenticatorCategories'],
    );
  }
  if (map['tokens'] is List) return _freeotpPlus(map['tokens'] as List);
  if (map['items'] is List) return _bitwarden(map['items'] as List);
  if (map['shared_secret'] != null && map['account_name'] != null) {
    return [_maFile(map)];
  }
  if (map['entries'] is List) {
    final proton = _protonEntries(map);
    if (proton.isNotEmpty) return proton;
    return _aegis(map['entries'] as List, groups: map['groups']);
  }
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

// ---------------------------------------------------------------------------
// Encrypted backup formats of other apps
// ---------------------------------------------------------------------------

const _wrongPassword = ImportException('That password did not open the backup');

// Returns the decrypted batch when [map] is a known encrypted export, or null
// when it is not one. Throws BackupPasswordRequired when no password was
// given yet.
Future<ImportBatch?> _encryptedJson(
  Map<String, Object?> map,
  String? password,
) async {
  String? app;
  if (map['db'] is String && map['header'] is Map) {
    app = 'Aegis';
  } else if (map['servicesEncrypted'] is String) {
    app = '2FAS';
  } else if (map['salt'] is String &&
      map['content'] is String &&
      map['entries'] == null) {
    app = 'Proton Authenticator';
  } else if (map['encrypted'] == true && map['passwordProtected'] == true) {
    app = 'Bitwarden';
  } else if (map['encrypted'] == true && map['data'] is String) {
    throw const ImportException(
      'This Bitwarden export is locked to its account. Export a password protected file instead',
    );
  }
  if (app == null) return null;
  if (password == null || password.isEmpty) {
    throw BackupPasswordRequired(app: app);
  }
  try {
    return await switch (app) {
      'Aegis' => _aegisDecrypt(map, password),
      '2FAS' => _twofasDecrypt(map, password),
      'Proton Authenticator' => _protonDecrypt(map, password),
      _ => _bitwardenDecrypt(map, password),
    };
  } on SecretBoxAuthenticationError {
    throw _wrongPassword;
  }
}

// Aegis encrypted vault, https://github.com/beemdevelopment/Aegis docs/vault.md:
// scrypt(n,r,p,salt) wraps the master key in a password slot, AES-256-GCM.
Future<ImportBatch> _aegisDecrypt(
  Map<String, Object?> map,
  String password,
) async {
  final header = Map<String, Object?>.from(map['header'] as Map);
  final slots = header['slots'];
  final params = header['params'];
  if (slots is! List || params is! Map) {
    throw const ImportException('That Aegis file is incomplete');
  }
  Map<String, Object?>? passwordSlot;
  for (final slot in slots) {
    if (slot is Map && slot['type'] == 1) {
      passwordSlot = Map<String, Object?>.from(slot);
      break;
    }
  }
  if (passwordSlot == null) {
    throw const ImportException('That Aegis file has no password slot');
  }
  final n = _asInt(passwordSlot['n'], 0);
  final r = _asInt(passwordSlot['r'], 0);
  final p = _asInt(passwordSlot['p'], 0);
  if (n < 2 ||
      n > 1 << 20 ||
      (n & (n - 1)) != 0 ||
      r < 1 ||
      r > 16 ||
      p < 1 ||
      p > 16) {
    throw const ImportException('That Aegis file uses unsupported parameters');
  }
  final salt = hexDecode(passwordSlot['salt']?.toString() ?? '');
  final keyParams = passwordSlot['key_params'];
  if (keyParams is! Map) {
    throw const ImportException('That Aegis file is incomplete');
  }
  final wrapKey = await scryptKey(
    password: password,
    salt: salt,
    n: n,
    r: r,
    p: p,
  );
  final masterKey = await aesGcmOpen(
    key: wrapKey,
    nonce: hexDecode(keyParams['nonce']?.toString() ?? ''),
    ciphertext: hexDecode(passwordSlot['key']?.toString() ?? ''),
    tag: hexDecode(keyParams['tag']?.toString() ?? ''),
  );
  final paramMap = Map<String, Object?>.from(params);
  final content = await aesGcmOpen(
    key: Uint8List.fromList(masterKey),
    nonce: hexDecode(paramMap['nonce']?.toString() ?? ''),
    ciphertext: decodeBase64Loose(map['db']?.toString() ?? ''),
    tag: hexDecode(paramMap['tag']?.toString() ?? ''),
  );
  final decoded = jsonDecode(utf8.decode(content));
  if (decoded is! Map || decoded['entries'] is! List) {
    throw const ImportException('That Aegis file has no accounts');
  }
  return ImportBatch(
    _aegis(decoded['entries'] as List, groups: decoded['groups']),
    const [],
  );
}

// 2FAS encrypted backup: servicesEncrypted is
// base64(ciphertext+tag):base64(salt):base64(iv), PBKDF2-HMAC-SHA256 over
// 10000 rounds, AES-256-GCM. Source: twofas/2fas-android cipher and backup code.
Future<ImportBatch> _twofasDecrypt(
  Map<String, Object?> map,
  String password,
) async {
  final parts = map['servicesEncrypted'].toString().split(':');
  if (parts.length != 3) {
    throw const ImportException('That 2FAS file is incomplete');
  }
  final combined = base64Decode(parts[0]);
  final salt = base64Decode(parts[1]);
  final iv = base64Decode(parts[2]);
  if (salt.length < 8 || salt.length > 1024 || iv.length != 12) {
    throw const ImportException('That 2FAS file is incomplete');
  }
  final key = await pbkdf2Key(
    password: Uint8List.fromList(utf8.encode(password)),
    salt: salt,
    iterations: 10000,
    bits: 256,
  );
  final plain = await aesGcmOpenCombined(
    key: key,
    nonce: iv,
    combined: combined,
  );
  final decoded = jsonDecode(utf8.decode(plain));
  if (decoded is! List) {
    throw const ImportException('That 2FAS file has no accounts');
  }
  final accounts = _twoFas(decoded, groups: map['groups']);
  if (accounts.isEmpty) {
    throw const ImportException('That 2FAS file has no accounts');
  }
  return ImportBatch(accounts, const []);
}

// Proton Authenticator password-protected export:
// protonpass/proton-pass-common proton-authenticator/src/entry/password_exporter.rs.
// Argon2id(19 MiB, 2 iterations, 1 lane) over a 16 byte salt, AES-256-GCM
// with the nonce prepended and a fixed AAD string.
Future<ImportBatch> _protonDecrypt(
  Map<String, Object?> map,
  String password,
) async {
  final version = map['version'];
  if (version != 1 && version != '1' && version != 1.0) {
    throw const ImportException('That Proton backup version is not supported');
  }
  final salt = decodeBase64Loose(map['salt'].toString());
  if (salt.length != 16) {
    throw const ImportException('That Proton backup is incomplete');
  }
  final key = await deriveKey(
    password,
    salt,
    const KdfParams(memory: 19 * 1024, iterations: 2, parallelism: 1),
  );
  final combined = decodeBase64Loose(map['content'].toString());
  if (combined.length < 28) {
    throw const ImportException('That Proton backup is incomplete');
  }
  final plain = await aesGcmOpenCombined(
    key: key,
    nonce: Uint8List.sublistView(combined, 0, 12),
    combined: Uint8List.sublistView(combined, 12),
    aad: utf8.encode('proton.authenticator.export.v1'),
  );
  final decoded = jsonDecode(utf8.decode(plain));
  if (decoded is! Map) {
    throw const ImportException('That Proton backup has no accounts');
  }
  final accounts = _protonEntries(Map<String, Object?>.from(decoded));
  if (accounts.isEmpty) {
    throw const ImportException('That Proton backup has no accounts');
  }
  return ImportBatch(accounts, const []);
}

// Bitwarden password protected export. PBKDF2-HMAC-SHA256 or Argon2id over
// the password with the salt string bytes, HKDF-Expand stretch into enc and
// mac keys, EncString type 2 (AES-256-CBC + HMAC-SHA256).
// Source: bitwarden/sdk-internal crates/bitwarden-exporters encrypted_json.rs.
Future<ImportBatch> _bitwardenDecrypt(
  Map<String, Object?> map,
  String password,
) async {
  final saltText = map['salt']?.toString() ?? '';
  if (saltText.isEmpty) {
    throw const ImportException('That Bitwarden file is incomplete');
  }
  final kdfType = _asInt(map['kdfType'], 0);
  final iterations = _asInt(map['kdfIterations'], 0);
  Uint8List rawKey;
  if (kdfType == 0) {
    if (iterations < 1 || iterations > 5000000) {
      throw const ImportException(
        'That Bitwarden file uses unsupported parameters',
      );
    }
    rawKey = await pbkdf2Key(
      password: Uint8List.fromList(utf8.encode(password)),
      salt: Uint8List.fromList(utf8.encode(saltText)),
      iterations: iterations,
      bits: 256,
    );
  } else if (kdfType == 1) {
    final memory = _asInt(map['kdfMemory'], 0);
    final parallelism = _asInt(map['kdfParallelism'], 0);
    if (iterations < 1 ||
        iterations > 100 ||
        memory < 1 ||
        memory > 256 ||
        parallelism < 1 ||
        parallelism > 8) {
      throw const ImportException(
        'That Bitwarden file uses unsupported parameters',
      );
    }
    final saltHash = await sha256Bytes(utf8.encode(saltText));
    rawKey = await deriveKey(
      password,
      saltHash,
      KdfParams(
        memory: memory * 1024,
        iterations: iterations,
        parallelism: parallelism,
      ),
    );
  } else {
    throw const ImportException(
      'That Bitwarden file uses an unknown key derivation',
    );
  }
  final encKey = await hkdfExpandSha256(key: rawKey, info: 'enc');
  final macKey = await hkdfExpandSha256(key: rawKey, info: 'mac');

  final validation = map['encKeyValidation_DO_NOT_EDIT']?.toString() ?? '';
  try {
    await _bitwardenOpen(validation, encKey, macKey);
  } on ImportException {
    throw _wrongPassword;
  }
  final dataText = await _bitwardenOpen(
    map['data']?.toString() ?? '',
    encKey,
    macKey,
  );
  final decoded = jsonDecode(utf8.decode(dataText));
  final accounts = <Account>[];
  if (decoded is Map && decoded['items'] is List) {
    accounts.addAll(_bitwarden(decoded['items'] as List));
  }
  if (accounts.isEmpty) {
    throw const ImportException(
      'That Bitwarden file has no accounts with codes',
    );
  }
  return ImportBatch(accounts, const []);
}

// Opens one EncString type 2 value: "2.base64(iv)|base64(ct)|base64(mac)".
Future<Uint8List> _bitwardenOpen(
  String encString,
  Uint8List encKey,
  Uint8List macKey,
) async {
  final dot = encString.indexOf('.');
  if (dot != 1 || !encString.startsWith('2')) {
    throw const ImportException(
      'That Bitwarden file uses an unsupported encryption type',
    );
  }
  final parts = encString.substring(2).split('|');
  if (parts.length != 3) {
    throw const ImportException('That Bitwarden file is incomplete');
  }
  final iv = base64Decode(parts[0]);
  final ct = base64Decode(parts[1]);
  final macBytes = base64Decode(parts[2]);
  if (iv.length != 16 || macBytes.length != 32) {
    throw const ImportException('That Bitwarden file is incomplete');
  }
  final hmac = await Hmac.sha256().calculateMac([
    ...iv,
    ...ct,
  ], secretKey: SecretKey(macKey));
  var diff = 0;
  for (var i = 0; i < 32; i++) {
    diff |= hmac.bytes[i] ^ macBytes[i];
  }
  if (diff != 0) throw _wrongPassword;
  return aesCbcOpen(key: encKey, iv: iv, ciphertext: ct);
}

// Stratum strong backup, github.com/stratumauth/app doc/BACKUP_FORMAT.md:
// 16 byte magic, 16 byte salt, 12 byte iv, payload, 16 byte tag.
// Argon2id(64 MiB, 3 iterations, 4 lanes), AES-256-GCM.
Future<Uint8List> _stratumStrongDecrypt(
  Uint8List bytes,
  String password,
) async {
  if (bytes.length < 16 + 16 + 12 + 16) {
    throw const ImportException('That file is truncated');
  }
  final salt = Uint8List.sublistView(bytes, 16, 32);
  final iv = Uint8List.sublistView(bytes, 32, 44);
  final combined = Uint8List.sublistView(bytes, 44);
  try {
    final key = await deriveKey(
      password,
      salt,
      const KdfParams(memory: 64 * 1024, iterations: 3, parallelism: 4),
    );
    return await aesGcmOpenCombined(key: key, nonce: iv, combined: combined);
  } on SecretBoxAuthenticationError {
    throw _wrongPassword;
  }
}

// Stratum legacy backup: magic, 20 byte salt, 16 byte iv, AES-CBC-PKCS7
// payload with PBKDF2-HMAC-SHA1 over 64000 rounds.
Future<Uint8List> _stratumLegacyDecrypt(
  Uint8List bytes,
  String password,
) async {
  if (bytes.length < 16 + 20 + 16 + 16) {
    throw const ImportException('That file is truncated');
  }
  final salt = Uint8List.sublistView(bytes, 16, 36);
  final iv = Uint8List.sublistView(bytes, 36, 52);
  final ct = Uint8List.sublistView(bytes, 52);
  final key = await pbkdf2Key(
    password: Uint8List.fromList(utf8.encode(password)),
    salt: Uint8List.fromList(salt),
    iterations: 64000,
    bits: 256,
    sha1: true,
  );
  try {
    return await aesCbcOpen(
      key: key,
      iv: Uint8List.fromList(iv),
      ciphertext: Uint8List.fromList(ct),
    );
  } catch (_) {
    // the legacy format has no integrity tag, so a padding or shape failure
    // almost always means the password was wrong
    throw _wrongPassword;
  }
}

// andOTP password backups. New format since 0.6.3: iterations as a big
// endian uint32, 12 byte salt, PBKDF2-HMAC-SHA1, then iv 12 bytes and the
// AES-256-GCM ciphertext with tag. The old format uses SHA-256 of the
// password as the key over the same iv/ciphertext/tag layout.
// Reference: github.com/asmw/andOTP-decrypt.
Future<Uint8List> _andotpDecrypt(Uint8List bytes, String password) async {
  final passwordBytes = Uint8List.fromList(utf8.encode(password));
  Object? firstError;
  // new format
  if (bytes.length > 16 + 12 + 16) {
    final iterations = ByteData.sublistView(bytes, 0, 4).getUint32(0);
    if (iterations >= 100 && iterations <= 5000000) {
      final salt = Uint8List.sublistView(bytes, 4, 16);
      final data = Uint8List.sublistView(bytes, 16);
      try {
        final key = await pbkdf2Key(
          password: passwordBytes,
          salt: Uint8List.fromList(salt),
          iterations: iterations,
          bits: 256,
          sha1: true,
        );
        return await aesGcmOpenCombined(
          key: key,
          nonce: Uint8List.sublistView(data, 0, 12),
          combined: Uint8List.sublistView(data, 12),
        );
      } on SecretBoxAuthenticationError catch (error) {
        firstError = error;
      } on FormatException catch (error) {
        firstError = error;
      }
    }
  }
  // old format: everything is iv + ciphertext + tag
  if (bytes.length > 12 + 16) {
    try {
      final digest = await Sha256().hash(passwordBytes);
      final key = Uint8List.fromList(digest.bytes);
      return await aesGcmOpenCombined(
        key: key,
        nonce: Uint8List.sublistView(bytes, 0, 12),
        combined: Uint8List.sublistView(bytes, 12),
      );
    } on SecretBoxAuthenticationError {
      throw _wrongPassword;
    }
  }
  if (firstError is SecretBoxAuthenticationError) throw _wrongPassword;
  throw const ImportException('That file could not be read');
}

// ---------------------------------------------------------------------------
// Plain formats of other apps
// ---------------------------------------------------------------------------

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
  final notes = <String>[];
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
      notes.add('Skipped a link that could not be read');
    }
  }
  return accounts;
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
