import 'dart:io';
import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';

Future<SteamResponse> steamSend({
  required String method,
  required Uri uri,
  Map<String, String>? headers,
  Uint8List? body,
  String userAgent = 'Sigilbox',
  String allowedScheme = 'https',
  Set<String> allowedHosts = const {
    'api.steampowered.com',
    'steamcommunity.com',
  },
  Duration timeout = const Duration(seconds: 20),
}) async {
  if (uri.scheme != allowedScheme) {
    throw const SteamException('Steam address was rejected');
  }
  if (!allowedHosts.contains(uri.host)) {
    throw const SteamException('Steam address was rejected');
  }
  final client = HttpClient();
  try {
    client.connectionTimeout = timeout;
    client.userAgent = userAgent;
    var target = uri;
    var verb = method;
    Uint8List? payload = body;
    HttpClientResponse? response;
    var follows = 0;
    while (response == null) {
      final request = await client.openUrl(verb, target).timeout(timeout);
      request.followRedirects = false;
      headers?.forEach(request.headers.set);
      if (payload != null) request.add(payload);
      final closed = await request.close().timeout(timeout);
      final status = closed.statusCode;
      final location = closed.headers.value('location');
      final redirect =
          (status == 301 ||
              status == 302 ||
              status == 303 ||
              status == 307 ||
              status == 308) &&
          location != null;
      if (!redirect) {
        response = closed;
        break;
      }
      await closed.drain<void>();
      if (follows >= 2) {
        throw const SteamException('Steam redirected away from the request');
      }
      follows += 1;
      final next = target.resolve(location);
      if (next.scheme != allowedScheme || next.host != uri.host) {
        throw const SteamException('Steam redirected away from the request');
      }
      if (status != 307 && status != 308) {
        verb = 'GET';
        payload = null;
      }
      target = next;
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(timeout)) {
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
