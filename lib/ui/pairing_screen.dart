import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/sync/sync_model.dart';
import 'package:sigilbox/sync/sync_service.dart';
import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/scan_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';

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
