import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/steam/steam_proto.dart';
import 'package:sigilbox/steam/steam_transport.dart'
    if (dart.library.io) 'package:sigilbox/steam/steam_transport_io.dart';
import 'package:sigilbox/steam/steam_types.dart';

typedef SteamSend = Future<SteamResponse> Function({
  required String method,
  required Uri uri,
  Map<String, String>? headers,
  Uint8List? body,
  String userAgent,
});

// Transport seam: tests replace this with a fake and restore it after.
SteamSend steamSender = steamSend;

const _api = 'https://api.steampowered.com';
const _community = 'https://steamcommunity.com';
const _confirmAgent =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/118.0.0.0 Safari/537.36';

class SteamApi {
  Future<SteamBegin> begin({
    required String username,
    required String password,
  }) async {
    final name = username.trim();
    if (name.isEmpty ||
        name.length > 64 ||
        name.contains(RegExp(r'[\s\x00-\x1f\x7f]'))) {
      throw const SteamException('Account name is not valid');
    }
    if (password.isEmpty || password.length > 128) {
      throw const SteamException('Password is not valid');
    }
    final key = await _rsa(name);
    final encrypted = _encrypt(key.$1, key.$2, utf8.encode(password));
    final body = protoBegin(
      deviceName: 'Sigilbox',
      account: name,
      encryptedPassword: encrypted,
      timestamp: key.$3,
    );
    final raw = await _postProto(
      '/IAuthenticationService/BeginAuthSessionViaCredentials/v1/',
      body,
    );
    return parseBegin(raw);
  }

  Future<void> submitGuard({
    required BigInt clientId,
    required BigInt steamId,
    required String code,
    required SteamGuardKind kind,
  }) async {
    final trimmed = code.trim();
    final type = guardCode(kind);
    if (type == 0 || !RegExp(r'^[A-Za-z0-9]{5}$').hasMatch(trimmed)) {
      throw const SteamException('Steam Guard code is not valid');
    }
    await _postProto(
      '/IAuthenticationService/UpdateAuthSessionWithSteamGuardCode/v1/',
      protoGuard(
        clientId: clientId,
        steamId: steamId,
        code: trimmed,
        kind: type,
      ),
    );
  }

  Future<SteamTokens> poll({
    required BigInt clientId,
    required Uint8List requestId,
  }) async {
    final raw = await _postProto(
      '/IAuthenticationService/PollAuthSessionStatus/v1/',
      protoPoll(clientId: clientId, requestId: requestId),
    );
    return parsePoll(raw);
  }

