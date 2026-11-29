import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

const vaultMagic = [0x53, 0x47, 0x58, 0x31];
const duressMarker = 'sigilbox-duress-v1';
const maxVaultBytes = 2 * 1024 * 1024;

const defaultKdfMemory = 19456;
const defaultKdfIterations = 2;
const defaultKdfParallelism = 1;

class KdfParams {
  const KdfParams({
    required this.memory,
    required this.iterations,
    required this.parallelism,
  });

  static const standard = KdfParams(
    memory: defaultKdfMemory,
    iterations: defaultKdfIterations,
    parallelism: defaultKdfParallelism,
  );

  final int memory;
  final int iterations;
  final int parallelism;

  Map<String, Object?> toJson() => {
    'memory': memory,
    'iterations': iterations,
    'parallelism': parallelism,
  };

  static KdfParams fromJson(Map<String, Object?> json) {
    return KdfParams(
      memory: _intRange(json['memory'], 8, 262144, defaultKdfMemory),
      iterations: _intRange(json['iterations'], 1, 16, defaultKdfIterations),
      parallelism: _intRange(json['parallelism'], 1, 8, defaultKdfParallelism),
    );
  }
}

class DuressRecord {
  const DuressRecord({
    required this.params,
    required this.salt,
    required this.wrapNonce,
    required this.wrapped,
  });

  final KdfParams params;
  final Uint8List salt;
  final Uint8List wrapNonce;
  final Uint8List wrapped;

  Map<String, Object?> toJson() => {
    ...params.toJson(),
    'salt': base64Encode(salt),
    'wrapNonce': base64Encode(wrapNonce),
    'wrapped': base64Encode(wrapped),
  };

  static DuressRecord fromJson(Map<String, Object?> json) {
    return DuressRecord(
      params: KdfParams.fromJson(json),
      salt: _b64Sized(json['salt'], 8, 64),
      wrapNonce: _b64Sized(json['wrapNonce'], 12, 12),
      wrapped: _b64Sized(json['wrapped'], 17, 256),
    );
  }
}

class HardwareFactor {
  const HardwareFactor({required this.slot, required this.challenge});

  final int slot;
  final Uint8List challenge;

  Map<String, Object?> toJson() => {
    'slot': slot,
    'challenge': base64Encode(challenge),
  };

  static HardwareFactor? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final slot = _intRange(json['slot'], 1, 2, 2);
    return HardwareFactor(
      slot: slot,
      challenge: _b64Sized(json['challenge'], 1, 64),
    );
  }
}

class VaultHeader {
  const VaultHeader({
    required this.version,
    required this.purpose,
    required this.kdf,
    required this.factor,
    required this.params,
    required this.padSalt,
    this.salt,
    this.wrapNonce,
    this.wrappedKey,
    this.duress,
    this.hardware,
  });

  final int version;
  final String purpose;
  final String kdf;
  final String factor;
  final KdfParams params;
  final Uint8List padSalt;
  final Uint8List? salt;
  final Uint8List? wrapNonce;
  final Uint8List? wrappedKey;
  final DuressRecord? duress;
  final HardwareFactor? hardware;

  bool get hasPassphrase => kdf != 'none';

  VaultHeader copy({DuressRecord? duress, bool clearDuress = false}) {
    return VaultHeader(
      version: version,
      purpose: purpose,
      kdf: kdf,
      factor: factor,
      params: params,
      padSalt: padSalt,
      salt: salt,
      wrapNonce: wrapNonce,
      wrappedKey: wrappedKey,
      duress: clearDuress ? null : (duress ?? this.duress),
      hardware: hardware,
    );
  }

  Map<String, Object?> toJson() => {
    'version': version,
    'purpose': purpose,
    'kdf': kdf,
    'factor': factor,
    'padSalt': base64Encode(padSalt),
    if (hasPassphrase) ...params.toJson(),
    if (salt != null) 'salt': base64Encode(salt!),
    if (wrapNonce != null) 'wrapNonce': base64Encode(wrapNonce!),
    if (wrappedKey != null) 'wrappedKey': base64Encode(wrappedKey!),
    if (duress != null) 'duress': duress!.toJson(),
    if (hardware != null) 'hardware': hardware!.toJson(),
  };

