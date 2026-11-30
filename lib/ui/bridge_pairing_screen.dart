import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/l10n/l10n.dart';

class BridgePairingScreen extends StatefulWidget {
  const BridgePairingScreen({super.key});

  @override
  State<BridgePairingScreen> createState() => _BridgePairingScreenState();
}

class _BridgePairingScreenState extends State<BridgePairingScreen> {
  BridgePairingOffer? _handle;
  StreamSubscription<BridgePairingEvent>? _sub;
  String _stage = 'show';
  Timer? _ticker;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_begin());
  }

  Future<void> _begin() async {
    final service = context.read<VaultController>().bridgeService;
    try {
      final handle = await service.hostPairing();
      if (!mounted) {
        unawaited(handle.cancel());
        return;
      }
      _handle = handle;
      _secondsLeft =
          ((handle.expiresAt - DateTime.now().millisecondsSinceEpoch) / 1000)
              .ceil();
      _sub = handle.events.listen((event) {
        if (!mounted) return;
        setState(() {
          switch (event.type) {
            case BridgePairingEventType.connected:
              _stage = 'confirm';
            case BridgePairingEventType.succeeded:
              _stage = 'done';
              unawaited(_closeSoon());
            case BridgePairingEventType.failed:
            case BridgePairingEventType.expired:
              _stage = 'error';
          }
        });
      });
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          _secondsLeft =
              ((handle.expiresAt - DateTime.now().millisecondsSinceEpoch) /
                      1000)
                  .ceil();
        });
      });
      setState(() {});
    } catch (_) {
      if (mounted) setState(() => _stage = 'error');
    }
  }

  Future<void> _closeSoon() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(_sub?.cancel());
    if (_stage != 'done') unawaited(_handle?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final handle = _handle;
    return PopScope(
      canPop: true,
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.brsPairABrowser)),
        body: PageFrame(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (_stage == 'show' && handle != null) ...[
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
                    context.l10n.brEnterInExtension(_secondsLeft),
                    style: TextStyle(color: palette.mist),
                    textAlign: TextAlign.center,
                  ),
                ),
              ] else if (_stage == 'show')
                const Center(child: CircularProgressIndicator()),
              if (_stage == 'confirm') ...[
                Center(
                  child: Text(
                    context.l10n.brsDoesThisNumberMatchIn,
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
                    child: Text(
                      context.l10n.pairingWith(handle!.peerName ?? ''),
                    ),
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
              ],
              if (_stage == 'done')
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(context.l10n.brsPairedTheBrowserCanNow),
                  ),
                ),
              if (_stage == 'error')
                Center(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(context.l10n.brsPairingDidNotFinishTry),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.l10n.close),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Watches the bridge service and shows approval prompts from anywhere in
// the app. Lives in the root stack next to RootScreen.
