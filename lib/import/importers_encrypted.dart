part of 'importers.dart';

const _wrongPassword = ImportException(UiMessage('importWrongPassword'));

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
    throw const ImportException(UiMessage('importBitwardenLocked'));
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
    throw const ImportException(UiMessage('importAegisIncomplete'));
  }
  Map<String, Object?>? passwordSlot;
  for (final slot in slots) {
    if (slot is Map && slot['type'] == 1) {
      passwordSlot = Map<String, Object?>.from(slot);
      break;
    }
  }
  if (passwordSlot == null) {
    throw const ImportException(UiMessage('importAegisNoSlot'));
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
    throw const ImportException(UiMessage('importAegisUnsupported'));
  }
  final salt = hexDecode(passwordSlot['salt']?.toString() ?? '');
  final keyParams = passwordSlot['key_params'];
  if (keyParams is! Map) {
    throw const ImportException(UiMessage('importAegisIncomplete'));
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
    throw const ImportException(UiMessage('importAegisNoAccounts'));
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
    throw const ImportException(UiMessage('importTwofasIncomplete'));
  }
  final combined = base64Decode(parts[0]);
  final salt = base64Decode(parts[1]);
  final iv = base64Decode(parts[2]);
  if (salt.length < 8 || salt.length > 1024 || iv.length != 12) {
    throw const ImportException(UiMessage('importTwofasIncomplete'));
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
    throw const ImportException(UiMessage('importTwofasNoAccounts'));
  }
  final accounts = _twoFas(decoded, groups: map['groups']);
  if (accounts.isEmpty) {
    throw const ImportException(UiMessage('importTwofasNoAccounts'));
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
    throw const ImportException(UiMessage('importProtonVersion'));
  }
  final salt = decodeBase64Loose(map['salt'].toString());
  if (salt.length != 16) {
    throw const ImportException(UiMessage('importProtonIncomplete'));
  }
  final key = await deriveKey(
    password,
    salt,
    const KdfParams(memory: 19 * 1024, iterations: 2, parallelism: 1),
  );
  final combined = decodeBase64Loose(map['content'].toString());
  if (combined.length < 28) {
    throw const ImportException(UiMessage('importProtonIncomplete'));
  }
  final plain = await aesGcmOpenCombined(
    key: key,
    nonce: Uint8List.sublistView(combined, 0, 12),
    combined: Uint8List.sublistView(combined, 12),
    aad: utf8.encode('proton.authenticator.export.v1'),
  );
  final decoded = jsonDecode(utf8.decode(plain));
  if (decoded is! Map) {
    throw const ImportException(UiMessage('importProtonNoAccounts'));
  }
  final accounts = _protonEntries(Map<String, Object?>.from(decoded));
  if (accounts.isEmpty) {
    throw const ImportException(UiMessage('importProtonNoAccounts'));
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
    throw const ImportException(UiMessage('importBitwardenIncomplete'));
  }
  final kdfType = _asInt(map['kdfType'], 0);
  final iterations = _asInt(map['kdfIterations'], 0);
  Uint8List rawKey;
  if (kdfType == 0) {
    if (iterations < 1 || iterations > 5000000) {
      throw const ImportException(UiMessage('importBitwardenUnsupported'));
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
      throw const ImportException(UiMessage('importBitwardenUnsupported'));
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
    throw const ImportException(UiMessage('importBitwardenUnknownKdf'));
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
    throw const ImportException(UiMessage('importBitwardenNoCodes'));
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
    throw const ImportException(UiMessage('importBitwardenEncType'));
  }
  final parts = encString.substring(2).split('|');
  if (parts.length != 3) {
    throw const ImportException(UiMessage('importBitwardenIncomplete'));
  }
  final iv = base64Decode(parts[0]);
  final ct = base64Decode(parts[1]);
  final macBytes = base64Decode(parts[2]);
  if (iv.length != 16 || macBytes.length != 32) {
    throw const ImportException(UiMessage('importBitwardenIncomplete'));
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
    throw const ImportException(UiMessage('importTruncated'));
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
    throw const ImportException(UiMessage('importTruncated'));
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
  throw const ImportException(UiMessage('importUnreadable'));
}

// ---------------------------------------------------------------------------
// Plain formats of other apps
// ---------------------------------------------------------------------------
