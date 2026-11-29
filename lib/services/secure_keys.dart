import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sigilbox/crypto/vault_codec.dart';

class SecureKeys {
  SecureKeys({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: false),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
              synchronizable: false,
            ),
            mOptions: MacOsOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
              synchronizable: false,
              usesDataProtectionKeychain: true,
            ),
            wOptions: WindowsOptions(useBackwardCompatibility: false),
          );

  static const _dek = 'sigilbox.dek.v1';
  static const _bio = 'sigilbox.bio.v1';

  final FlutterSecureStorage _storage;

  bool get canHoldKey => !kIsWeb;

  Future<void> writeDek(Uint8List dek) => _write(_dek, dek);

  Future<Uint8List?> readDek() => _read(_dek);

  Future<void> deleteDek() => _storage.delete(key: _dek);

  Future<void> writeBio(Uint8List dek) => _write(_bio, dek);

  Future<Uint8List?> readBio() => _read(_bio);

  Future<void> deleteBio() => _storage.delete(key: _bio);

  Future<void> deleteAll() async {
    await deleteDek();
    await deleteBio();
  }

  Future<void> _write(String key, Uint8List dek) async {
    if (!canHoldKey) return;
    await _storage.write(key: key, value: base64Encode(dek));
  }

  Future<Uint8List?> _read(String key) async {
    if (!canHoldKey) return null;
    final String? raw;
    try {
      raw = await _storage.read(key: key);
    } catch (_) {
      return null;
    }
    if (raw == null || raw.isEmpty) return null;
    final Uint8List bytes;
    try {
      bytes = Uint8List.fromList(base64Decode(raw));
    } on FormatException {
      return null;
    }
    if (bytes.length != 32) {
      wipeBytes(bytes);
      return null;
    }
    return bytes;
  }
}
