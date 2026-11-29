import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';

Future<SteamResponse> steamSend({
  required String method,
  required Uri uri,
  Map<String, String>? headers,
  Uint8List? body,
  String userAgent = 'Sigilbox',
}) {
  throw SteamException(
    'Steam enrollment and confirmations run in the phone and desktop apps',
  );
}
