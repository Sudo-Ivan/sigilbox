import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/state/vault_controller.dart';

class DesktopTray {
  static const _channel = MethodChannel('dev.quad4.sigilbox/tray');

  static Future<void> attach(VaultController controller) async {
    if (kIsWeb) return;
    final desktop =
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows;
    if (!desktop) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'lock') controller.lock();
    });
    try {
      final data = await rootBundle.load('assets/brand/mark.png');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 32,
        targetHeight: 32,
      );
      final frame = await codec.getNextFrame();
      final raw = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      final width = frame.image.width;
      final height = frame.image.height;
      frame.image.dispose();
      if (raw == null) return;
      await _channel.invokeMethod<void>('setIcon', {
        'width': width,
        'height': height,
        'rgba': raw.buffer.asUint8List(),
      });
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }
}
