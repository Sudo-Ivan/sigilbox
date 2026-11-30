import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/l10n/ui_message.dart';

class FakeSecureStorage extends FlutterSecureStorage {
  final map = <String, String>{};
  bool failWrites = false;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WindowsOptions? wOptions,
    AppleOptions? mOptions,
    WebOptions? webOptions,
  }) async {
    if (failWrites) throw StateError('storage full');
    if (value == null) {
      map.remove(key);
    } else {
      map[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WindowsOptions? wOptions,
    AppleOptions? mOptions,
    WebOptions? webOptions,
  }) async => map[key];

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WindowsOptions? wOptions,
    AppleOptions? mOptions,
    WebOptions? webOptions,
  }) async {
    map.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('written keys round trip', () async {
    final storage = FakeSecureStorage();
    final keys = SecureKeys(storage: storage);
    final dek = Uint8List.fromList(List.generate(32, (i) => i));
    await keys.writeDek(dek);
    expect(await keys.readDek(), dek);
    await keys.writeBio(dek);
    expect(await keys.readBio(), dek);
    await keys.deleteAll();
    expect(await keys.readDek(), isNull);
    expect(await keys.readBio(), isNull);
  });

  test('a key with the wrong length is rejected and wiped', () async {
    final storage = FakeSecureStorage();
    storage.map['sigilbox.dek.v1'] = base64Encode(List.filled(16, 1));
    final keys = SecureKeys(storage: storage);
    expect(await keys.readDek(), isNull);
  });

  test('base64 garbage reads as missing rather than throwing', () async {
    final storage = FakeSecureStorage();
    storage.map['sigilbox.dek.v1'] = '!!!not base64!!!';
    final keys = SecureKeys(storage: storage);
    expect(await keys.readDek(), isNull);
    storage.map['sigilbox.dek.v1'] = '';
    expect(await keys.readDek(), isNull);
  });

  test('write failures propagate so the caller can react', () async {
    final storage = FakeSecureStorage()..failWrites = true;
    final keys = SecureKeys(storage: storage);
    await expectLater(keys.writeDek(Uint8List(32)), throwsStateError);
  });
}
