import 'dart:async';

import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';

enum SyncStatusKind { off, idle, searching, syncing, paused, error }

class SyncStatus {
  const SyncStatus(this.kind, [this.reason]);
  final SyncStatusKind kind;
  final SyncError? reason;

  @override
  bool operator ==(Object other) =>
      other is SyncStatus && other.kind == kind && other.reason == reason;

  @override
  int get hashCode => Object.hash(kind, reason);
}

class PeerResult {
  const PeerResult({required this.time, this.report, this.error});
  final int time;
  final MergeReport? report;
  final SyncError? error;
}

class VisiblePeer {
  const VisiblePeer({
    required this.peerId,
    required this.host,
    required this.port,
    required this.lastSeen,
  });
  final String peerId;
  final String host;
  final int port;
  final int lastSeen;
}

enum PairingEventType { connected, succeeded, failed }

class PairingEvent {
  const PairingEvent(
    this.type, {
    this.confirmationNumber,
    this.peerName,
    this.error,
  });
  final PairingEventType type;
  final String? confirmationNumber;
  final String? peerName;
  final SyncError? error;
}

class PairingHandle {
  final _events = StreamController<PairingEvent>.broadcast();
  final Completer<bool> _confirmCompleter = Completer<bool>();
  bool _confirmSent = false;
  bool get confirmSent => _confirmSent;
  void Function(bool ok)? onConfirm;
  Future<void> Function()? onCancel;

  List<String> words = const [];
  String qrPayload = '';
  int expiresAt = 0;
  String? confirmationNumber;
  String? peerName;

  Stream<PairingEvent> get events => _events.stream;

  void emit(PairingEvent event) {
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

class PairingOffer extends PairingHandle {}

class PairingAttempt extends PairingHandle {}

abstract class PendingMergeConfirm {
  factory PendingMergeConfirm({
    required String peerId,
    required MergeReport report,
    required Future<void> Function(bool accept) finish,
  }) => _PendingMergeConfirmImpl(peerId, report, finish);

  String get peerId;
  MergeReport get report;
  Future<void> accept();
  Future<void> reject();
}

class _PendingMergeConfirmImpl implements PendingMergeConfirm {
  _PendingMergeConfirmImpl(this.peerId, this.report, this._finish);

  @override
  final String peerId;
  @override
  final MergeReport report;
  final Future<void> Function(bool accept) _finish;
  bool _done = false;

  @override
  Future<void> accept() => _run(true);
  @override
  Future<void> reject() => _run(false);

  Future<void> _run(bool accept) async {
    if (_done) return;
    _done = true;
    await _finish(accept);
  }
}