  Future<SteamMaterial> addAuthenticator({
    required String accessToken,
    required String refreshToken,
    required String steamId,
    required String accountName,
    String? deviceId,
  }) async {
    final id = deviceId ?? newSteamDeviceId();
    if (!RegExp(r'^[A-Za-z0-9:._-]{1,80}$').hasMatch(id)) {
      throw const SteamException('Device id is not valid');
    }
    final sent = await _postService(
      '/ITwoFactorService/AddAuthenticator/v1/',
      protoAddAuthenticator(steamId: BigInt.parse(steamId), deviceId: id),
      accessToken: accessToken,
    );
    _throwLinkError(sent.eresult);
    final added = _parseAdded(sent.body);
    return SteamMaterial(
      name: added.name.isEmpty ? accountName : added.name,
      sharedSecret: added.sharedSecret,
      identitySecret: added.identitySecret,
      revocationCode: added.revocationCode,
      serial: added.serial,
      deviceId: id,
      steamId: steamId,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Future<String> finalize({
    required String accessToken,
    required String steamId,
    required List<int> sharedSecret,
    required String sms,
    String? refreshToken,
    int? unixSeconds,
  }) async {
    final code = sms.trim();
    if (!RegExp(r'^[0-9]{5,8}$').hasMatch(code)) {
      throw const SteamException('SMS code is not valid');
    }
    var token = accessToken;
    var when = unixSeconds ?? await _clock();
    Object? last;
    for (var attempt = 0; attempt < 5; attempt++) {
      final sent = await _postService(
        '/ITwoFactorService/FinalizeAddAuthenticator/v1/',
        protoFinalizeAuthenticator(
          steamId: BigInt.parse(steamId),
          code: generateSteam(secret: sharedSecret, unixSeconds: when),
          time: when,
          activationCode: code,
        ),
        accessToken: token,
      );
      if (sent.eresult == 27 || sent.eresult == 21) {
        final refresh = refreshToken?.trim() ?? '';
        if (refresh.isEmpty || token != accessToken) {
          throw const SteamException(
            'The Steam session expired. Sign in again, then finish the SMS code.',
          );
        }
        token = await refreshAccess(refreshToken: refresh, steamId: steamId);
        continue;
      }
      if (sent.eresult == 89) {
        throw const SteamException('That SMS code was not accepted');
      }
      final result = _parseFinalize(sent.body);
      if (result.wantMore || sent.eresult == 88) {
        when = result.serverTime > when ? result.serverTime : when + 30;
        last = const SteamException(
          'Steam asked for another authenticator code. Try the SMS code again.',
        );
        continue;
      }
      if (sent.eresult != null && sent.eresult != 1) {
        throw SteamException(_eresultMessage(sent.eresult!));
      }
      if (sent.eresult == 1 || result.success || result.status == 1) {
        return token;
      }
      throw const SteamException('Steam did not activate the authenticator');
    }
    if (last is SteamException) throw last;
    throw const SteamException('Steam did not activate the authenticator');
  }

  Future<int> serverTime() async {
    final raw = await _send(
      method: 'POST',
      uri: Uri.parse('$_api/ITwoFactorService/QueryTime/v0001/'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: utf8.encode('steamid=0'),
    );
    final value = _responseMap(raw)['server_time'];
    final time = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
    if (time <= 0) throw const SteamException('Steam did not return the time');
    return time;
  }

  Future<SteamQrLogin> describeQrLogin({
    required String accessToken,
    required String steamId,
    required String challenge,
    String? refreshToken,
  }) async {
    final parsed = parseSteamQr(challenge);
    final id = _steamId(steamId);
    final sent = await _postQr(
      '/IAuthenticationService/GetAuthSessionInfo/v1/',
      protoAuthSessionInfo(parsed.clientId),
      accessToken: accessToken,
      steamId: id,
      refreshToken: refreshToken,
    );
    if (sent.eresult == 2) {
      throw const SteamException(
        'That sign-in QR expired. Refresh it on the other device and scan again.',
      );
    }
    _throwQr(sent.eresult);
    return SteamQrLogin(
      version: parsed.version,
      clientId: parsed.clientId,
      details: parseAuthSessionInfo(sent.body),
      accessToken: sent.token,
    );
  }

  Future<String> decideQrLogin({
    required String accessToken,
    required String steamId,
    required List<int> sharedSecret,
    required int version,
    required BigInt clientId,
    required bool confirm,
    int persistence = 1,
    String? refreshToken,
  }) async {
    final id = _steamId(steamId);
    if (version < 1 || version > 8) {
      throw const SteamException('That QR code is not a Steam sign-in.');
    }
    if (clientId <= BigInt.zero || clientId.bitLength > 64) {
      throw const SteamException('That QR code is not a Steam sign-in.');
    }
    final keep = persistence == 0 ? 0 : 1;
    final signature = steamLoginSignature(
      secret: sharedSecret,
      version: version,
      clientId: clientId,
      steamId: BigInt.parse(id),
    );
    final sent = await _postQr(
      '/IAuthenticationService/UpdateAuthSessionWithMobileConfirmation/v1/',
      protoMobileConfirmation(
        version: version,
        clientId: clientId,
        steamId: BigInt.parse(id),
        signature: signature,
        confirm: confirm,
        persistence: keep,
      ),
      accessToken: accessToken,
      steamId: id,
      refreshToken: refreshToken,
    );
    if (sent.eresult == 2) {
      throw const SteamException('Steam did not accept that sign-in.');
    }
    _throwQr(sent.eresult);
    return sent.token;
  }

  Future<String> refreshAccess({
    required String refreshToken,
    required String steamId,
  }) {
    return _refreshAccess(refreshToken: refreshToken, steamId: steamId);
  }

  Future<List<SteamConfirmation>> confirmations({
    required String steamId,
    required String deviceId,
    required String accessToken,
    required String sessionId,
    required List<int> identitySecret,
    int? unixSeconds,
  }) async {
    final now = unixSeconds ?? await _clock();
    final query = steamConfirmationQuery(
      steamId: steamId,
      deviceId: deviceId,
      key: steamConfirmKey(identitySecret, now, 'conf'),
      unixSeconds: now,
      tag: 'conf',
    );
    final uri = Uri.parse('$_community/mobileconf/getlist')
        .replace(queryParameters: query);
    final raw = await _send(
      method: 'GET',
      uri: uri,
      headers: {
        'Cookie': _cookie(steamId, accessToken, sessionId),
        'Accept-Language': 'en-US,en;q=0.9',
      },
      userAgent: _confirmAgent,
    );
    return _parseList(raw);
  }

  Future<void> decide({
    required String steamId,
    required String deviceId,
    required String accessToken,
    required String sessionId,
    required List<int> identitySecret,
    required String id,
    required String nonce,
    required bool allow,
    int? unixSeconds,
  }) async {
    if (id.isEmpty ||
        nonce.isEmpty ||
        id.length > 64 ||
        nonce.length > 64 ||
        id.contains(RegExp(r'[\r\n;]')) ||
        nonce.contains(RegExp(r'[\r\n;]'))) {
      throw const SteamException('Confirmation is not valid');
    }
    final now = unixSeconds ?? await _clock();
    final query = steamConfirmationQuery(
      steamId: steamId,
      deviceId: deviceId,
      key: steamConfirmKey(identitySecret, now, 'conf'),
      unixSeconds: now,
      tag: 'conf',
    );
    query['op'] = allow ? 'allow' : 'cancel';
    query['cid'] = id;
    query['ck'] = nonce;
    final raw = await _send(
      method: 'GET',
      uri: Uri.parse('$_community/mobileconf/ajaxop')
          .replace(queryParameters: query),
      headers: {
        'Cookie': _cookie(steamId, accessToken, sessionId),
        'Accept-Language': 'en-US,en;q=0.9',
        'Origin': _community,
      },
      userAgent: _confirmAgent,
    );
    final doc = jsonDecode(utf8.decode(raw));
    if (doc is! Map || doc['success'] != true) {
      throw SteamException(
        allow
            ? 'Steam did not allow the confirmation'
            : 'Steam did not deny the confirmation',
      );
    }
  }
}

class SteamSession {
  SteamBegin? beginResult;
  SteamTokens? tokens;
  String accountName = '';

  Future<SteamGuardKind> start(
    SteamApi api,
    String username,
    String password,
  ) async {
    final result = await api.begin(username: username, password: password);
    beginResult = result;
    accountName = username.trim();
    return result.guard;
  }

  Future<void> submit(SteamApi api, String code) async {
    final begun = beginResult;
    if (begun == null) throw const SteamException('Sign-in has not started');
    await api.submitGuard(
      clientId: begun.clientId,
      steamId: begun.steamId,
      code: code,
      kind: begun.guard,
    );
  }

  Future<void> wait(SteamApi api) async {
    final begun = beginResult;
    if (begun == null) throw const SteamException('Sign-in has not started');
    final attempts = begun.guard == SteamGuardKind.approve ? 30 : 6;
    for (var i = 0; i < attempts; i++) {
      if (i > 0) await Future.delayed(begun.interval);
      final polled = await api.poll(
        clientId: begun.clientId,
        requestId: begun.requestId,
      );
      if (polled.accountName.isNotEmpty) accountName = polled.accountName;
      if (polled.access.isNotEmpty) {
        tokens = polled;
        return;
      }
    }
    throw const SteamException(
      'Steam did not finish the sign-in. Approve it in the Steam app, or try again.',
    );
  }
}

SteamQrChallenge parseSteamQr(String raw) {
  final uri = Uri.tryParse(raw.trim());
  final parts = uri?.pathSegments.where((part) => part.isNotEmpty).toList();
  final version = parts == null || parts.length != 3
      ? null
      : int.tryParse(parts[1]);
  final client = parts == null || parts.length != 3
      ? null
      : BigInt.tryParse(parts[2]);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.toLowerCase() != 's.team' ||
      parts == null ||
      parts.length != 3 ||
      parts[0] != 'q' ||
      version == null ||
      version < 1 ||
      version > 8 ||
      client == null ||
      client <= BigInt.zero ||
      client.bitLength > 64) {
    throw const SteamException('That QR code is not a Steam sign-in.');
  }
  return SteamQrChallenge(version: version, clientId: client);
}

Uint8List steamLoginSignature({
  required List<int> secret,
  required int version,
  required BigInt clientId,
  required BigInt steamId,
}) {
  if (secret.isEmpty || secret.length > 128) {
    throw const SteamException('Shared secret is missing');
  }
  if (version < 1 || version > 65535) {
    throw const SteamException('That QR code is not a Steam sign-in.');
  }
  if (clientId <= BigInt.zero ||
      clientId.bitLength > 64 ||
      steamId <= BigInt.zero ||
      steamId.bitLength > 64) {
    throw const SteamException('Steam ID is not valid');
  }
  final data = ByteData(18);
  data.setUint16(0, version, Endian.little);
  _putUint64(data, 2, clientId);
  _putUint64(data, 10, steamId);
  return Uint8List.fromList(
    Hmac(sha256, secret).convert(data.buffer.asUint8List()).bytes,
  );
}

void _putUint64(ByteData data, int offset, BigInt value) {
  final masked = value.toUnsigned(64);
  final low = BigInt.from(0xffffffff);
  data.setUint32(offset, (masked & low).toInt(), Endian.little);
  data.setUint32(offset + 4, (masked >> 32).toInt(), Endian.little);
}

String steamConfirmKey(List<int> secret, int unixSeconds, String tag) {
  if (secret.isEmpty || secret.length > 128) {
    throw const SteamException('Identity secret is missing');
  }
  if (unixSeconds < 0) throw const SteamException('Time is not valid');
  final tagBytes = utf8.encode(tag);
  final clipped = tagBytes.length > 32 ? tagBytes.sublist(0, 32) : tagBytes;
  final payload = Uint8List(8 + clipped.length);
  payload[4] = (unixSeconds >> 24) & 0xff;
  payload[5] = (unixSeconds >> 16) & 0xff;
  payload[6] = (unixSeconds >> 8) & 0xff;
  payload[7] = unixSeconds & 0xff;
  payload.setRange(8, payload.length, clipped);
  return base64Encode(Hmac(sha1, secret).convert(payload).bytes);
}

String newSteamDeviceId() {
  final random = Random.secure();
  final bytes = Uint8List.fromList(
    List.generate(16, (_) => random.nextInt(256)),
  );
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  String hex(int start, int end) => bytes
      .sublist(start, end)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return 'android:${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
}

String newSteamSessionId() {
  final random = Random.secure();
  return List.generate(
    12,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

Map<String, String> steamConfirmationQuery({
  required String steamId,
  required String deviceId,
  required String key,
  required int unixSeconds,
  required String tag,
}) {
  return {
    'p': deviceId,
    'a': steamId,
    'k': key,
    't': '$unixSeconds',
    'm': 'react',
    'tag': tag,
  };
}

String _cookie(String steamId, String access, String sessionId) {
  if (!RegExp(r'^[0-9]{1,20}$').hasMatch(steamId)) {
    throw const SteamException('Steam ID is not valid');
  }
  if (access.isEmpty || access.contains(RegExp(r'[\r\n;]'))) {
    throw const SteamException('Steam session is missing');
  }
  final login =
      'steamLoginSecure=$steamId%7C%7C${Uri.encodeQueryComponent(access)}';
  final session = RegExp(r'^[A-Za-z0-9]{8,64}$').hasMatch(sessionId)
      ? '; sessionid=$sessionId'
      : '';
  return 'steamid=$steamId; $login$session';
}

Future<int> _clock() async {
  try {
    return await SteamApi().serverTime();
  } on SteamException {
    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }
}

Future<(BigInt, BigInt, int)> _rsa(String username) async {
  final uri = Uri.parse(
    '$_api/IAuthenticationService/GetPasswordRSAPublicKey/v1/',
  ).replace(queryParameters: {'account_name': username});
  final raw = await _send(method: 'GET', uri: uri);
  final response = _responseMap(raw);
  final mod = response['publickey_mod']?.toString() ?? '';
  final exp = response['publickey_exp']?.toString() ?? '';
  final stamp = int.tryParse(response['timestamp']?.toString() ?? '');
  if (stamp == null || stamp < 0) {
    throw const SteamException('Steam rejected the sign-in key');
  }
  return (_hex(mod), _hex(exp), stamp);
}

String _encrypt(BigInt modulus, BigInt exponent, List<int> password) {
  if (modulus.bitLength < 2048 || exponent <= BigInt.one) {
    throw const SteamException('Steam rejected the sign-in key');
  }
  final width = (modulus.bitLength + 7) >> 3;
  if (password.length > width - 11) {
    throw const SteamException('Password is too long');
  }
  final encoded = Uint8List(width);
  encoded[1] = 2;
  final pad = width - password.length - 3;
  final random = Random.secure();
  for (var i = 0; i < pad; i++) {
    var byte = 0;
    while (byte == 0) {
      byte = random.nextInt(256);
    }
    encoded[2 + i] = byte;
  }
  encoded.setRange(width - password.length, width, password);
  var hex = encoded.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  final cipher = BigInt.parse(hex, radix: 16).modPow(exponent, modulus);
  hex = cipher.toRadixString(16);
  if (hex.length.isOdd) hex = '0$hex';
  final raw = Uint8List.fromList([
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
  if (raw.length > width) {
    throw const SteamException('Password encryption failed');
  }
  if (raw.length == width) return base64Encode(raw);
  final padded = Uint8List(width);
  padded.setRange(width - raw.length, width, raw);
  return base64Encode(padded);
}

BigInt _hex(String value) {
  if (value.isEmpty ||
      value.length > 1024 ||
      !RegExp(r'^[0-9a-fA-F]+$').hasMatch(value)) {
    throw const SteamException('Steam rejected the sign-in key');
  }
  return BigInt.parse(value, radix: 16);
}

Future<Uint8List> _postProto(String path, Uint8List payload) {
  return _postForm(path, {'input_protobuf_encoded': base64Encode(payload)});
}

Future<String> _refreshAccess({
  required String refreshToken,
  required String steamId,
}) async {
  final raw = await _postForm(
    '/IAuthenticationService/GenerateAccessTokenForApp/v1/',
    {'refresh_token': refreshToken, 'steamid': steamId},
  );
  final token = _responseMap(raw)['access_token']?.toString().trim() ?? '';
  if (token.isEmpty || token.contains(RegExp(r'[\r\n;]'))) {
    throw const SteamException('Steam did not refresh the session');
  }
  return token;
}

Future<({int? eresult, Uint8List body, String token})> _postQr(
  String path,
  Uint8List payload, {
  required String accessToken,
  required String steamId,
  String? refreshToken,
}) async {
  var token = accessToken;
  var refreshed = false;
  while (true) {
    final sent = await _postService(
      path,
      payload,
      accessToken: token,
      expiredAsResult: true,
    );
    final dead = sent.eresult == 21 || sent.eresult == 27;
    if (!dead) return (eresult: sent.eresult, body: sent.body, token: token);
    final refresh = refreshToken?.trim() ?? '';
    if (refreshed || refresh.isEmpty) {
      throw const SteamException(
        'The Steam session expired. Sign in again, then scan the QR code.',
      );
    }
    token = await _refreshAccess(refreshToken: refresh, steamId: steamId);
    refreshed = true;
  }
}

void _throwQr(int? eresult) {
  if (eresult == null || eresult == 1) return;
  if (eresult == 8) {
    throw const SteamException('Steam rejected that sign-in QR.');
  }
  if (eresult == 84 || eresult == 25) {
    throw const SteamException(
      'Steam is rate limiting sign-in approval. Wait and try again.',
    );
  }
  throw SteamException(_eresultMessage(eresult));
}

String _steamId(String steamId) {
  final id = steamId.trim();
  final value = BigInt.tryParse(id);
  if (!RegExp(r'^[0-9]{1,20}$').hasMatch(id) ||
      value == null ||
      value <= BigInt.zero ||
      value.bitLength > 64) {
    throw const SteamException('Steam ID is not valid');
  }
  return id;
}

Future<({int? eresult, Uint8List body})> _postService(
  String path,
  Uint8List payload, {
  required String accessToken,
  bool expiredAsResult = false,
}) async {
  final response = await steamSender(
    method: 'POST',
    uri: Uri.parse('$_api$path')
        .replace(queryParameters: {'access_token': accessToken}),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: utf8.encode(
      Uri(queryParameters: {'input_protobuf_encoded': base64Encode(payload)})
          .query,
    ),
    userAgent: 'Sigilbox',
  );
  if (response.status == 401) {
    if (expiredAsResult) {
      return (eresult: 21, body: Uint8List(0));
    }
    throw const SteamException(
      'The Steam session expired. Sign in again, then finish the SMS code.',
    );
  }
  if (response.status != 200) {
    throw SteamException('Steam rejected the request (${response.status})');
  }
  final header = response.headers['x-eresult'];
  return (
    eresult: header == null || header.isEmpty ? null : int.tryParse(header),
    body: response.body,
  );
}

void _throwLinkError(int? eresult) {
  if (eresult == null || eresult == 1) return;
  if (eresult == 29) {
    throw const SteamException(
      'Steam already has an authenticator on this account. Remove it, or finish its SMS code, then try again.',
    );
  }
  if (eresult == 84 || eresult == 25) {
    throw const SteamException(
      'Steam is rate limiting authenticator setup. Wait and try again.',
    );
  }
  throw SteamException(_eresultMessage(eresult));
}

String _eresultMessage(int eresult) {
  return switch (eresult) {
    2 => 'Steam could not finish that request',
    8 => 'Steam rejected the authenticator request',
    88 => 'The authenticator code did not match. Try again.',
    89 => 'That SMS code was not accepted',
    _ => 'Steam rejected the request ($eresult)',
  };
}

Future<Uint8List> _postForm(String path, Map<String, String> form) {
  return _send(
    method: 'POST',
    uri: Uri.parse('$_api$path'),
    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    body: utf8.encode(Uri(queryParameters: form).query),
  );
}

Future<Uint8List> _send({
  required String method,
  required Uri uri,
  Map<String, String>? headers,
  List<int>? body,
  String userAgent = 'Sigilbox',
}) async {
  final response = await steamSender(
    method: method,
    uri: uri,
    headers: headers,
    body: body == null ? null : Uint8List.fromList(body),
    userAgent: userAgent,
  );
  final result = response.headers['x-eresult'];
  if (result != null && result.isNotEmpty && result != '1') {
    throw SteamException('Steam rejected the request ($result)');
  }
  if (response.status != 200) {
    throw SteamException('Steam rejected the request (${response.status})');
  }
  return response.body;
}

Map<String, Object?> _responseMap(Uint8List raw) {
  final Object? doc;
  try {
    doc = jsonDecode(utf8.decode(raw));
  } on FormatException {
    throw const SteamException('Steam response was rejected');
  }
  if (doc is! Map || doc['response'] is! Map) {
    throw const SteamException('Steam response was rejected');
  }
  return Map<String, Object?>.from(doc['response'] as Map);
}

SteamAdded _parseAdded(Uint8List raw) {
  if (raw.isNotEmpty && raw.first == 0x7b) {
    final response = _responseMap(raw);
    final status = response['status'];
    final code = status is num ? status.toInt() : int.tryParse('$status') ?? 0;
    if (code != 0 && code != 1) {
      throw const SteamException(
        'Steam did not add the authenticator. Remove the old one, or finish its SMS code, then try again.',
      );
    }
    final shared = _b64(response['shared_secret']);
    final identity = _b64(response['identity_secret']);
    if (shared == null || identity == null) {
      throw const SteamException('Steam authenticator response was rejected');
    }
    return SteamAdded(
      sharedSecret: shared,
      identitySecret: identity,
      revocationCode: (response['revocation_code']?.toString() ?? '').trim(),
      serial: _serial(response['serial_number']),
      name: (response['account_name']?.toString() ?? '').trim(),
      serverTime: int.tryParse('${response['server_time']}') ?? 0,
      status: code,
    );
  }
  final added = parseAddedAuthenticator(raw);
  if (added.status != 0 && added.status != 1) {
    throw const SteamException(
      'Steam did not add the authenticator. Remove the old one, or finish its SMS code, then try again.',
    );
  }
  return added;
}

SteamFinalizeResult _parseFinalize(Uint8List raw) {
  if (raw.isEmpty) {
    return SteamFinalizeResult(
      success: false,
      wantMore: false,
      serverTime: 0,
      status: 0,
    );
  }
  if (raw.first == 0x7b) {
    final response = _responseMap(raw);
    final status = response['status'];
    final code = status is num ? status.toInt() : int.tryParse('$status') ?? 0;
    final server = response['server_time'];
    return SteamFinalizeResult(
      success: response['success'] == true || code == 0 || code == 1,
      wantMore: response['want_more'] == true,
      serverTime: server is num ? server.toInt() : int.tryParse('$server') ?? 0,
      status: code,
    );
  }
  return parseFinalizeAuthenticator(raw);
}

List<SteamConfirmation> _parseList(Uint8List raw) {
  final doc = jsonDecode(utf8.decode(raw));
  if (doc is! Map) {
    throw const SteamException(
      'Steam did not return confirmations. Sign in again.',
    );
  }
  if (doc['needauth'] == true) {
    throw const SteamException('Sign in again to load confirmations.');
  }
  if (doc['success'] != true) {
    final message =
        doc['message']?.toString().replaceAll('\n', ' ').trim() ?? '';
    throw SteamException(
      message.isEmpty || message.length > 160
          ? 'Steam did not return confirmations. Sign in again.'
          : message,
    );
  }
  final items = doc['conf'];
  if (items is! List) return const [];
  return [
    for (final item in items)
      if (item is Map)
        SteamConfirmation(
          id: '${item['id'] ?? ''}',
          nonce: '${item['nonce'] ?? ''}',
          creator: '${item['creator_id'] ?? ''}',
          typeName: '${item['type_name'] ?? ''}',
          headline: '${item['headline'] ?? ''}',
          type: item['type'] is num ? (item['type'] as num).toInt() : 0,
        ),
  ].where((item) => item.id.isNotEmpty && item.nonce.isNotEmpty).toList();
}

Uint8List? _b64(Object? value) {
  final text = value?.toString().trim() ?? '';
  if (text.isEmpty) return null;
  try {
    final bytes = base64Decode(text);
    if (bytes.isEmpty || bytes.length > 128) return null;
    return bytes;
  } on FormatException {
    return null;
  }
}

String _serial(Object? value) {
  final text = value?.toString().trim() ?? '';
  if (RegExp(r'^[0-9]{1,32}$').hasMatch(text)) return text;
  return '';
}