  static VaultHeader fromJson(Map<String, Object?> json) {
    final kdf = json['kdf']?.toString() ?? 'none';
    final duressRaw = json['duress'];
    return VaultHeader(
      version: _asInt(json['version'], 1),
      purpose: json['purpose']?.toString() ?? 'vault',
      kdf: kdf,
      factor:
          json['factor']?.toString() ?? (kdf == 'none' ? 'none' : 'password'),
      params: kdf == 'none' ? KdfParams.standard : KdfParams.fromJson(json),
      padSalt: _b64Sized(json['padSalt'], 8, 64),
      salt: json['salt'] == null ? null : _b64Sized(json['salt'], 8, 64),
      wrapNonce: json['wrapNonce'] == null
          ? null
          : _b64Sized(json['wrapNonce'], 12, 12),
      wrappedKey: json['wrappedKey'] == null
          ? null
          : _b64Sized(json['wrappedKey'], 48, 48),
      duress: duressRaw is Map
          ? DuressRecord.fromJson(Map<String, Object?>.from(duressRaw))
          : null,
      hardware: HardwareFactor.fromJson(json['hardware']),
    );
  }
}

sealed class OpenResult {}

class OpenOk extends OpenResult {
  OpenOk(this.dek, this.payload, this.header);
  final Uint8List dek;
  final Uint8List payload;
  final VaultHeader header;
}

class OpenDuress extends OpenResult {
  OpenDuress(this.header);
  final VaultHeader header;
}

class OpenFailed extends OpenResult {
  OpenFailed(this.header);
  final VaultHeader header;
}

class OpenNeedsHardware extends OpenResult {
  OpenNeedsHardware(this.header);
  final VaultHeader header;
}

class ParsedVault {
  ParsedVault(this.header, this.nonce, this.box);
  final VaultHeader header;
  final Uint8List nonce;
  final Uint8List box;
}

Uint8List randomBytes(int length) {
  final random = Random.secure();
  return Uint8List.fromList(
    List<int>.generate(length, (_) => random.nextInt(256)),
  );
}

void wipeBytes(Uint8List? bytes) {
  if (bytes == null) return;
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = 0;
  }
}

Future<Uint8List> deriveKey(
  String password,
  List<int> salt,
  KdfParams params,
) async {
  final args = <Object>[
    password,
    Uint8List.fromList(salt),
    params.memory,
    params.iterations,
    params.parallelism,
  ];
  try {
    return await Isolate.run(() => _deriveJob(args));
  } on UnsupportedError {
    return _deriveJob(args);
  }
}

Future<Uint8List> _deriveJob(List<Object> args) async {
  final kdf = Argon2id(
    parallelism: args[4] as int,
    memory: args[2] as int,
    iterations: args[3] as int,
    hashLength: 32,
  );
  final key = await kdf.deriveKeyFromPassword(
    password: args[0] as String,
    nonce: args[1] as Uint8List,
  );
  return Uint8List.fromList(await key.extractBytes());
}

Future<Uint8List> sealVault({
  required Uint8List dek,
  required Uint8List payload,
  required String purpose,
  String? passphrase,
  String factor = 'none',
  KdfParams params = KdfParams.standard,
  DuressRecord? duress,
  Uint8List? padSalt,
  HardwareFactor? hardware,
  Uint8List? hardwareMac,
}) async {
  if (dek.length != 32) throw ArgumentError('dek');
  if (hardware != null && (hardwareMac == null || hardwareMac.length != 20)) {
    throw ArgumentError('hardware mac');
  }
  final data = await _encrypt(dek, payload);
  final header = <String, Object?>{
    'version': 1,
    'purpose': purpose,
    'kdf': passphrase == null ? 'none' : 'argon2id',
    'factor': passphrase == null ? 'none' : factor,
    'padSalt': base64Encode(padSalt ?? randomBytes(16)),
    if (duress != null) 'duress': duress.toJson(),
    if (hardware != null) 'hardware': hardware.toJson(),
  };
  if (passphrase != null) {
    final salt = randomBytes(16);
    final argon = await deriveKey(passphrase, salt, params);
    final kek = await _mixHardware(argon, hardwareMac);
    final wrap = await _encrypt(kek, dek);
    wipeBytes(kek);
    header.addAll(params.toJson());
    header['salt'] = base64Encode(salt);
    header['wrapNonce'] = base64Encode(wrap.nonce);
    header['wrappedKey'] = base64Encode(wrap.box);
  }
  return _pack(header, data.nonce, data.box);
}

