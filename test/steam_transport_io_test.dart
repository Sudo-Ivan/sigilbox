import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/steam/steam_transport_io.dart';
import 'package:sigilbox/steam/steam_types.dart';

void main() {
  final servers = <HttpServer>[];

  Future<HttpServer> serve(void Function(HttpRequest) handler) async {
    final server = await HttpServer.bind('localhost', 0);
    server.listen(handler);
    servers.add(server);
    return server;
  }

  tearDownAll(() async {
    for (final server in servers) {
      await server.close(force: true);
    }
  });

  Future<SteamResponse> send(
    HttpServer server, {
    String method = 'GET',
    String path = '/',
    Map<String, String>? headers,
    List<int>? body,
    Duration timeout = const Duration(seconds: 5),
  }) {
    return steamSend(
      method: method,
      uri: Uri.parse('http://localhost:${server.port}$path'),
      headers: headers,
      body: body == null ? null : utf8.encode('$body'),
      allowedScheme: 'http',
      allowedHosts: const {'localhost'},
      timeout: timeout,
    );
  }

  test('same host redirect is followed and headers are carried', () async {
    late int port;
    String? probe;
    final server = await serve((request) {
      if (request.uri.path == '/a') {
        request.response
          ..statusCode = 302
          ..headers.set('location', 'http://localhost:$port/b')
          ..close();
        return;
      }
      probe = request.headers.value('x-probe');
      request.response
        ..write('done')
        ..close();
    });
    port = server.port;
    final response = await send(
      server,
      path: '/a',
      headers: {'x-probe': 'yes'},
    );
    expect(response.status, 200);
    expect(utf8.decode(response.body), 'done');
    expect(probe, 'yes');
  });

  test(
    'redirect to another host is refused and nothing is sent to it',
    () async {
      var hits = 0;
      final other = await serve((request) {
        hits += 1;
        request.response.close();
      });
      final first = await serve((request) {
        request.response
          ..statusCode = 302
          ..headers.set('location', 'http://127.0.0.1:${other.port}/x')
          ..close();
      });
      await expectLater(
        send(first, path: '/a', headers: {'cookie': 'secret'}),
        throwsA(
          isA<SteamException>().having(
            (e) => e.message,
            'message',
            'Steam redirected away from the request',
          ),
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      expect(hits, 0);
    },
  );

  test('at most two redirects are followed', () async {
    late int port;
    final server = await serve((request) {
      final n = int.parse(request.uri.path.substring(1));
      if (n > 5) {
        request.response.close();
        return;
      }
      request.response
        ..statusCode = 302
        ..headers.set('location', 'http://localhost:$port/${n + 1}')
        ..close();
    });
    port = server.port;
    await expectLater(
      send(server, path: '/1'),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message,
          'message',
          'Steam redirected away from the request',
        ),
      ),
    );
  });

  test('303 switches to GET and drops the body', () async {
    late int port;
    String? method;
    String? body;
    final server = await serve((request) async {
      if (request.uri.path == '/a') {
        request.response
          ..statusCode = 303
          ..headers.set('location', 'http://localhost:$port/b')
          ..close();
        return;
      }
      method = request.method;
      body = await utf8.decoder.bind(request).join();
      request.response.close();
    });
    port = server.port;
    final response = await steamSend(
      method: 'POST',
      uri: Uri.parse('http://localhost:$port/a'),
      body: utf8.encode('payload'),
      allowedScheme: 'http',
      allowedHosts: const {'localhost'},
      timeout: const Duration(seconds: 5),
    );
    expect(response.status, 200);
    expect(method, 'GET');
    expect(body, '');
  });

  test('307 keeps the method and the body', () async {
    late int port;
    String? method;
    String? body;
    final server = await serve((request) async {
      if (request.uri.path == '/a') {
        request.response
          ..statusCode = 307
          ..headers.set('location', 'http://localhost:$port/b')
          ..close();
        return;
      }
      method = request.method;
      body = await utf8.decoder.bind(request).join();
      request.response.close();
    });
    port = server.port;
    await steamSend(
      method: 'POST',
      uri: Uri.parse('http://localhost:$port/a'),
      body: utf8.encode('payload'),
      allowedScheme: 'http',
      allowedHosts: const {'localhost'},
      timeout: const Duration(seconds: 5),
    );
    expect(method, 'POST');
    expect(body, 'payload');
  });

  test('responses larger than one megabyte are refused', () async {
    final server = await serve((request) {
      request.response.add(List.filled(2 * 1024 * 1024, 65));
      request.response.close();
    });
    await expectLater(
      send(server),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message,
          'message',
          'Steam response was too large',
        ),
      ),
    );
  });

  test('a stalled server fails as unreachable after the timeout', () async {
    final server = await serve((request) async {
      await Completer<void>().future; // never respond
    });
    await expectLater(
      send(server, timeout: const Duration(milliseconds: 300)),
      throwsA(
        isA<SteamException>().having(
          (e) => e.message,
          'message',
          'Steam could not be reached',
        ),
      ),
    );
  });

  test('non steam hosts and schemes are rejected by default', () async {
    await expectLater(
      steamSend(method: 'GET', uri: Uri.parse('http://example.com/')),
      throwsA(isA<SteamException>()),
    );
    await expectLater(
      steamSend(method: 'GET', uri: Uri.parse('https://example.com/')),
      throwsA(isA<SteamException>()),
    );
    await expectLater(
      steamSend(
        method: 'GET',
        uri: Uri.parse('https://api.steampowered.com.evil.test/'),
      ),
      throwsA(isA<SteamException>()),
    );
  });
}
