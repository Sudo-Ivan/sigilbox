import 'dart:async';

enum BridgePromptKind { code, link }

class BridgePrompt {
  BridgePrompt({
    required this.kind,
    required this.browserName,
    required this.host,
    required this.lookalike,
    required this.accountId,
    required this.accountLabel,
    required this.candidates,
    required Duration timeout,
    required void Function() onTimeout,
  }) {
    _timer = Timer(timeout, () {
      if (!_done) {
        _done = true;
        onTimeout();
        if (!_completer.isCompleted) _completer.complete(null);
      }
    });
  }

  final BridgePromptKind kind;
  final String browserName;
  final String host;
  final bool lookalike;
  final String accountId;
  final String accountLabel;
  final List<({String id, String label})> candidates;
  final Completer<String?> _completer = Completer<String?>();
  Timer? _timer;
  bool _done = false;

  Future<String?> get decision => _completer.future;

  void approve([String? accountId]) {
    if (_done) return;
    _done = true;
    _timer?.cancel();
    if (!_completer.isCompleted) {
      _completer.complete(accountId ?? this.accountId);
    }
  }

  void decline() {
    if (_done) return;
    _done = true;
    _timer?.cancel();
    if (!_completer.isCompleted) _completer.complete(null);
  }
}

class BridgeAuditEntry {
  const BridgeAuditEntry({
    required this.time,
    required this.browserName,
    required this.host,
    required this.result,
  });
  final int time;
  final String browserName;
  final String host;
  final String result;
}

enum BridgePairingEventType { connected, succeeded, failed, expired }

class BridgePairingEvent {
  const BridgePairingEvent(this.type, {this.confirmationNumber, this.peerName});
  final BridgePairingEventType type;
  final String? confirmationNumber;
  final String? peerName;
}

class BridgePairingOffer {
  final _events = StreamController<BridgePairingEvent>.broadcast();
  final Completer<bool> _confirmCompleter = Completer<bool>();
  bool _confirmSent = false;
  void Function(bool ok)? onConfirm;
  Future<void> Function()? onCancel;

  List<String> words = const [];
  String qrPayload = '';
  int expiresAt = 0;
  String? confirmationNumber;
  String? peerName;

  Stream<BridgePairingEvent> get events => _events.stream;

  void emit(BridgePairingEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  void confirm(bool ok) {
    if (_confirmSent) return;
    _confirmSent = true;
    onConfirm?.call(ok);
    if (!_confirmCompleter.isCompleted) _confirmCompleter.complete(ok);
  }

  Future<bool> get confirmation => _confirmCompleter.future;

  Future<void> cancel() async {
    await onCancel?.call();
    confirm(false);
  }

  void close() {
    if (!_confirmCompleter.isCompleted) _confirmCompleter.complete(false);
    unawaited(_events.close());
  }
}
