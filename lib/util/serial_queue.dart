import 'dart:async';
import 'dart:collection';

/// Serializes asynchronous tasks so they run one at a time in FIFO order.
/// Each caller gets the result or error of its own task through the returned
/// future, and a throwing task does not block later tasks.
class SerialQueue {
  final Queue<({Future<bool> Function() run, Completer<bool> done})> _queue =
      Queue();
  bool _running = false;

  Future<bool> enqueue(Future<bool> Function() run) {
    final done = Completer<bool>();
    _queue.add((run: run, done: done));
    if (!_running) unawaited(_drain());
    return done.future;
  }

  Future<void> _drain() async {
    if (_running) return;
    _running = true;
    while (_queue.isNotEmpty) {
      final item = _queue.removeFirst();
      try {
        item.done.complete(await item.run());
      } catch (error, stack) {
        item.done.completeError(error, stack);
      }
    }
    _running = false;
  }
}
