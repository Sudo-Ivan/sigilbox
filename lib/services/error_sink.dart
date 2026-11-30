import 'dart:collection';

class ErrorEvent {
  const ErrorEvent(this.type, this.code, this.timestamp);

  final String type;
  final String code;
  final DateTime timestamp;
}

/// In-memory sink for unexpected errors. Keeps only the exception type and a
/// short code, never the message, since messages can echo user or vault data.
class ErrorSink {
  ErrorSink._();

  static const cap = 20;
  static final ListQueue<ErrorEvent> _events = ListQueue();

  static int _sequence = 0;

  static UnmodifiableListView<ErrorEvent> get events =>
      UnmodifiableListView(_events);

  static void record(Object error, {String? code}) {
    final type = error.runtimeType.toString();
    _events.addLast(
      ErrorEvent(type, code ?? 'err_${++_sequence}', DateTime.now()),
    );
    while (_events.length > cap) {
      _events.removeFirst();
    }
  }

  static void clear() {
    _events.clear();
  }
}
