import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/steam/steam_proto.dart';
import 'package:sigilbox/steam/steam_transport.dart'
    if (dart.library.io) 'package:sigilbox/steam/steam_transport_io.dart';
import 'package:sigilbox/steam/steam_types.dart';

const _api = 'https://api.steampowered.com';
const _community = 'https://steamcommunity.com';
const _mobileAgent =
    'Dalvik/2.1.0 (Linux; U; Android 9; Valve Steam App Version/3)';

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
    final raw = await _postForm('/ITwoFactorService/AddAuthenticator/v1/', {
      'steamid': steamId,
      'authenticator_type': '1',
      'device_identifier': id,
      'sms_phone_id': '1',
      'access_token': accessToken,
    });
    final added = _parseAdded(raw);
    return SteamMaterial(
      name: added.name.isEmpty ? accountName : added.name,
      sharedSecret: added.shared,
      identitySecret: added.identity,
      revocationCode: added.revocation,
      serial: added.serial,
      deviceId: id,
      steamId: steamId,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Future<void> finalize({
    required String accessToken,
    required String steamId,
    required List<int> sharedSecret,
    required String sms,
    DateTime? now,
  }) async {
    final code = sms.trim();
    if (!RegExp(r'^[0-9]{5,8}$').hasMatch(code)) {
      throw const SteamException('SMS code is not valid');
    }
    final start = now ?? DateTime.now();
    Object? last;
    for (var attempt = 0; attempt < 3; attempt++) {
      final when = start.add(Duration(seconds: 30 * attempt));
      final stamp = when.millisecondsSinceEpoch ~/ 1000;
      final raw = await _postForm(
        '/ITwoFactorService/FinalizeAddAuthenticator/v1/',
        {
          'steamid': steamId,
          'authenticator_code': generateSteam(
            secret: sharedSecret,
            unixSeconds: stamp,
          ),
          'authenticator_time': '$stamp',
          'activation_code': code,
          'validate_sms_code': '1',
          'access_token': accessToken,
        },
      );
      final result = _parseFinalize(raw);
      if (result.$1) return;
      if (!result.$2) {
        throw const SteamException('Steam did not activate the authenticator');
      }
      last = const SteamException('Steam asked for another authenticator code');
    }
    if (last is SteamException) throw last;
    throw const SteamException('Steam did not activate the authenticator');
  }

  Future<String> refreshAccess({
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

  Future<List<SteamConfirmation>> confirmations({
    required String steamId,
    required String deviceId,
    required String accessToken,
    required String sessionId,
    required List<int> identitySecret,
    int? unixSeconds,
  }) async {
    final now = unixSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final key = steamConfirmKey(identitySecret, now, 'conf');
    final query = {
      'p': 'android',
      'a': steamId,
      'k': key,
      't': '$now',
      'm': 'android',
      'tag': 'conf',
      'd': deviceId,
    };
    final uri = Uri.parse('$_community/mobileconf/getlist')
        .replace(queryParameters: query);
    final raw = await _send(
      method: 'GET',
      uri: uri,
      headers: {'Cookie': _cookie(steamId, accessToken, sessionId)},
      userAgent: _mobileAgent,
    );
    return _parseList(raw);
  }

  Future<void> decide({
    required String steamId,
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
    final now = unixSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final tag = allow ? 'allow' : 'cancel';
    final key = steamConfirmKey(identitySecret, now, tag);
    final form = {
      'op': allow ? 'allow' : 'cancel',
      'cid': id,
      'ck': nonce,
      'k': key,
      't': '$now',
      'tag': tag,
    };
    final raw = await _send(
      method: 'POST',
      uri: Uri.parse('$_community/mobileconf/ajaxop'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Cookie': _cookie(steamId, accessToken, sessionId),
      },
      body: utf8.encode(Uri(queryParameters: form).query),
      userAgent: _mobileAgent,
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

String _cookie(String steamId, String access, String sessionId) {
  if (!RegExp(r'^[0-9]{1,20}$').hasMatch(steamId)) {
    throw const SteamException('Steam ID is not valid');
  }
  if (access.isEmpty || access.contains(RegExp(r'[\r\n;]'))) {
    throw const SteamException('Steam session is missing');
  }
  if (!RegExp(r'^[A-Za-z0-9]{8,64}$').hasMatch(sessionId)) {
    throw const SteamException('Steam session is missing');
  }
  return 'steamLoginSecure=$steamId%7C%7C${Uri.encodeQueryComponent(access)}; sessionid=$sessionId';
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
  final response = await steamSend(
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
  final doc = jsonDecode(utf8.decode(raw));
  if (doc is! Map || doc['response'] is! Map) {
    throw const SteamException('Steam response was rejected');
  }
  return Map<String, Object?>.from(doc['response'] as Map);
}

({
  String name,
  Uint8List shared,
  Uint8List identity,
  String revocation,
  String serial,
})
_parseAdded(Uint8List raw) {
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
  return (
    name: (response['account_name']?.toString() ?? '').trim(),
    shared: shared,
    identity: identity,
    revocation: (response['revocation_code']?.toString() ?? '').trim(),
    serial: _serial(response['serial_number']),
  );
}

(bool, bool) _parseFinalize(Uint8List raw) {
  final response = _responseMap(raw);
  if (response['want_more'] == true) return (false, true);
  final status = response['status'];
  final code = status is num ? status.toInt() : int.tryParse('$status') ?? -1;
  if (code == 0 || code == 1) return (true, false);
  return (false, false);
}

List<SteamConfirmation> _parseList(Uint8List raw) {
  final doc = jsonDecode(utf8.decode(raw));
  if (doc is! Map || doc['success'] != true) {
    throw const SteamException(
      'Steam did not return confirmations. Sign in again.',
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
