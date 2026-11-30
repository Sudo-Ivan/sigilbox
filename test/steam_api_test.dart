import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/steam/steam_api.dart';
import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/l10n/ui_message.dart';

void main() {
  final originalSender = steamSender;
  final sent = <Map<String, Object?>>[];
  SteamResponse Function()? responder;

  Future<SteamResponse> fake({
    required String method,
    required Uri uri,
    Map<String, String>? headers,
    Uint8List? body,
    String userAgent = 'Sigilbox',
  }) async {
    sent.add({'method': method, 'uri': uri, 'headers': headers, 'body': body});
    return responder!();
  }

  setUp(() {
    sent.clear();
    steamSender = fake;
    responder = () => SteamResponse(
      200,
      const {},
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'response': {'server_time': 1234567890},
          }),
        ),
      ),
    );
  });

  tearDown(() {
    steamSender = originalSender;
  });

  test('server time request is built as a signed form post', () async {
    final time = await SteamApi().serverTime();
    expect(time, 1234567890);
    final request = sent.single;
    expect(request['method'], 'POST');
    final uri = request['uri'] as Uri;
    expect(uri.host, 'api.steampowered.com');
    expect(uri.scheme, 'https');
    expect(uri.path, '/ITwoFactorService/QueryTime/v0001/');
    expect(
      (request['headers'] as Map)['Content-Type'],
      'application/x-www-form-urlencoded',
    );
    expect(utf8.decode(request['body'] as Uint8List), 'steamid=0');
  });

  test('a valid eresult header other than one fails the request', () async {
    responder = () => SteamResponse(200, const {
      'x-eresult': '2',
    }, Uint8List.fromList(utf8.encode('{}')));
    await expectLater(
      SteamApi().serverTime(),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamRequestRejected',
        ),
      ),
    );
  });

  test('eresult one is treated as success', () async {
    responder = () => SteamResponse(
      200,
      const {'x-eresult': '1'},
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'response': {'server_time': 42},
          }),
        ),
      ),
    );
    expect(await SteamApi().serverTime(), 42);
  });

  test('a non 200 status maps to a plain rejection', () async {
    responder = () => SteamResponse(500, const {}, Uint8List(0));
    await expectLater(
      SteamApi().serverTime(),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamRequestRejected',
        ),
      ),
    );
  });

  test('malformed json is a rejection not a raw format error', () async {
    responder = () => SteamResponse(
      200,
      const {},
      Uint8List.fromList(utf8.encode('not json')),
    );
    await expectLater(SteamApi().serverTime(), throwsA(isA<SteamException>()));
    responder = () => SteamResponse(
      200,
      const {},
      Uint8List.fromList(utf8.encode(jsonEncode({'other': 1}))),
    );
    await expectLater(
      SteamApi().serverTime(),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamResponseRejected',
        ),
      ),
    );
  });

  test('a zero or missing server time is a clean failure', () async {
    responder = () => SteamResponse(
      200,
      const {},
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'response': {'server_time': 0},
          }),
        ),
      ),
    );
    await expectLater(
      SteamApi().serverTime(),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamTimeMissing',
        ),
      ),
    );
  });

  test('begin rejects bad account names before any network use', () async {
    await expectLater(
      SteamApi().begin(username: '', password: 'x'),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamAccountInvalid',
        ),
      ),
    );
    await expectLater(
      SteamApi().begin(username: 'has space', password: 'x'),
      throwsA(isA<SteamException>()),
    );
    await expectLater(
      SteamApi().begin(username: 'ivan', password: ''),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamPasswordInvalid',
        ),
      ),
    );
    expect(sent, isEmpty);
  });

  test('guard codes must be exactly five alphanumeric characters', () async {
    for (final bad in ['', 'abc', 'abcde1', 'ab!de']) {
      await expectLater(
        SteamApi().submitGuard(
          clientId: BigInt.one,
          steamId: BigInt.one,
          code: bad,
          kind: SteamGuardKind.email,
        ),
        throwsA(isA<SteamException>()),
      );
    }
    expect(sent, isEmpty);
  });

  test('steam id validation rejects junk before network use', () async {
    for (final bad in ['', 'abc', '-1', '0', '1' * 21]) {
      await expectLater(
        SteamApi().describeQrLogin(
          accessToken: 'token',
          steamId: bad,
          challenge: 'steam://1/12345',
        ),
        throwsA(isA<SteamException>()),
      );
    }
    expect(sent, isEmpty);
  });

  test('refresh access builds the form with the refresh token', () async {
    responder = () => SteamResponse(
      200,
      const {},
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'response': {'access_token': 'fresh', 'refresh_token': 'keep'},
          }),
        ),
      ),
    );
    final token = await SteamApi().refreshAccess(
      refreshToken: 'abc',
      steamId: '76561198000000000',
    );
    expect(token, 'fresh');
    final request = sent.single;
    final body = utf8.decode(request['body'] as Uint8List);
    expect(body, contains('refresh_token=abc'));
    expect((request['uri'] as Uri).path, contains('GenerateAccessTokenForApp'));
  });

  test('transport failures pass through as steam exceptions', () async {
    steamSender = ({
      required String method,
      required Uri uri,
      Map<String, String>? headers,
      Uint8List? body,
      String userAgent = 'Sigilbox',
    }) => throw const SteamException(UiMessage('steamUnreachableGeneric'));
    await expectLater(
      SteamApi().serverTime(),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message.code,
          'code',
          'steamUnreachableGeneric',
        ),
      ),
    );
  });
}
