import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/util/serial_queue.dart';

void main() {
  test('tasks run in FIFO order with overlapping enqueues', () async {
    final queue = SerialQueue();
    final order = <int>[];
    final gate = Completer<void>();
    final first = queue.enqueue(() async {
      await gate.future;
      order.add(1);
      return true;
    });
    final second = queue.enqueue(() async {
      order.add(2);
      return true;
    });
    final third = queue.enqueue(() async {
      order.add(3);
      return true;
    });
    gate.complete();
    await Future.wait([first, second, third]);
    expect(order, [1, 2, 3]);
  });

  test('a throwing task does not block later tasks', () async {
    final queue = SerialQueue();
    final first = queue.enqueue(() async => throw StateError('boom'));
    await expectLater(first, throwsA(isA<StateError>()));
    final second = queue.enqueue(() async => true);
    expect(await second, isTrue);
  });

  test('result values reach each caller', () async {
    final queue = SerialQueue();
    final results = await Future.wait([
      queue.enqueue(() async => true),
      queue.enqueue(() async => false),
      queue.enqueue(() async => true),
    ]);
    expect(results, [true, false, true]);
  });
}
