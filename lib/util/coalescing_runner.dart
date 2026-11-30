import 'dart:async';
import 'dart:collection';

/// Runs one asynchronous task at a time. Calls made while a run is in flight
/// are batched and share the next single run. A success completes every waiter
/// of that batch, an error is delivered to every waiter of that batch, and the
/// loop keeps going for later calls.
class CoalescingRunner {
  CoalescingRunner(this._task);

  final Future<void> Function() _task;
  final Queue<Completer<void>> _queue = Queue();
  bool _running = false;

  Future<void> run() {
    final done = Completer<void>();
    _queue.add(done);
    if (!_running) unawaited(_drain());
    return done.future;
  }

  Future<void> _drain() async {
    if (_running) return;
    _running = true;
    while (_queue.isNotEmpty) {
      final waiters = <Completer<void>>[];
      while (_queue.isNotEmpty) {
        waiters.add(_queue.removeFirst());
      }
      try {
        await _task();
        for (final waiter in waiters) {
          waiter.complete();
        }
      } catch (error, stack) {
        for (final waiter in waiters) {
          waiter.completeError(error, stack);
        }
      }
    }
    _running = false;
  }
}
