import 'dart:io';

import 'package:sigilbox/services/yubikey_linux.dart';

Future<List<int>?> hostHardwareHmac(List<int> challenge, int slot) {
  if (!Platform.isLinux) return Future<List<int>?>.value(null);
  return linuxHardwareHmac(challenge, slot);
}
