import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/services/vault_backend.dart';

VaultFile createVaultFile() => PrefsVaultFile();

class PrefsVaultFile implements VaultFile {
  static const _key = 'sigilbox.vault.v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<bool> exists() async => (await _prefs).containsKey(_key);

  @override
  Future<Uint8List?> read() async {
    final raw = (await _prefs).getString(_key);
    if (raw == null) return null;
    return Uint8List.fromList(base64Decode(raw));
  }

  @override
  Future<void> write(Uint8List bytes) async {
    await (await _prefs).setString(_key, base64Encode(bytes));
  }

  @override
  Future<void> delete() async {
    await (await _prefs).remove(_key);
  }
}
