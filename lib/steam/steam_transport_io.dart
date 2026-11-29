import 'dart:io';
import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';

Future<SteamResponse> steamSend({
  required String method,
  required Uri uri,
  Map<String, String>? headers,
  Uint8List? body,
  String userAgent = 'Sigilbox',
}) async {
  if (uri.scheme != 'https') {
    throw const SteamException('Steam address was rejected');
  }
  if (uri.host != 'api.steampowered.com' && uri.host != 'steamcommunity.com') {
    throw const SteamException('Steam address was rejected');
  }
  final client = HttpClient();
  try {
    client.connectionTimeout = const Duration(seconds: 20);
    client.userAgent = userAgent;
    final request = await client
        .openUrl(method, uri)
        .timeout(const Duration(seconds: 20));
    request.followRedirects = true;
    request.maxRedirects = 2;
    headers?.forEach(request.headers.set);
    if (body != null) request.add(body);
    final response = await request.close().timeout(const Duration(seconds: 20));
    for (final hop in response.redirects) {
      final location = hop.location;
      if (location.scheme != 'https' || location.host != uri.host) {
        throw const SteamException('Steam redirected away from the request');
      }
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(const Duration(seconds: 20))) {
      if (builder.length + chunk.length > (1 << 20)) {
        throw const SteamException('Steam response was too large');
      }
      builder.add(chunk);
    }
    final headerMap = <String, String>{};
    response.headers.forEach((name, values) {
      if (values.isNotEmpty) headerMap[name.toLowerCase()] = values.first;
    });
    return SteamResponse(response.statusCode, headerMap, builder.toBytes());
  } on SteamException {
    rethrow;
  } catch (_) {
    throw const SteamException('Steam could not be reached');
  } finally {
    client.close(force: true);
  }
}
