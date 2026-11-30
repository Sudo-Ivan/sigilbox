import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/util/coalescing_runner.dart';

void main() {
  test('runs never overlap', () async {
    var active = 0;
    var peak = 0;
    final runner = CoalescingRunner(() async {
      active++;
      if (active > peak) peak = active;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      active--;
    });
    await Future.wait([for (var i = 0; i < 6; i++) runner.run()]);
    expect(peak, 1);
  });

  test('calls made during a run share one follow-up run', () async {
    var runs = 0;
    final gate = Completer<void>();
    final runner = CoalescingRunner(() async {
      runs++;
      if (runs == 1) await gate.future;
    });
    final first = runner.run();
    final waiting = [for (var i = 0; i < 4; i++) runner.run()];
    expect(runs, 1);
    gate.complete();
    await Future.wait([first, ...waiting]);
    expect(runs, 2);
  });

  test(
    'a failing run reaches every waiter of its batch and later runs work',
    () async {
      var runs = 0;
      final gate = Completer<void>();
      final runner = CoalescingRunner(() async {
        runs++;
        if (runs == 1) await gate.future;
        if (runs == 2) throw StateError('boom');
      });
      final first = runner.run();
      final batch = [runner.run(), runner.run()];
      final errors = batch
          .map((f) => f.then<Object?>((_) => null, onError: (Object e) => e))
          .toList();
      gate.complete();
      await first;
      expect(await Future.wait(errors), everyElement(isA<StateError>()));
      await runner.run();
      expect(runs, 3);
    },
  );
}
