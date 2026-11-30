import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/pin_pad.dart';
import 'package:sigilbox/ui/root_screen.dart';
import 'package:sigilbox/ui/widgets/sigil_art.dart';
import 'package:sigilbox/l10n/l10n.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _password = TextEditingController();
  String _pin = '';
  int _shakeTick = 0;
  String? _error;
  String? _status;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _password.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    final controller = context.read<VaultController>();
    if (!controller.settings.biometric ||
        !controller.biometricAvailable ||
        controller.hasHardware) {
      return;
    }
    final result = await controller.unlockBiometric();
    if (!mounted || result == UnlockResult.ok) return;
    setState(() {
      _error = switch (result) {
        UnlockResult.biometricLockout => context.l10n.biometricsLockedOut,
        UnlockResult.biometricInvalidated => context.l10n.biometricInvalidated,
        UnlockResult.failed =>
          controller.factor == 'none' ? context.l10n.biometricsFailed : null,
        _ => null,
      };
    });
  }

  Future<void> _submit() async {
    final controller = context.read<VaultController>();
    final secret = controller.factor == 'password' ? _password.text : _pin;
    var result = await controller.unlock(secret);
    if (!mounted) return;
    if (result == UnlockResult.needsHardware) {
      if (!PlatformGuard.supportsHardwareKey) {
        setState(() {
          _error = null;
          _status = context.l10n.deviceCannotReadKey;
        });
        return;
      }
      setState(() {
        _error = null;
        _status = context.l10n.hardwareKeyTouch;
      });
      result = await controller.unlock(secret, touchHardware: true);
      if (!mounted) return;
    }
    if (result == UnlockResult.ok || result == UnlockResult.duress) return;
    setState(() {
      _pin = '';
      _password.clear();
      _status = null;
      _shakeTick++;
      _error = switch (result) {
        UnlockResult.throttled => context.l10n.tryAgainInSeconds(
          controller.lockoutSeconds,
        ),
        UnlockResult.hardwareUnread => context.l10n.hardwareKeyNotRead,
        _ => context.l10n.passphraseMismatch,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.watch<VaultController>();
    final lockedOut = controller.lockoutSeconds > 0;
    final pinMode = controller.factor == 'pin' || controller.factor == 'none';
    final biometricOnly = !controller.hasPassphrase;
    final prompt = lockedOut
        ? context.l10n.tryAgainInSeconds(controller.lockoutSeconds)
        : biometricOnly
        ? context.l10n.useBiometricsUnlock
        : controller.hasHardware
        ? (pinMode
              ? context.l10n.enterPinThenKey
              : context.l10n.enterPasswordThenKey)
        : context.l10n.enterPassphrase;
    return Scaffold(
      body: SafeArea(
        child: PageFrame(
          child: Stack(
            children: [
              const Positioned(
                top: -60,
                left: 0,
                right: 0,
                child: Center(child: HeroGlow(size: 340)),
              ),
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                children: [
                  const Center(child: BrandMark()),
                  const SizedBox(height: 8),
                  const Text(
                    'Sigilbox',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _status ?? prompt,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _status == null ? palette.mist : palette.accent,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (biometricOnly)
                    const SizedBox.shrink()
                  else if (pinMode) ...[
                    PinDots(length: _pin.length, shakeTick: _shakeTick),
                    const SizedBox(height: 16),
                    PinPad(
                      enabled: !controller.busy && !lockedOut,
                      onDigit: (digit) {
                        if (_pin.length >= 12) return;
                        setState(() => _pin += digit);
                      },
                      onBackspace: () {
                        if (_pin.isEmpty) return;
                        setState(
                          () => _pin = _pin.substring(0, _pin.length - 1),
                        );
                      },
                      onSubmit: _submit,
                      onClear: () => setState(() => _pin = ''),
                    ),
                  ] else ...[
                    TextField(
                      controller: _password,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.password,
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: controller.busy || lockedOut ? null : _submit,
                      child: controller.busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(context.l10n.unlock),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.danger),
                    ),
                  ],
                  if (controller.hasHardware) ...[
                    const SizedBox(height: 18),
                    Icon(Icons.key_outlined, color: palette.accent),
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.hardwareKeyRequired,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PlatformGuard.supportsHardwareKey
                          ? context.l10n.hardwareKeyTransportHint
                          : context.l10n.hardwareKeyPlugIn,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.mist),
                    ),
                  ],
                  if (controller.settings.biometric &&
                      controller.biometricAvailable &&
                      !controller.hasHardware)
                    TextButton(
                      onPressed: controller.busy ? null : _tryBiometric,
                      child: Text(context.l10n.useBiometrics),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
