import 'dart:io';
import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/l10n/ui_message.dart';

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
    throw const SteamException(UiMessage('steamAddressRejected'));
  }
  if (!allowedHosts.contains(uri.host)) {
    throw const SteamException(UiMessage('steamAddressRejected'));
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
        throw const SteamException(UiMessage('steamRedirectRejected'));
      }
      follows += 1;
      final next = target.resolve(location);
      if (next.scheme != allowedScheme || next.host != uri.host) {
        throw const SteamException(UiMessage('steamRedirectRejected'));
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
        throw const SteamException(UiMessage('steamResponseTooLarge'));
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
    throw const SteamException(UiMessage('steamUnreachableGeneric'));
  } finally {
    client.close(force: true);
  }
}
