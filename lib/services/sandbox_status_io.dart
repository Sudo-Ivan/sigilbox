import 'dart:io';

import 'package:flutter/services.dart';
import 'package:sigilbox/services/sandbox_status.dart';

const _channel = MethodChannel('dev.quad4.sigilbox/sandbox');

Future<SandboxStatus?> readSandboxStatus() async {
  if (!Platform.isLinux) return null;
  try {
    final map = await _channel.invokeMapMethod<String, Object?>('status');
    if (map == null) return null;
    return SandboxStatus(
      landlock: map['landlock'] == true,
      abi: map['abi'] is int ? map['abi'] as int : 0,
      noNewPrivs: map['noNewPrivs'] == true,
      dumpable: map['dumpable'] == true,
      reason: map['reason'] is String ? map['reason'] as String : '',
    );
  } catch (_) {
    return null;
  }
}
