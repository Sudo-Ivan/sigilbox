import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/sync/pairing_code.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> wordlist;

  setUpAll(() async {
    wordlist = await loadPairingWordlist();
  });

  test('wordlist is the official bip39 english list', () {
    expect(wordlist, hasLength(2048));
    expect(wordlist.first, 'abandon');
    expect(wordlist.last, 'zoo');
  });

  test('secret to words round trip', () async {
    for (var i = 0; i < 20; i++) {
      final secret = generatePairingSecret();
      expect(secret.length, 9);
      expect(secret[0] <= 0x03, isTrue);
      final words = encodePairingWords(secret, wordlist);
      expect(words, hasLength(6));
      for (final word in words) {
        expect(wordlist, contains(word));
      }
      final back = decodePairingWords(words, wordlist);
      expect(back, secret);
      final psk = await pairingPsk(secret);
      expect(psk, hasLength(32));
      expect(psk, await pairingPsk(back));
    }
  });

  test('generated words round trip', () {
    final words = generatePairingWords(wordlist);
    final secret = decodePairingWords(words, wordlist);
    expect(encodePairingWords(secret, wordlist), words);
  });

  test('pairing uri round trip', () {
    final secret = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 9]);
    final words = encodePairingWords(secret, wordlist);
    final uri = buildPairingUri(words, [(host: '192.168.1.8', port: 47891)]);
    expect(uri.startsWith('sigilbox-pair://v1?w='), isTrue);
    final offer = parsePairingUri(uri, wordlist);
    expect(offer.words, words);
    expect(offer.secret, secret);
    expect(offer.addresses.single.host, '192.168.1.8');
    expect(offer.addresses.single.port, 47891);
  });

  test('malformed words are rejected', () {
    expect(
      () => decodePairingWords(['abandon'], wordlist),
      throwsFormatException,
    );
    expect(
      () => decodePairingWords([
        'abandon',
        'abandon',
        'abandon',
        'abandon',
        'abandon',
        'notaword',
      ], wordlist),
      throwsFormatException,
    );
  });

  test('malformed uris are rejected', () {
    final good = buildPairingUri(generatePairingWords(wordlist), []);
    expect(parsePairingUri(good, wordlist).addresses, isEmpty);
    expect(
      () => parsePairingUri('https://example.com', wordlist),
      throwsFormatException,
    );
    expect(
      () => parsePairingUri('sigilbox-pair://v2?w=a-b-c-d-e-f', wordlist),
      throwsFormatException,
    );
    expect(
      () => parsePairingUri('sigilbox-pair://v1?w=abandon', wordlist),
      throwsFormatException,
    );
    expect(
      () => parsePairingUri(
        'sigilbox-pair://v1?w=Abandon-abandon-abandon-abandon-abandon-abandon',
        wordlist,
      ),
      throwsFormatException,
    );
    expect(() => parsePairingUri('$good&x=1', wordlist), throwsFormatException);
    final badPort = buildPairingUri(generatePairingWords(wordlist), [
      (host: 'h', port: 1),
    ]);
    expect(parsePairingUri(badPort, wordlist).addresses.single.port, 1);
    expect(
      () => parsePairingUri(
        'sigilbox-pair://v1?w=${generatePairingWords(wordlist).join('-')}&a=host:99999',
        wordlist,
      ),
      throwsFormatException,
    );
    expect(
      () => parsePairingUri(
        'sigilbox-pair://v1?w=${generatePairingWords(wordlist).join('-')}&a=no port',
        wordlist,
      ),
      throwsFormatException,
    );
  });

  test('psk differs per secret', () async {
    final one = await pairingPsk(generatePairingSecret());
    final two = await pairingPsk(generatePairingSecret());
    expect(one, isNot(two));
    final zero = Uint8List(9);
    expect(
      () => encodePairingWords(Uint8List(8), wordlist),
      throwsArgumentError,
    );
    expect(encodePairingWords(zero, wordlist), List.filled(6, 'abandon'));
    expect(randomBytes(1), isNotNull);
  });
}
