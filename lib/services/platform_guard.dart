import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PlatformGuard {
  static const _channel = MethodChannel('dev.quad4.sigilbox/guard');

  static bool get supportsSecureFlag => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get supportsLauncherSwitch => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get supportsCamera {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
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
}
