import 'package:sigilbox/l10n/ui_message.dart';

import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';

Future<SteamResponse> steamSend({
  required String method,
  required Uri uri,
  Map<String, String>? headers,
  Uint8List? body,
  String userAgent = 'Sigilbox',
}) {
  throw const SteamException(UiMessage('steamNativeOnly'));
}
