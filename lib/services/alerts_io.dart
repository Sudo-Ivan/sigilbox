import 'dart:io';

import 'package:flutter/services.dart';

const _channel = MethodChannel('dev.quad4.sigilbox/alerts');

Future<bool> requestAlerts() async {
  if (Platform.isLinux) return true;
  if (!Platform.isAndroid && !Platform.isIOS) return false;
  try {
    return await _channel.invokeMethod<bool>('request') ?? false;
  } catch (_) {
    return false;
  }
}

Future<void> showAlert({required String title, required String body}) async {
  final cleanTitle = title.trim();
  final cleanBody = body.trim();
  if (cleanTitle.isEmpty || cleanBody.isEmpty) return;
  if (Platform.isLinux) {
    try {
      await Process.run('notify-send', [
        '-a',
        'Sigilbox',
        '--',
        cleanTitle.length > 60 ? cleanTitle.substring(0, 60) : cleanTitle,
        cleanBody.length > 160 ? cleanBody.substring(0, 160) : cleanBody,
      ]);
    } catch (_) {}
    return;
  }
  if (!Platform.isAndroid && !Platform.isIOS) return;
  try {
    await _channel.invokeMethod<void>('show', {
      'id': 7101,
      'title': cleanTitle.length > 60
          ? cleanTitle.substring(0, 60)
          : cleanTitle,
      'body': cleanBody.length > 160 ? cleanBody.substring(0, 160) : cleanBody,
    });
  } catch (_) {}
}
