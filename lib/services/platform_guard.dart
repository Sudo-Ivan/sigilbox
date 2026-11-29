import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/services/yubikey_host.dart';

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
}