Future<OpenResult> openWithPassphrase(
  Uint8List file,
  String passphrase, {
  Uint8List? hardwareMac,
}) async {
  final parsed = unpackVault(file);
  final header = parsed.header;
  if (!header.hasPassphrase ||
      header.salt == null ||
      header.wrapNonce == null ||
      header.wrappedKey == null) {
    return OpenFailed(header);
  }
  if (header.hardware != null && hardwareMac == null) {
    final duressHit = await _matchDuress(header, passphrase);
    if (duressHit) return OpenDuress(header);
    return OpenNeedsHardware(header);
  }
  final argon = await deriveKey(passphrase, header.salt!, header.params);
  final kek = await _mixHardware(
    argon,
    header.hardware == null ? null : hardwareMac,
  );
  try {
    final dek = await _decrypt(kek, header.wrapNonce!, header.wrappedKey!);
    wipeBytes(kek);
    if (dek.length != 32) {
      wipeBytes(dek);
      return OpenFailed(header);
    }
    try {
      final payload = await _decrypt(dek, parsed.nonce, parsed.box);
      return OpenOk(dek, payload, header);
    } on SecretBoxAuthenticationError {
      wipeBytes(dek);
      return OpenFailed(header);
    }
  } on SecretBoxAuthenticationError {
    wipeBytes(kek);
  }
  if (await _matchDuress(header, passphrase)) return OpenDuress(header);
  return OpenFailed(header);
}

Future<bool> _matchDuress(VaultHeader header, String passphrase) async {
  final duress = header.duress;
  if (duress != null) {
    final duressKey = await deriveKey(passphrase, duress.salt, duress.params);
    try {
      final clear = await _decrypt(duressKey, duress.wrapNonce, duress.wrapped);
      wipeBytes(duressKey);
      final matched = utf8.decode(clear) == duressMarker;
      wipeBytes(clear);
      return matched;
    } on SecretBoxAuthenticationError {
      wipeBytes(duressKey);
    } on FormatException {
      wipeBytes(duressKey);
    }
    return false;
  }
  final dummy = await deriveKey(passphrase, header.padSalt, header.params);
  wipeBytes(dummy);
  return false;
}

Future<Uint8List> _mixHardware(Uint8List argon, Uint8List? mac) async {
  if (mac == null) return argon;
  if (mac.length != 20) {
    wipeBytes(argon);
    throw ArgumentError('hardware mac');
  }
  final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  final mixed = await hkdf.deriveKey(
    secretKey: SecretKey(argon),
    nonce: mac,
    info: utf8.encode('sigilbox-hardware-v1'),
  );
  wipeBytes(argon);
  return Uint8List.fromList(await mixed.extractBytes());
}

Future<Uint8List> openWithDek(Uint8List file, Uint8List dek) async {
  final parsed = unpackVault(file);
  return _decrypt(dek, parsed.nonce, parsed.box);
}

Future<Uint8List> resealPayload(
  Uint8List file,
  Uint8List dek,
  Uint8List payload,
) async {
  final parsed = unpackVault(file);
  final data = await _encrypt(dek, payload);
  return _pack(parsed.header.toJson(), data.nonce, data.box);
}

Future<DuressRecord> sealDuress(String passphrase, KdfParams params) async {
  final salt = randomBytes(16);
  final kek = await deriveKey(passphrase, salt, params);
  final wrap = await _encrypt(kek, utf8.encode(duressMarker));
  wipeBytes(kek);
  return DuressRecord(
    params: params,
    salt: salt,
    wrapNonce: wrap.nonce,
    wrapped: wrap.box,
  );
}

