import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/services/yubikey_host.dart';

enum BioError { cancelled, lockout, notEnrolled, keyInvalidated, failed }

class BioStatus {
  const BioStatus({
    required this.available,
    required this.strong,
    required this.enrolled,
    required this.hasKey,
  });

  final bool available;
  final bool strong;
  final bool enrolled;
  final bool hasKey;
}

class BioUnlock {
  const BioUnlock({this.dek, this.error});

  final Uint8List? dek;
  final BioError? error;
}

class PlatformGuard {
  static const _channel = MethodChannel('dev.quad4.sigilbox/guard');

  static bool get supportsSecureFlag =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get supportsLauncherSwitch =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get supportsCamera {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  static bool get supportsHardwareKey {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  static bool get supportsBiometric {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows;
  }

  static Future<void> setSecure(bool on) async {
    if (!supportsSecureFlag) return;
    try {
      await _channel.invokeMethod<void>('setSecure', {'on': on});
    } catch (_) {}
  }

  static Future<void> setLauncher(String which) async {
    if (!supportsLauncherSwitch) return;
    try {
      await _channel.invokeMethod<void>('setLauncher', {'which': which});
    } catch (_) {}
  }

  static Future<void> setAwake(bool on) async {
    if (kIsWeb) return;
    try {
      await _channel.invokeMethod<void>('setAwake', {'on': on});
    } catch (_) {}
  }

  static Future<bool> copySensitive(String text) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('copySensitive', {
            'text': text,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<Uint8List> hardwareHmac(
    Uint8List challenge, {
    int slot = 2,
  }) async {
    final local = await hostHardwareHmac(challenge, slot);
    if (local != null) return Uint8List.fromList(local);
    final value = await _channel.invokeMethod<String>('hardwareHmac', {
      'challenge': base64Encode(challenge),
      'slot': slot,
    });
    if (value == null || value.isEmpty) {
      throw StateError('Hardware key was not read');
    }
    return Uint8List.fromList(base64Decode(value));
  }

  /// android keystore bound biometric unlock. on every other platform these
  /// report unsupported and the legacy secure storage path is used instead.
  static bool get supportsKeystoreBiometric =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static BioError _bioError(Object error) {
    if (error is PlatformException) {
      for (final kind in BioError.values) {
        if (error.code == kind.name) return kind;
      }
    }
    return BioError.failed;
  }

  static Future<BioStatus?> bioStatus() async {
    if (!supportsKeystoreBiometric) return null;
    try {
      final map = await _channel.invokeMapMethod<String, Object?>('bioStatus');
      if (map == null) return null;
      return BioStatus(
        available: map['available'] == true,
        strong: map['strong'] == true,
        enrolled: map['enrolled'] == true,
        hasKey: map['hasKey'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  /// returns null on success or the typed error.
  static Future<BioError?> bioEnroll(Uint8List dek) async {
    if (!supportsKeystoreBiometric) return BioError.failed;
    try {
      final ok = await _channel.invokeMethod<bool>('bioEnroll', {
        'dek': base64Encode(dek),
      });
      return ok == true ? null : BioError.failed;
    } catch (error) {
      return _bioError(error);
    }
  }

  static Future<BioUnlock> bioUnlock() async {
    if (!supportsKeystoreBiometric) {
      return const BioUnlock(error: BioError.failed);
    }
    try {
      final value = await _channel.invokeMethod<String>('bioUnlock');
      if (value == null || value.isEmpty) {
        return const BioUnlock(error: BioError.failed);
      }
      return BioUnlock(dek: Uint8List.fromList(base64Decode(value)));
    } catch (error) {
      return BioUnlock(error: _bioError(error));
    }
  }

  static Future<void> bioClear() async {
    if (!supportsKeystoreBiometric) return;
    try {
      await _channel.invokeMethod<void>('bioClear');
    } catch (_) {}
  }
}
