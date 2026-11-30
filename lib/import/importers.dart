import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:sigilbox/crypto/base32.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/import/external_crypto.dart';
import 'package:sigilbox/import/qr_image.dart';
import 'package:sigilbox/import/scrypt.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/l10n/ui_message.dart';

part 'importers_encrypted.dart';
part 'importers_entries.dart';
part 'importers_uri.dart';

class ImportException implements Exception {
  const ImportException(this.message);
  final UiMessage message;
  @override
  String toString() => 'ImportException(${message.code})';
}

class BackupPasswordRequired implements Exception {
  const BackupPasswordRequired({this.app});
  // which app the encrypted file came from, when detection can tell
  final String? app;
}

class ImportBatch {
  const ImportBatch(this.accounts, this.notes);
  final List<Account> accounts;
  final List<UiMessage> notes;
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
      throw const ImportException(UiMessage('importTooMany'));
    }
    return batch;
  } on ImportException {
    rethrow;
  } on BackupPasswordRequired {
    rethrow;
  } on FormatException {
    throw const ImportException(UiMessage('importUnreadable'));
  } on RangeError {
    throw const ImportException(UiMessage('importUnreadable'));
  } on TypeError {
    throw const ImportException(UiMessage('importUnreadable'));
  } on ArgumentError {
    throw const ImportException(UiMessage('importUnreadable'));
  } on StateError {
    throw const ImportException(UiMessage('importUnreadable'));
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
    throw const ImportException(UiMessage('importFileTooLarge'));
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
        throw const ImportException(UiMessage('importNeedsHardwareKey'));
      }
      opened = await openWithPassphrase(bytes, password, hardwareMac: mac);
    }
    if (opened is! OpenOk) {
      throw const ImportException(UiMessage('importWrongPassword'));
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
  if (text.isEmpty) throw const ImportException(UiMessage('importFileEmpty'));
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
    throw const ImportException(UiMessage('importImageTooLarge'));
  }
  final strings = await decodeQrStrings(bytes);
  if (strings.isEmpty) {
    throw const ImportException(UiMessage('importNoQr'));
  }
  final accounts = <Account>[];
  final notes = <UiMessage>[];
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
    throw const ImportException(UiMessage('importQrNotAccount'));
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
    throw const ImportException(UiMessage('importWrongPassword'));
  }
  final decoded = jsonDecode(text);
  if (kind == 'andOTP') {
    if (decoded is! List) {
      throw const ImportException(UiMessage('importWrongPassword'));
    }
    final accounts = _andotpEntries(decoded);
    if (accounts.isEmpty) {
      throw const ImportException(UiMessage('importWrongPassword'));
    }
    return ImportBatch(accounts, const []);
  }
  return _fromJson(decoded);
}

ImportBatch _accountsFromPayload(Uint8List payload) {
  final decoded = jsonDecode(utf8.decode(payload));
  if (decoded is! Map) {
    throw const ImportException(UiMessage('importBackupNoAccounts'));
  }
  return _fromJson(decoded);
}

ImportBatch _fromText(String text) {
  final accounts = <Account>[];
  final notes = <UiMessage>[];
  final matches = RegExp(
    r'otpauth(?:-migration)?://\S+',
    caseSensitive: false,
  ).allMatches(text);
  if (matches.isEmpty) {
    throw const ImportException(UiMessage('importFormatUnsupported'));
  }
  for (final match in matches) {
    try {
      accounts.addAll(_fromUri(match.group(0)!));
    } on ImportException catch (error) {
      notes.add(error.message);
    } on FormatException {
      notes.add(const UiMessage('importLinkSkipped'));
    }
  }
  if (accounts.isEmpty) {
    throw const ImportException(UiMessage('importNoLinks'));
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
    if (accounts.isEmpty) {
      throw const ImportException(UiMessage('importNoAccounts'));
    }
    return ImportBatch(accounts, const []);
  }
  if (decoded is Map) {
    final map = Map<String, Object?>.from(decoded);
    final accounts = _fromMap(map);
    if (accounts.isEmpty) {
      throw const ImportException(UiMessage('importNoAccounts'));
    }
    return ImportBatch(accounts, const []);
  }
  throw const ImportException(UiMessage('importNoAccounts'));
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
