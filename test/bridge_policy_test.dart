import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_policy.dart';

void main() {
  BridgeRequest req({
    bool linked = true,
    bool hotp = false,
    String scheme = 'https',
    String host = 'example.com',
  }) => BridgeRequest(host: host, scheme: scheme, linked: linked, isHotp: hotp);

  BridgeState state({
    Comfort comfort = Comfort.ask,
    bool unlocked = true,
    bool active = true,
    bool rate = false,
  }) => BridgeState(
    comfort: comfort,
    vaultUnlocked: unlocked,
    appActive: active,
    rateLimited: rate,
  );

  group('comfort levels', () {
    test('ask always prompts', () {
      expect(
        decide(req(), state(comfort: Comfort.ask)).verdict,
        BridgeVerdict.prompt,
      );
    });
    test('active allows when app active', () {
      expect(
        decide(req(), state(comfort: Comfort.active)).verdict,
        BridgeVerdict.allow,
      );
    });
    test('active denies when app inactive', () {
      final d = decide(req(), state(comfort: Comfort.active, active: false));
      expect(d.verdict, BridgeVerdict.deny);
      expect(d.reason, BridgeDenyReason.inactive);
    });
    test('unlocked allows in background', () {
      expect(
        decide(req(), state(comfort: Comfort.unlocked, active: false)).verdict,
        BridgeVerdict.allow,
      );
    });
  });

  group('always rules', () {
    test('locked vault denies', () {
      for (final c in Comfort.values) {
        final d = decide(req(), state(comfort: c, unlocked: false));
        expect(d.reason, BridgeDenyReason.locked);
      }
    });
    test('unlinked denies regardless of comfort', () {
      for (final c in Comfort.values) {
        expect(
          decide(req(linked: false), state(comfort: c)).reason,
          BridgeDenyReason.unlinked,
        );
      }
    });
    test('rate limited denies regardless of comfort', () {
      for (final c in Comfort.values) {
        expect(
          decide(req(), state(comfort: c, rate: true)).reason,
          BridgeDenyReason.rate,
        );
      }
    });
    test('hotp always prompts even at unlocked comfort', () {
      expect(
        decide(req(hotp: true), state(comfort: Comfort.unlocked)).verdict,
        BridgeVerdict.prompt,
      );
    });
    test('http denied for normal hosts', () {
      expect(
        decide(req(scheme: 'http'), state(comfort: Comfort.unlocked)).reason,
        BridgeDenyReason.unlinked,
      );
    });
    test('http allowed for localhost', () {
      expect(
        decide(
          req(scheme: 'http', host: 'localhost'),
          state(comfort: Comfort.unlocked),
        ).verdict,
        BridgeVerdict.allow,
      );
      expect(
        decide(
          req(scheme: 'http', host: '127.0.0.1'),
          state(comfort: Comfort.unlocked),
        ).verdict,
        BridgeVerdict.allow,
      );
    });
    test('denied order: locked before unlinked before rate', () {
      final d = decide(req(linked: false), state(unlocked: false, rate: true));
      expect(d.reason, BridgeDenyReason.locked);
    });
  });

  group('host matching', () {
    test('exact match', () {
      expect(hostMatches('example.com', 'example.com'), isTrue);
    });
    test('subdomain match', () {
      expect(hostMatches('example.com', 'login.example.com'), isTrue);
      expect(hostMatches('example.com', 'a.b.example.com'), isTrue);
    });
    test('no partial suffix match', () {
      expect(hostMatches('example.com', 'notexample.com'), isFalse);
      expect(hostMatches('example.com', 'example.com.evil.net'), isFalse);
      expect(hostMatches('ample.com', 'example.com'), isFalse);
    });
    test('case and trailing dot normalized', () {
      expect(hostMatches('Example.COM', 'EXAMPLE.com.'), isTrue);
    });
    test('empty never matches', () {
      expect(hostMatches('', 'example.com'), isFalse);
      expect(hostMatches('example.com', ''), isFalse);
    });
  });

  group('origin parsing', () {
    test('ports are ignored', () {
      final origin = parseOrigin('https://example.com:8443');
      expect(origin, isNotNull);
      expect(origin!.host, 'example.com');
      expect(hostMatches('example.com', origin.host), isTrue);
    });
    test('rejects non http(s)', () {
      expect(parseOrigin('ftp://example.com'), isNull);
      expect(parseOrigin('file:///etc/passwd'), isNull);
      expect(parseOrigin('chrome-extension://abc'), isNull);
    });
    test('rejects missing host', () {
      expect(parseOrigin('https://'), isNull);
    });
  });

  group('punycode and lookalikes', () {
    test('punycode round trips german umlauts', () {
      final ascii = hostToAscii('münchen.de');
      expect(ascii, 'xn--mnchen-3ya.de');
      expect(hostToUnicode(ascii), 'münchen.de');
    });
    test('ascii passes through unchanged', () {
      expect(hostToAscii('example.com'), 'example.com');
    });
    test('cyrillic host warns', () {
      expect(hostNeedsLookalikeWarning('p\u0430ypal.com'), isTrue);
    });
    test('mixed script warns', () {
      expect(hostNeedsLookalikeWarning('pay\u0440al.com'), isTrue);
    });
    test('plain ascii does not warn', () {
      expect(hostNeedsLookalikeWarning('paypal.com'), isFalse);
    });
    test('pure non-latin unicode warns', () {
      expect(hostNeedsLookalikeWarning('münchen.de'), isTrue);
    });
  });

  group('rate limiter', () {
    test('five per minute then blocked', () {
      var now = 1000000;
      final limiter = BridgeRateLimiter(nowMs: () => now);
      for (var i = 0; i < 5; i++) {
        expect(limiter.allow('browser1'), isTrue);
      }
      expect(limiter.allow('browser1'), isFalse);
      expect(limiter.allow('browser2'), isTrue);
      now += 61000;
      expect(limiter.allow('browser1'), isTrue);
    });
  });

  group('config validation', () {
    test('relay url requires wss or private ws', () {
      expect(validateRelayUrl('wss://relay.example.com'), isNull);
      expect(validateRelayUrl('ws://192.168.1.10:8080'), isNull);
      expect(validateRelayUrl('ws://127.0.0.1:9000'), isNull);
      expect(validateRelayUrl('ws://example.com'), isNotNull);
      expect(validateRelayUrl('https://example.com'), isNotNull);
      expect(validateRelayUrl(''), isNotNull);
    });
    test('linked host validation', () {
      expect(isValidLinkedHost('example.com'), isTrue);
      expect(isValidLinkedHost('xn--mnchen-3ya.de'), isTrue);
      expect(isValidLinkedHost('exa mple.com'), isFalse);
      expect(isValidLinkedHost('example.com/path'), isFalse);
      expect(isValidLinkedHost('a' * 101), isFalse);
    });
  });
}
