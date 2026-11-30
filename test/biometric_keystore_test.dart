import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';

class MemoryVault implements VaultFile {
  Uint8List? bytes;
  @override
  Future<void> delete() async {
    bytes = null;
  }

  @override
  Future<bool> exists() async => bytes != null;
  @override
  Future<Uint8List?> read() async =>
      bytes == null ? null : Uint8List.fromList(bytes!);
  @override
  Future<void> write(Uint8List v) async {
    bytes = Uint8List.fromList(v);
  }
}

// secure keys backed by a memory map, so tests control exactly what the
// legacy storage holds
class MemoryKeys extends SecureKeys {
  MemoryKeys() : super(storage: const FlutterSecureStorage());
  final map = <String, Uint8List>{};
  @override
  Future<void> deleteAll() async {
    map.clear();
  }

  @override
  Future<void> deleteBio() async {
    map.remove('bio');
  }

  @override
  Future<void> deleteDek() async {
    map.remove('dek');
  }

  @override
  Future<Uint8List?> readBio() async => map['bio'];
  @override
  Future<Uint8List?> readDek() async => map['dek'];
  @override
  Future<void> writeBio(Uint8List dek) async {
    map['bio'] = Uint8List.fromList(dek);
  }

  @override
  Future<void> writeDek(Uint8List dek) async {
    map['dek'] = Uint8List.fromList(dek);
  }
}

class FakeGuard {
  final calls = <String>[];
  bool hasKey = false;
  bool enrollSucceeds = true;
  String? unlockError;
  Uint8List? unlockDek;
  Uint8List? enrolledDek;

