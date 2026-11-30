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
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/l10n/l10n.dart';

String _mergeSummary(AppLocalizations l10n, MergeReport report) {
  final parts = <String>[];
  if (report.added > 0) parts.add(l10n.synMergeAdded(report.added));
  if (report.updated > 0) parts.add(l10n.synMergeUpdated(report.updated));
  if (report.removed > 0) parts.add(l10n.synMergeRemoved(report.removed));
  if (parts.isEmpty) return l10n.synNoChanges;
  return parts.join(', ');
}

String _timeLine(AppLocalizations l10n, int ms) {
  if (ms <= 0) return l10n.autoLockNever;
  final time = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  final diff = now.difference(time);
  if (diff.inMinutes < 1) return l10n.synJustNow;
  if (diff.inHours < 1) return l10n.synMinutesAgo(diff.inMinutes);
  if (diff.inDays < 1) return l10n.synHoursAgo(diff.inHours);
  return l10n.synDaysAgo(diff.inDays);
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
        appBar: AppBar(title: Text(context.l10n.synSync)),
        body: PageFrame(
          maxWidth: 640,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(context.l10n.synSyncIsNotAvailableIn),
            ),
          ),
        ),
      );
    }
    final sync = service(controller);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.synSync)),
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
          title: Text(context.l10n.synApplyDeletions),
          content: Text(context.l10n.synDeletedAccountsApply(removed)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                pending.reject();
              },
              child: Text(context.l10n.synIgnore),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                pending.accept();
              },
              child: Text(context.l10n.synApply),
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
      Padding(
        padding: EdgeInsets.all(16),
        child: Text(context.l10n.synSyncCopiesYourWholeVault),
      ),
      ListTile(
        title: Text(context.l10n.synTurnOnSyncAction),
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
      title: context.l10n.synDeviceName,
      label: context.l10n.synShownToDevicesYouPair,
      obscure: false,
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.synTurnOnSync),
        content: Text(context.l10n.synYourWholeVaultIncludingSteam),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.synTurnOn),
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
        title: Text(context.l10n.synSyncNow),
        subtitle: Text(_lastLine(sync)),
        onTap: () => sync.syncNow(),
      ),
      SwitchListTile(
        title: Text(context.l10n.synAutoSync),
        subtitle: Text(context.l10n.synWhileAPairedDeviceIs),
        value: config.auto,
        onChanged: (value) =>
            controller.updateSyncConfig(config.copyWith(auto: value)),
      ),
      ListTile(
        title: Text(context.l10n.synPairADevice),
        subtitle: Text(context.l10n.synShowACodeOrEnter),
        onTap: () => _pairPicker(context, sync),
      ),
      _Header(context.l10n.synPairedDevicesHeader),
    ];
    if (config.peers.isEmpty) {
      tiles.add(ListTile(title: Text(context.l10n.synNoPairedDevicesYet)));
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
                context.l10n.syncLastSyncFull(
                  _timeLine(context.l10n, peer.lastSync),
                  (result?.error != null
                          ? '. ${syncErrorMessage(context.l10n, result!.error!)}'
                          : '') +
                      (result?.report != null
                          ? '. ${_mergeSummary(context.l10n, result!.report!)}'
                          : ''),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => sync.syncNow(peerId: peer.id),
                    child: Text(context.l10n.synSyncNow),
                  ),
                  TextButton(
                    onPressed: () => _forgetPeer(context, controller, peer.id),
                    child: Text(context.l10n.synForget),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    tiles.add(_Header(context.l10n.synAllowedNetworks));
    final canTrust =
        sync.network.transport == NetworkTransportKind.wifi ||
        sync.network.transport == NetworkTransportKind.ethernet;
    tiles.add(
      ListTile(
        title: Text(context.l10n.synTrustThisNetwork),
        subtitle: Text(
          canTrust
              ? (sync.networkAllowed
                    ? context.l10n.synNetworkAlreadyTrusted
                    : context.l10n.synAutoSyncOnlyTrusted)
              : context.l10n.synOnlyWifiEthernet,
        ),
        onTap: canTrust && !sync.networkAllowed
            ? () => _trustNetwork(context, sync)
            : null,
      ),
    );
    for (final network in config.networks) {
      tiles.add(
        ListTile(
          title: Text(
            network.label.isEmpty
                ? context.l10n.synNetworkFallback
                : network.label,
          ),
          subtitle: Text(
            network.fp == sync.currentNetworkFingerprint
                ? context.l10n.synCurrentNetwork
                : context.l10n.synTrusted,
          ),
          trailing: TextButton(
            onPressed: () => _forgetNetwork(context, sync, network.fp),
            child: Text(context.l10n.synRemove),
          ),
        ),
      );
    }
    tiles.add(_Header(context.l10n.synTurnOffHeader));
    tiles.add(
      ListTile(
        title: Text(context.l10n.synTurnOffSync),
        subtitle: Text(context.l10n.synPairedDevicesAreKept),
        onTap: () => _disable(context, controller, sync, forget: false),
      ),
    );
    tiles.add(
      ListTile(
        title: Text(
          context.l10n.synForgetAllDevices,
          style: TextStyle(color: palette.danger),
        ),
        subtitle: Text(context.l10n.synTurnsOffSyncAndRemoves),
        onTap: () => _disable(context, controller, sync, forget: true),
      ),
    );
    return tiles;
  }

  String _statusLine(SyncService sync) {
    switch (sync.status.kind) {
      case SyncStatusKind.idle:
        return context.l10n.synReady;
      case SyncStatusKind.searching:
        return context.l10n.synLookingForOther;
      case SyncStatusKind.syncing:
        return context.l10n.synSyncingState;
      case SyncStatusKind.paused:
        return sync.status.reason != null
            ? syncErrorMessage(context.l10n, sync.status.reason!)
            : context.l10n.syncPaused;
      case SyncStatusKind.error:
        return sync.status.reason != null
            ? syncErrorMessage(context.l10n, sync.status.reason!)
            : context.l10n.syncFailed;
      case SyncStatusKind.off:
        return context.l10n.syncOff;
    }
  }

  String _statusHint(SyncService sync) {
    switch (sync.status.reason) {
      case SyncError.networkNotAllowed:
        return context.l10n.syncHintNetworkNotAllowed;
      case SyncError.noNetwork:
        return context.l10n.syncHintNoNetwork;
      default:
        if (sync.status.kind == SyncStatusKind.idle) {
          return sync.networkAllowed
              ? context.l10n.synOnTrustedNetwork
              : context.l10n.synPairingWorksNoTrust;
        }
        return context.l10n.synBothDevicesOpen;
    }
  }

  String _lastLine(SyncService sync) {
    if (sync.lastResults.isEmpty) return context.l10n.syncNoSyncYet;
    var best = 0;
    for (final result in sync.lastResults.values) {
      if (result.time > best) best = result.time;
    }
    return context.l10n.syncLastSyncFull(_timeLine(context.l10n, best), '');
  }

  Future<void> _forgetNetwork(
    BuildContext context,
    SyncService sync,
    String fingerprint,
  ) async {
    final sure = await confirmDialog(
      context,
      title: context.l10n.synRemoveTrustedNetworkQ,
      body: context.l10n.synAutoSyncNoLongerRuns,
      confirm: context.l10n.synRemove,
    );
    if (sure == true) await sync.forgetNetwork(fingerprint);
  }

  Future<void> _trustNetwork(BuildContext context, SyncService sync) async {
    final label = await promptText(
      context: context,
      title: context.l10n.synTrustThisNetwork,
      label: context.l10n.synNameForExampleHome,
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
        title: Text(context.l10n.synForgetDevice),
        content: Text(context.l10n.synItWillNeedToPair),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.synForget),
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
        title: Text(
          forget
              ? context.l10n.synForgetAllDevicesQ
              : context.l10n.synTurnOffSyncQ,
        ),
        content: Text(
          forget
              ? context.l10n.synEveryPairingRemoved
              : context.l10n.synSyncStopsPairingsKept,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              forget
                  ? context.l10n.synForgetAll
                  : context.l10n.synTurnOffAction,
            ),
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
        title: Text(context.l10n.synPairADevice),
        children: [
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _showPairing(context, sync, hostMode: true);
            },
            child: Text(context.l10n.synShowCodeOnThisDevice),
          ),
          SimpleDialogOption(
            onPressed: () {
              Navigator.pop(context);
              _showPairing(context, sync, hostMode: false);
            },
            child: Text(context.l10n.synEnterACode),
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
        style: TextStyle(color: palette.mist, fontSize: 12, letterSpacing: 1.2),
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
          _error = syncErrorMessage(context.l10n, SyncError.noNetwork);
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
        setState(() => _error = context.l10n.synWordsDoNotMatch);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              _error = syncErrorMessage(context.l10n, SyncError.pairingFailed),
        );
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
            _error = event.error != null
                ? syncErrorMessage(context.l10n, event.error!)
                : syncErrorMessage(context.l10n, SyncError.pairingFailed);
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
        title: context.l10n.synTrustNetworkAutoSync,
        label: context.l10n.synNameOrLeaveEmptyTo,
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
      setState(() => _error = context.l10n.synEnterAllSixWords);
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
          widget.hostMode
              ? context.l10n.synShowPairingCode
              : context.l10n.synEnterPairingCode,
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
                child: Text(_error!, style: TextStyle(color: palette.danger)),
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
          ListTile(title: Text(context.l10n.synScanTheQrCode), onTap: _scan),
          const SizedBox(height: 12),
          TextField(
            controller: _wordsController,
            decoration: InputDecoration(
              labelText: context.l10n.synOrTypeSixWords,
            ),
            autocorrect: false,
            enableSuggestions: false,
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            title: Text(context.l10n.synConnectByAddress),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: context.l10n.synHostPortExample,
                  ),
                  autocorrect: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _typeWords,
            child: Text(context.l10n.synPair),
          ),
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
                    label: context.l10n.wordNumber(i + 1),
                    child: Chip(label: Text(handle.words[i])),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                context.l10n.synExpiresInSeconds(_secondsLeft),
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
              context.l10n.synDoesThisNumberMatchOn,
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
            Center(
              child: Text(context.l10n.pairingWith(handle!.peerName ?? '')),
            ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => handle?.confirm(false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => handle?.confirm(true),
                child: Text(context.l10n.synNumbersMatch),
              ),
            ],
          ),
        ];
      case 'done':
        return [
          Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(context.l10n.synPairedTheFirstSyncIs),
            ),
          ),
        ];
      case 'error':
        return [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.close),
            ),
          ),
        ];
      default:
        return const [];
    }
  }
}
