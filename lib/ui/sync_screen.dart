import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';
import 'package:sigilbox/sync/sync_service.dart';
import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/scan_screen.dart';
import 'package:sigilbox/ui/widgets/app_card.dart';

String _mergeSummary(MergeReport report) {
  final parts = <String>[];
  if (report.added > 0) parts.add('${report.added} added');
  if (report.updated > 0) parts.add('${report.updated} updated');
  if (report.removed > 0) parts.add('${report.removed} removed');
  if (parts.isEmpty) return 'No changes';
  return parts.join(', ');
}

String _timeLine(int ms) {
  if (ms <= 0) return 'Never';
  final time = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key, this.service});

  final SyncService? service;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  PendingMergeConfirm? _shownPending;

  SyncService service(VaultController controller) =>
      widget.service ?? controller.syncService;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sync')),
        body: const PageFrame(
          maxWidth: 640,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Sync is not available in the browser. Use the Android, Linux or desktop app.',
              ),
            ),
          ),
        ),
      );
    }
    final sync = service(controller);
    return Scaffold(
      appBar: AppBar(title: const Text('Sync')),
      body: AnimatedBuilder(
        animation: sync,
        builder: (context, _) {
          _maybeShowPending(sync);
          final config = controller.syncConfig;
          return PageFrame(
            maxWidth: 640,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                if (!config.enabled) ..._offTiles(context, controller, sync),
                if (config.enabled) ..._onTiles(context, controller, sync),
              ],
            ),
          );
        },
      ),
    );
  }

  void _maybeShowPending(SyncService sync) {
    final pending = sync.pending;
    if (pending == null || identical(pending, _shownPending)) return;
    _shownPending = pending;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final removed = pending.report.removed + pending.report.suspiciousDeletes;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Apply deletions?'),
          content: Text(
            'The other device deleted $removed accounts. Apply the same deletions here, or ignore them.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                pending.reject();
              },
              child: const Text('Ignore'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                pending.accept();
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _offTiles(
    BuildContext context,
    VaultController controller,
    SyncService sync,
  ) {
    return [
      const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Sync copies your whole vault, including Steam login tokens, to devices you pair. '
          'It is encrypted end to end over your local network. There are no servers and no cloud. '
          'Sync only runs while the app is open and the vault is unlocked.',
        ),
      ),
      ListTile(
        title: const Text('Turn on sync'),
        onTap: () => _enable(context, controller, sync),
      ),
    ];
  }

  Future<void> _enable(
    BuildContext context,
    VaultController controller,
    SyncService sync,
  ) async {
    final name = await promptText(
      context: context,
      title: 'Device name',
      label: 'Shown to devices you pair with',
      obscure: false,
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Turn on sync?'),
        content: const Text(
          'Your whole vault, including Steam login tokens, will go to devices you pair. '
          'Encrypted end to end over your local network. No servers, no cloud.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Turn on'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await controller.updateSyncConfig(
      controller.syncConfig.copyWith(enabled: true, deviceName: name),
    );
    await sync.start();
  }

  List<Widget> _onTiles(
    BuildContext context,
    VaultController controller,
    SyncService sync,
  ) {
    final palette = context.palette;
    final config = controller.syncConfig;
    final tiles = <Widget>[
      ListTile(
        title: Text(_statusLine(sync)),
        subtitle: Text(_statusHint(sync)),
      ),
      ListTile(
        title: const Text('Sync now'),
        subtitle: Text(_lastLine(sync)),
        onTap: () => sync.syncNow(),
      ),
      SwitchListTile(
        title: const Text('Auto sync'),
        subtitle: const Text('While a paired device is reachable'),
        value: config.auto,
        onChanged: (value) =>
            controller.updateSyncConfig(config.copyWith(auto: value)),
      ),
      ListTile(
        title: const Text('Pair a device'),
        subtitle: const Text('Show a code or enter one'),
        onTap: () => _pairPicker(context, sync),
      ),
      const _Header('Paired devices'),
    ];
    if (config.peers.isEmpty) {
      tiles.add(const ListTile(title: Text('No paired devices yet')));
    }
    for (final peer in config.peers) {
      final result = sync.lastResults[peer.id];
      final visible = sync.visiblePeers.containsKey(peer.id);
      tiles.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(
                Icons.circle,
                size: 10,
                color: visible ? palette.accent : palette.line,
              ),
              title: Text(peer.name.isEmpty ? peer.id : peer.name),
              subtitle: Text(
                'Last sync: ${_timeLine(peer.lastSync)}'
                '${result?.error != null ? '. ${result!.error!.message}' : ''}'
                '${result?.report != null ? '. ${_mergeSummary(result!.report!)}' : ''}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => sync.syncNow(peerId: peer.id),
                    child: const Text('Sync now'),
                  ),
                  TextButton(
                    onPressed: () => _forgetPeer(context, controller, peer.id),
                    child: const Text('Forget'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    tiles.add(const _Header('Allowed networks'));
    final canTrust =
        sync.network.transport == NetworkTransportKind.wifi ||
        sync.network.transport == NetworkTransportKind.ethernet;
    tiles.add(
      ListTile(
        title: const Text('Trust this network'),
        subtitle: Text(
          canTrust
              ? (sync.networkAllowed
                    ? 'This network is already trusted'
                    : 'Auto sync only runs on trusted networks')
              : 'Only available on wifi or ethernet, never on cellular or VPN',
        ),
        onTap: canTrust && !sync.networkAllowed
            ? () => _trustNetwork(context, sync)
            : null,
      ),
    );
    for (final network in config.networks) {
      tiles.add(
        ListTile(
          title: Text(network.label.isEmpty ? 'Network' : network.label),
          subtitle: Text(
            network.fp == sync.currentNetworkFingerprint
                ? 'Current network'
                : 'Trusted',
          ),
          trailing: TextButton(
            onPressed: () => sync.forgetNetwork(network.fp),
            child: const Text('Remove'),
          ),
        ),
      );
    }
    tiles.add(const _Header('Turn off'));
    tiles.add(
      ListTile(
        title: const Text('Turn off sync'),
        subtitle: const Text('Paired devices are kept'),
        onTap: () => _disable(context, controller, sync, forget: false),
      ),
    );
    tiles.add(
      ListTile(
        title: Text(
          'Forget all devices',
          style: TextStyle(color: palette.danger),
        ),
        subtitle: const Text('Turns off sync and removes every pairing'),
        onTap: () => _disable(context, controller, sync, forget: true),
      ),
    );
    return tiles;
  }

  String _statusLine(SyncService sync) {
    switch (sync.status.kind) {
      case SyncStatusKind.idle:
        return 'Ready';
      case SyncStatusKind.searching:
        return 'Looking for the other device';
      case SyncStatusKind.syncing:
        return 'Syncing';
      case SyncStatusKind.paused:
        return sync.status.reason?.message ?? 'Paused';
      case SyncStatusKind.error:
        return sync.status.reason?.message ?? 'Sync failed';
      case SyncStatusKind.off:
        return 'Off';
    }
  }

  String _statusHint(SyncService sync) {
    switch (sync.status.reason) {
      case SyncError.networkNotAllowed:
        return 'Trust this network below, or connect to a trusted one';
      case SyncError.noNetwork:
        return 'Join a wifi or ethernet network';
      default:
        if (sync.status.kind == SyncStatusKind.idle) {
          return sync.networkAllowed
              ? 'On a trusted network'
              : 'Pairing works on this network. Auto sync needs trust.';
        }
        return 'Both devices must be open, unlocked and on the same network';
    }
  }

  String _lastLine(SyncService sync) {
    if (sync.lastResults.isEmpty) return 'No sync yet';
    var best = 0;
    for (final result in sync.lastResults.values) {
      if (result.time > best) best = result.time;
    }
    return 'Last sync: ${_timeLine(best)}';
  }

  Future<void> _trustNetwork(BuildContext context, SyncService sync) async {
    final label = await promptText(
      context: context,
      title: 'Trust this network',
      label: 'Name, for example Home',
      obscure: false,
    );
    if (label == null || label.isEmpty) return;
    await sync.trustCurrentNetwork(label);
  }

  Future<void> _forgetPeer(
    BuildContext context,
    VaultController controller,
    String peerId,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Forget device?'),
        content: const Text('It will need to pair again before it can sync.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Forget'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final config = controller.syncConfig;
    await controller.updateSyncConfig(
      config.copyWith(
        peers: config.peers.where((p) => p.id != peerId).toList(),
      ),
    );
  }

  Future<void> _disable(
    BuildContext context,
    VaultController controller,
    SyncService sync, {
    required bool forget,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(forget ? 'Forget all devices?' : 'Turn off sync?'),
        content: Text(
          forget
              ? 'Every pairing is removed. Devices will need to pair again.'
              : 'Sync stops. Pairings are kept for next time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(forget ? 'Forget all' : 'Turn off'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final config = controller.syncConfig;
    await controller.updateSyncConfig(
      config.copyWith(enabled: false, peers: forget ? const [] : config.peers),
    );
    await sync.stop();
  }

  void _pairPicker(BuildContext context, SyncService sync) {
    showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Pair a device'),
        children: [
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _showPairing(context, sync, hostMode: true);
            },
            child: const Text('Show code on this device'),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _showPairing(context, sync, hostMode: false);
            },
            child: const Text('Enter a code'),
          ),
        ],
      ),
    );
  }

  void _showPairing(
    BuildContext context,
    SyncService sync, {
    required bool hostMode,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => PairingScreen(service: sync, hostMode: hostMode),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: palette.mist,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class PairingScreen extends StatefulWidget {
  const PairingScreen({
    super.key,
    required this.service,
    required this.hostMode,
  });

  final SyncService service;
  final bool hostMode;

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  PairingHandle? _handle;
  String _stage = 'start';
  String? _error;
  Timer? _ticker;
  int _secondsLeft = 0;
  StreamSubscription<PairingEvent>? _sub;
  final _wordsController = TextEditingController();
  final _addressController = TextEditingController();
  bool _hadSecure = false;

  @override
  void initState() {
    super.initState();
    if (widget.hostMode) _beginHost();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final handle = _handle;
      if (handle == null || handle.expiresAt == 0) return;
      final left =
          ((handle.expiresAt - DateTime.now().millisecondsSinceEpoch) / 1000)
              .ceil();
      if (left != _secondsLeft && mounted) setState(() => _secondsLeft = left);
    });
  }

  Future<void> _secureOn() async {
    _hadSecure = true;
    await PlatformGuard.setSecure(true);
  }

  Future<void> _secureOff() async {
    if (!_hadSecure) return;
    _hadSecure = false;
    final controller = context.read<VaultController>();
    await PlatformGuard.setSecure(controller.settings.blockScreenshots);
  }

  Future<void> _beginHost() async {
    try {
      final offer = await widget.service.hostPairing();
      if (!mounted) {
        await offer.cancel();
        return;
      }
      await _secureOn();
      setState(() {
        _handle = offer;
        _stage = 'show';
      });
      _listen(offer);
    } catch (_) {
      if (mounted) {
        setState(() {
          _stage = 'error';
          _error = SyncError.noNetwork.message;
        });
      }
    }
  }

  Future<void> _beginJoin({String? qr, List<String>? words}) async {
    try {
      final attempt = await widget.service.joinPairing(
        qr: qr,
        words: words,
        manualAddress: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
      );
      if (!mounted) {
        await attempt.cancel();
        return;
      }
      setState(() {
        _handle = attempt;
        _stage = 'wait';
      });
      _listen(attempt);
    } on FormatException {
      if (mounted) {
        setState(() => _error = 'Those words do not match any pairing code');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = SyncError.pairingFailed.message);
      }
    }
  }

  void _listen(PairingHandle handle) {
    _sub = handle.events.listen((event) {
      if (!mounted) return;
      switch (event.type) {
        case PairingEventType.connected:
          setState(() => _stage = 'confirm');
        case PairingEventType.succeeded:
          setState(() => _stage = 'done');
          unawaited(_secureOff());
          _maybeOfferTrust();
        case PairingEventType.failed:
          unawaited(_secureOff());
          setState(() {
            _stage = 'error';
            _error = event.error?.message ?? SyncError.pairingFailed.message;
          });
      }
    });
  }

  void _maybeOfferTrust() {
    final sync = widget.service;
    if (sync.networkAllowed) return;
    final kind = sync.network.transport;
    if (kind != NetworkTransportKind.wifi &&
        kind != NetworkTransportKind.ethernet) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final label = await promptText(
        context: context,
        title: 'Trust this network for auto sync?',
        label: 'Name, or leave empty to skip',
        obscure: false,
        minLength: 1,
      );
      if (label != null && label.isNotEmpty) {
        await sync.trustCurrentNetwork(label);
      }
    });
  }

  Future<void> _scan() async {
    final raw = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (context) => const ScanScreen()));
    if (raw == null || !mounted) return;
    await _beginJoin(qr: raw);
  }

  Future<void> _typeWords() async {
    final words = _wordsController.text
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length != 6) {
      setState(() => _error = 'Enter all six words, separated by spaces');
      return;
    }
    await _beginJoin(words: words);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _sub?.cancel();
    _handle?.cancel();
    _wordsController.dispose();
    _addressController.dispose();
    unawaited(_secureOff());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.hostMode ? 'Show pairing code' : 'Enter pairing code',
        ),
      ),
      body: PageFrame(
        maxWidth: 480,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: palette.danger),
                ),
              ),
            ..._body(),
          ],
        ),
      ),
    );
  }

  List<Widget> _body() {
    final palette = context.palette;
    final handle = _handle;
    switch (_stage) {
      case 'start':
        if (widget.hostMode) {
          return [const Center(child: CircularProgressIndicator())];
        }
        return [
          ListTile(title: const Text('Scan the QR code'), onTap: _scan),
          const SizedBox(height: 12),
          TextField(
            controller: _wordsController,
            decoration: const InputDecoration(
              labelText: 'Or type the six words, separated by spaces',
            ),
            autocorrect: false,
            enableSuggestions: false,
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            title: const Text('Connect by address'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'host:port, for example 192.168.1.20:48312',
                  ),
                  autocorrect: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: _typeWords, child: const Text('Pair')),
        ];
      case 'show':
      case 'wait':
        return [
          if (widget.hostMode && handle != null) ...[
            Center(
              child: Container(
                decoration: BoxDecoration(
                  color: palette.paper,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.line),
                ),
                padding: const EdgeInsets.all(14),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: QrImageView(data: handle.qrPayload, size: 220),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < handle.words.length; i++)
                  Semantics(
                    label: 'word ${i + 1}',
                    child: Chip(label: Text(handle.words[i])),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Expires in ${_secondsLeft}s. The code works once.',
                style: TextStyle(color: palette.mist),
              ),
            ),
          ] else
            const Center(child: CircularProgressIndicator()),
        ];
      case 'confirm':
        return [
          Center(
            child: Text(
              'Does this number match on both devices?',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              handle?.confirmationNumber ?? '----',
              style: const TextStyle(fontSize: 48, letterSpacing: 8),
            ),
          ),
          if ((handle?.peerName ?? '').isNotEmpty)
            Center(child: Text('with ${handle!.peerName}')),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => handle?.confirm(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => handle?.confirm(true),
                child: const Text('Numbers match'),
              ),
            ],
          ),
        ];
      case 'done':
        return [
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Paired. The first sync is running.'),
            ),
          ),
        ];
      case 'error':
        return [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ),
        ];
      default:
        return const [];
    }
  }
}