  Future<Object?> handle(MethodCall call) async {
    calls.add(call.method);
    switch (call.method) {
      case 'bioStatus':
        return {
          'available': true,
          'strong': true,
          'enrolled': true,
          'hasKey': hasKey,
        };
      case 'bioEnroll':
        if (!enrollSucceeds) {
          throw PlatformException(code: 'cancelled');
        }
        enrolledDek = Uint8List.fromList(
          base64Decode(call.arguments['dek'] as String),
        );
        hasKey = true;
        return true;
      case 'bioUnlock':
        if (unlockError != null) {
          throw PlatformException(code: unlockError!);
        }
        if (unlockDek != null) {
          return base64Encode(unlockDek!);
        }
        throw PlatformException(code: 'notEnrolled');
      case 'bioClear':
        hasKey = false;
        return null;
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeGuard guard;
  const guardChannel = MethodChannel('dev.quad4.sigilbox/guard');
  const localAuthChannel = MethodChannel('plugins.flutter.io/local_auth');

  void mockLocalAuth(bool success) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(localAuthChannel, (call) async {
          if (call.method == 'authenticate') return success;
          if (call.method == 'isDeviceSupported') return true;
          return null;
        });
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    guard = FakeGuard();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(guardChannel, guard.handle);
    mockLocalAuth(true);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(guardChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(localAuthChannel, null);
  });

  Future<(VaultController, MemoryKeys)> createVault({
    String passphrase = 'orbit-lantern-42',
    String factor = 'password',
  }) async {
    final keys = MemoryKeys();
    final controller = VaultController(file: MemoryVault(), keys: keys);
    await controller.create(passphrase: passphrase, factor: factor);
    controller.biometricAvailable = true;
    addTearDown(controller.dispose);
    return (controller, keys);
  }

  Future<void> enableBiometric(VaultController controller) async {
    await controller.updateSettings(
      controller.settings.copyWith(biometric: true),
    );
  }

  test('enabling biometric on android enrolls through the keystore', () async {
    final (controller, _) = await createVault();
    await enableBiometric(controller);
    expect(guard.calls, contains('bioEnroll'));
    expect(guard.enrolledDek, isNotNull);
    expect(guard.enrolledDek, hasLength(32));
  });

  test('disabling biometric clears the keystore blob', () async {
    final (controller, _) = await createVault();
    await enableBiometric(controller);
    guard.calls.clear();
    await controller.updateSettings(
      controller.settings.copyWith(biometric: false),
    );
    expect(guard.calls, contains('bioClear'));
  });

  test('unlock with a keystore wrapped dek opens the vault', () async {
    final (controller, _) = await createVault();
    await enableBiometric(controller);
    guard.unlockDek = guard.enrolledDek;
    controller.lock();
    final result = await controller.unlockBiometric();
    expect(result, UnlockResult.ok);
    expect(controller.session, Session.unlocked);
    // no legacy prompt ran: the keystore prompt is the only one
    expect(guard.calls.where((c) => c == 'bioUnlock'), hasLength(1));
  });

  test('cancel keeps the vault locked without penalty', () async {
    final (controller, _) = await createVault();
    await enableBiometric(controller);
    controller.lock();
    guard.unlockError = 'cancelled';
    final result = await controller.unlockBiometric();
    expect(result, UnlockResult.failed);
    expect(controller.session, Session.locked);
    expect(controller.lockoutSeconds, 0);
  });

  test('lockout maps to its own result', () async {
    final (controller, _) = await createVault();
    await enableBiometric(controller);
    controller.lock();
    guard.unlockError = 'lockout';
    final result = await controller.unlockBiometric();
    expect(result, UnlockResult.biometricLockout);
    expect(controller.session, Session.locked);
  });

  test('keyInvalidated turns biometric off and clears the blob', () async {
    final (controller, _) = await createVault();
    await enableBiometric(controller);
    controller.lock();
    guard.unlockError = 'keyInvalidated';
    guard.hasKey = true;
    final result = await controller.unlockBiometric();
    expect(result, UnlockResult.biometricInvalidated);
    expect(controller.settings.biometric, isFalse);
    expect(guard.calls, contains('bioClear'));
    expect(guard.hasKey, isFalse);
  });

  test(
    'migration: a legacy secure storage copy is enrolled then deleted',
    () async {
      final (controller, keys) = await createVault();
      // simulate a pre-migration install: legacy key present, no keystore blob
      await controller.updateSettings(
        controller.settings.copyWith(biometric: true),
      );
      guard.calls.clear();
      guard.hasKey = false;
      keys.map['bio'] = Uint8List.fromList(List.generate(32, (i) => i + 1));
      // next passphrase unlock triggers the migration enroll
      controller.lock();
      final result = await controller.unlock('orbit-lantern-42');
      expect(result, UnlockResult.ok);
      expect(guard.calls, contains('bioEnroll'));
      expect(
        keys.map['bio'],
        isNull,
        reason: 'legacy copy deleted after enroll',
      );
    },
  );

  test('both copies never survive migration', () async {
    final (controller, keys) = await createVault();
    keys.map['bio'] = Uint8List.fromList(List.generate(32, (i) => i));
    await enableBiometric(controller);
    expect(keys.map['bio'], isNull);
    expect(guard.hasKey, isTrue);
  });

  test(
    'a corrupt blob that yields the wrong dek fails to a locked vault',
    () async {
      final (controller, _) = await createVault();
      await enableBiometric(controller);
      controller.lock();
      guard.unlockDek = Uint8List.fromList(List.generate(32, (i) => 255 - i));
      final result = await controller.unlockBiometric();
      expect(result, UnlockResult.failed);
      expect(controller.session, isNot(Session.unlocked));
      // the corrupt blob is cleared so the next passphrase unlock re-enrolls
      expect(guard.calls, contains('bioClear'));
    },
  );

  test('non-android platforms keep the legacy secure storage copy', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    final (controller, keys) = await createVault();
    await enableBiometric(controller);
    expect(guard.calls.where((c) => c.startsWith('bio')), isEmpty);
    expect(keys.map['bio'], isNotNull);
  });

  test(
    'passphrase-less vault with biometric moves the dek into the keystore',
    () async {
      final (controller, keys) = await createVault(
        passphrase: '',
        factor: 'none',
      );
      await enableBiometric(controller);
      expect(guard.calls, contains('bioEnroll'));
      expect(
        keys.map['dek'],
        isNull,
        reason: 'no plain copy beside the keystore',
      );
    },
  );

  test('passphrase-less vault without biometric keeps the plain dek', () async {
    final (controller, keys) = await createVault(
      passphrase: '',
      factor: 'none',
    );
    expect(keys.map['dek'], isNotNull);
    expect(guard.calls.where((c) => c == 'bioEnroll'), isEmpty);
  });
}
