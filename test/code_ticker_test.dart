import 'package:fake_async/fake_async.dart';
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

  group('visibility', () {
    test('the clock ticks once a second and stops while hidden', () {
      fakeAsync((async) {
        var ticks = 0;
        final list = [draft('one')];
        final ticker = CodeTicker(accounts: () => list, onTick: () => ticks++);
        ticker.start();
        async.elapse(const Duration(seconds: 3));
        expect(ticks, 3);
        ticker.setVisible(false);
        expect(ticker.ticking, isFalse);
        async.elapse(const Duration(seconds: 10));
        expect(ticks, 3);
        ticker.setVisible(true);
        expect(ticks, 4);
        expect(ticker.ticking, isTrue);
        async.elapse(const Duration(seconds: 2));
        expect(ticks, 6);
        ticker.stop();
      });
    });

    test('starting while hidden waits for the app to be shown', () {
      fakeAsync((async) {
        var ticks = 0;
        final list = [draft('one')];
        final ticker = CodeTicker(accounts: () => list, onTick: () => ticks++);
        ticker.setVisible(false);
        ticker.start();
        async.elapse(const Duration(seconds: 5));
        expect(ticks, 0);
        expect(ticker.codeFor(list.single.id), isNotNull);
        ticker.setVisible(true);
        expect(ticker.ticking, isTrue);
        ticker.stop();
      });
    });

    test('showing the app after stop does not restart the clock', () {
      fakeAsync((async) {
        final ticker = CodeTicker(accounts: () => [], onTick: () {});
        ticker.start();
        ticker.stop();
        ticker.setVisible(false);
        ticker.setVisible(true);
        expect(ticker.ticking, isFalse);
      });
    });
  });
}