Uint8List replaceHeader(Uint8List file, VaultHeader header) {
  final parsed = unpackVault(file);
  return _pack(header.toJson(), parsed.nonce, parsed.box);
}

ParsedVault unpackVault(Uint8List bytes) {
  if (bytes.length < 4 + 4 + 12 + 16 || bytes.length > maxVaultBytes) {
    throw const FormatException('bad vault');
  }
  for (var i = 0; i < 4; i++) {
    if (bytes[i] != vaultMagic[i]) throw const FormatException('bad vault');
  }
  final length = ByteData.sublistView(bytes, 4, 8).getUint32(0);
  if (length <= 0 || length > 1024 * 1024) {
    throw const FormatException('bad vault');
  }
  final headerEnd = 8 + length;
  if (headerEnd + 12 + 16 > bytes.length) {
    throw const FormatException('bad vault');
  }
  try {
    final decoded = jsonDecode(utf8.decode(bytes.sublist(8, headerEnd)));
    if (decoded is! Map) throw const FormatException('bad vault');
    final header = VaultHeader.fromJson(Map<String, Object?>.from(decoded));
    return ParsedVault(
      header,
      Uint8List.fromList(bytes.sublist(headerEnd, headerEnd + 12)),
      Uint8List.fromList(bytes.sublist(headerEnd + 12)),
    );
  } on FormatException {
    rethrow;
  } catch (_) {
    throw const FormatException('bad vault');
  }
}

bool looksLikeVault(Uint8List bytes) {
  if (bytes.length < 4) return false;
  for (var i = 0; i < 4; i++) {
    if (bytes[i] != vaultMagic[i]) return false;
  }
  return true;
}

Uint8List _pack(Map<String, Object?> header, Uint8List nonce, Uint8List box) {
  final headerBytes = utf8.encode(jsonEncode(header));
  final out = BytesBuilder(copy: false);
  out.add(vaultMagic);
  final len = ByteData(4)..setUint32(0, headerBytes.length);
  out.add(len.buffer.asUint8List());
  out.add(headerBytes);
  out.add(nonce);
  out.add(box);
  return out.toBytes();
}

class _Sealed {
  _Sealed(this.nonce, this.box);
  final Uint8List nonce;
  final Uint8List box;
}

Future<_Sealed> _encrypt(List<int> key, List<int> clear) async {
  final algorithm = AesGcm.with256bits();
  final secret = await algorithm.newSecretKeyFromBytes(key);
  final box = await algorithm.encrypt(clear, secretKey: secret);
  final packed = Uint8List(box.cipherText.length + box.mac.bytes.length);
  packed.setAll(0, box.cipherText);
  packed.setAll(box.cipherText.length, box.mac.bytes);
  return _Sealed(Uint8List.fromList(box.nonce), packed);
}

Future<Uint8List> _decrypt(
  List<int> key,
  List<int> nonce,
  List<int> box,
) async {
  if (box.length < 17) throw SecretBoxAuthenticationError();
  final split = box.length - 16;
  final algorithm = AesGcm.with256bits();
  final secret = await algorithm.newSecretKeyFromBytes(key);
  final clear = await algorithm.decrypt(
    SecretBox(
      box.sublist(0, split),
      nonce: nonce,
      mac: Mac(box.sublist(split)),
    ),
    secretKey: secret,
  );
  return Uint8List.fromList(clear);
}

Uint8List _b64(Object? value) {
  if (value is! String || value.isEmpty) {
    throw const FormatException('bad vault');
  }
  return Uint8List.fromList(base64Decode(value));
}

int _asInt(Object? value, int fallback) {
  if (value is int) return value;
  if (value is num && value.isFinite) return value.toInt();
  return fallback;
}

int _intRange(Object? value, int min, int max, int fallback) {
  if (value == null) return fallback;
  if (value is! int || value < min || value > max) {
    throw const FormatException('bad vault');
  }
  return value;
}

Uint8List _b64Sized(Object? value, int min, int max) {
  final bytes = _b64(value);
  if (bytes.length < min || bytes.length > max) {
    throw const FormatException('bad vault');
  }
  return bytes;
}
