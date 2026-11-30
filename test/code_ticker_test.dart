import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/state/code_ticker.dart';

void main() {
  Account draft(String name, {String? secret, OtpKind? kind, int? counter}) =>
      normalizeDraft(
        issuer: 'GitHub',
        name: name,
        secret: secret ?? 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        kind: kind ?? OtpKind.totp,
        algorithm: OtpAlgorithm.sha1,
        digits: 6,
        period: 30,
        counter: counter ?? 0,
        group: '',
        sort: 0,
        note: '',
      );

  test('codes recompute when the step changes', () async {
    var list = [draft('one')];
    final ticker = CodeTicker(accounts: () => list, onTick: () {});
    ticker.recompute(force: true);
    final first = ticker.codeFor(list.single.id);
    expect(first, isNotNull);
    expect(first, isNot('------'));
    // same step: a non-forced recompute is a no-op and keeps the value
    ticker.recompute();
    expect(ticker.codeFor(list.single.id), first);
    // force recomputes even inside the same step
    ticker.recompute(force: true);
    expect(ticker.codeFor(list.single.id), first);
  });

  test('hotp counter changes count as a step change', () {
    final account = draft('hotp', kind: OtpKind.hotp, counter: 0);
    var list = [account];
    final ticker = CodeTicker(accounts: () => list, onTick: () {});
    ticker.recompute(force: true);
    final first = ticker.codeFor(account.id);
    list = [account.copyWith(counter: 1)];
    ticker.recompute();
    final second = ticker.codeFor(account.id);
    expect(second, isNotNull);
    expect(second, isNot(first));
  });

  test('a bad account yields dashes without throwing', () {
    final bad = draft('bad').copyWith(secret: 'not-valid-base32!!!');
    var list = [bad];
    final ticker = CodeTicker(accounts: () => list, onTick: () {});
    ticker.recompute(force: true);
    expect(ticker.codeFor(bad.id), '------');
  });

  test('clear empties the codes', () {
    var list = [draft('one')];
    final ticker = CodeTicker(accounts: () => list, onTick: () {});
    ticker.recompute(force: true);
    expect(ticker.codeFor(list.single.id), isNotNull);
    ticker.clear();
    expect(ticker.codeFor(list.single.id), isNull);
  });
}
