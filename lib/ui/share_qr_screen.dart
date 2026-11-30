import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/widgets/countdown_ring.dart';
import 'package:sigilbox/l10n/l10n.dart';

/// shows one account as a scannable qr for moving it to another device.
/// re-authentication happens before this page is pushed. the secret text
/// itself is never rendered, and the page closes itself after a minute or
/// as soon as the app leaves the foreground.
class ShareQrScreen extends StatefulWidget {
  const ShareQrScreen({super.key, required this.accountId, this.clock});

  final String accountId;
  final DateTime Function()? clock;

  @override
  State<ShareQrScreen> createState() => ShareQrScreenState();
}

class ShareQrScreenState extends State<ShareQrScreen>
    with WidgetsBindingObserver {
  static const _lifetime = 60;
  late DateTime _openedAt;
  Timer? _ticker;
  double _progress = 1;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _openedAt = (widget.clock ?? DateTime.now)();
    WidgetsBinding.instance.addObserver(this);
    unawaited(PlatformGuard.setSecure(true));
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final elapsed = (widget.clock ?? DateTime.now)()
          .difference(_openedAt)
          .inMilliseconds;
      final left = 1 - elapsed / (_lifetime * 1000);
      if (left <= 0) {
        _close();
      } else if (mounted) {
        setState(() => _progress = left);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _close();
  }

  void _close() {
    if (_closing || !mounted) return;
    _closing = true;
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    if (controller != null) {
      unawaited(PlatformGuard.setSecure(controller.settings.blockScreenshots));
    }
    super.dispose();
  }

  VaultController? _controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.read<VaultController>();
    _controller = controller;
    final account = controller.accountById(widget.accountId);
    if (account == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.accountGone)),
      );
    }
    final uri = otpauthUri(account);
    final seconds = (_progress * _lifetime).ceil();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.shareQrTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: CountdownRing(
                    progress: _progress,
                    urgent: seconds <= 10,
                    static: true,
                    child: Container(
                      width: 264,
                      height: 264,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: QrImageView(
                        data: uri,
                        version: QrVersions.auto,
                        padding: EdgeInsets.zero,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Colors.black,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _label(account),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.shareQrWarning,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.mist, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.shareQrClosesIn(seconds),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.mist, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _label(Account account) {
    if (account.issuer.isEmpty) return account.name;
    return '${account.issuer} (${account.name})';
  }
}
